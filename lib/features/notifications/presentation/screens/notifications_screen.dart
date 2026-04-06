import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../auth/presentation/notifiers/auth_notifier.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final String? targetId;
  final DateTime createdAt;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.targetId,
    required this.createdAt,
    required this.isRead,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json, String id) {
    return NotificationModel(
      id: id,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? 'general',
      targetId: json['targetId'],
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      isRead: json['isRead'] ?? false,
    );
  }
}

final notificationsStreamProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('notifications')
      .where('targetUid', isEqualTo: user.uid)
      // .orderBy('createdAt', descending: true) // Temporarily disabled to avoid Firestore index error without link
      .limit(20)
      .snapshots()
      .map((snapshot) {
    final docs = snapshot.docs
        .map((doc) => NotificationModel.fromJson(doc.data(), doc.id))
        .toList();
    docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return docs;
  });
});

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllAsRead(WidgetRef ref, String uid) async {
    final batch = FirebaseFirestore.instance.batch();
    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('targetUid', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    if (snapshot.docs.isNotEmpty) {
      await batch.commit();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).value;
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add Dummy Notification',
              onPressed: () {
                FirebaseFirestore.instance.collection('notifications').add({
                  'title': 'Test Notification',
                  'body': 'This is a test notification generated manually.',
                  'type': 'new_drive',
                  'targetUid': user.uid,
                  'createdAt': FieldValue.serverTimestamp(),
                  'isRead': false,
                });
              },
            ),
          if (user != null)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: 'Mark all as read',
              onPressed: () => _markAllAsRead(ref, user.uid),
            )
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined,
                      size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No notifications yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(notificationsStreamProvider);
            },
            child: ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];

                IconData icon;
                Color iconColor;
                if (notif.type == 'new_drive') {
                  icon = Icons.business_center;
                  iconColor = Colors.blue;
                } else if (notif.type == 'round_result') {
                  icon = Icons.check_circle_outline;
                  iconColor = Colors.green;
                } else {
                  icon = Icons.info_outline;
                  iconColor = Colors.grey;
                }

                return Material(
                  color: notif.isRead
                      ? Colors.transparent
                      : Colors.blue.withOpacity(0.05),
                  child: InkWell(
                    onTap: () {
                      FirebaseFirestore.instance
                          .collection('notifications')
                          .doc(notif.id)
                          .update({'isRead': true});

                      if (notif.type == 'new_drive' && notif.targetId != null) {
                        context.push('/company/\${notif.targetId}');
                      } else if (notif.type == 'round_result' &&
                          notif.targetId != null) {
                        context.push('/registration/\${notif.targetId}/track');
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: iconColor.withOpacity(0.1),
                            child: Icon(icon, color: iconColor),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notif.title,
                                  style: TextStyle(
                                    fontWeight: notif.isRead
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(notif.body,
                                    style: TextStyle(color: Colors.grey[800])),
                                const SizedBox(height: 4),
                                Text(
                                  timeago.format(notif.createdAt),
                                  style: TextStyle(
                                      color: Colors.grey[500], fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          if (!notif.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: \$e')),
      ),
    );
  }
}
