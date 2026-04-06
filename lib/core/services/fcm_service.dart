import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/notification_banner.dart';
import '../../../core/router/app_router.dart';

class FcmService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  OverlayEntry? _overlayEntry;

  Future<void> requestPermission() async {
    if (kIsWeb)
      return; // FCM permissions behave differently across platforms, safe guard

    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      debugPrint('User granted provisional permission');
    } else {
      debugPrint('User declined or has not accepted permission');
    }
  }

  Future<String?> getToken(String uid) async {
    try {
      if (kIsWeb) {
        // Provide VAPID key on web in production, falling back for development
        return null;
      }
      String? token = await _fcm.getToken();
      if (token != null) {
        await _firestore.collection('users').doc(uid).update({
          'fcmToken': token,
        });
      }
      return token;
    } catch (e) {
      debugPrint("FCM Get Token failed: \$e");
      return null;
    }
  }

  void setupForegroundHandler(BuildContext context) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');

      if (message.notification != null) {
        _showInAppNotification(context, message);
      }
    });
  }

  void setupBackgroundHandler() {
    // Handling when user taps from background state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message);
    });

    // Handling terminated state tap
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        // Defer until router is built
        Future.delayed(const Duration(milliseconds: 500), () {
          _handleNotificationTap(message);
        });
      }
    });
  }

  void _handleNotificationTap(RemoteMessage message) {
    final payload = message.data['type'];
    final navigator = rootNavigatorKey.currentContext;
    if (navigator == null) return;

    if (payload == 'new_drive') {
      final companyId = message.data['companyId'];
      if (companyId != null) {
        GoRouter.of(navigator).push('/company/\$companyId');
      }
    } else if (payload == 'round_result') {
      final regId = message.data['regId'];
      if (regId != null) {
        GoRouter.of(navigator).push('/registration/\$regId/track');
      }
    } else if (payload == 'reminder') {
      GoRouter.of(navigator).go('/dashboard/companies');
    } else {
      GoRouter.of(navigator).push('/notifications');
    }
  }

  void _showInAppNotification(BuildContext context, RemoteMessage message) {
    final overlayState = Overlay.of(context);

    // Clear previous
    _overlayEntry?.remove();

    IconData icon = Icons.notifications;
    if (message.data['type'] == 'new_drive') icon = Icons.business_center;
    if (message.data['type'] == 'round_result') icon = Icons.update;
    if (message.data['type'] == 'reminder') icon = Icons.access_time;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return NotificationBanner(
          title: message.notification?.title ?? 'Notification',
          body: message.notification?.body ?? '',
          icon: icon,
          onTap: () {
            _overlayEntry?.remove();
            _overlayEntry = null;
            _handleNotificationTap(message);
          },
        );
      },
    );

    overlayState.insert(_overlayEntry!);
  }
}

final fcmServiceProvider = Provider<FcmService>((ref) {
  return FcmService();
});
