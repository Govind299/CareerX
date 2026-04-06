// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      uid: json['uid'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      photoUrl: json['photoUrl'] as String?,
      branch: json['branch'] as String,
      cgpa: (json['cgpa'] as num).toDouble(),
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      resumeUrl: json['resumeUrl'] as String?,
      fcmToken: json['fcmToken'] as String?,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
      isProfileComplete: json['isProfileComplete'] as bool? ?? false,
      isAdmin: json['isAdmin'] as bool? ?? false,
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'email': instance.email,
      'photoUrl': instance.photoUrl,
      'branch': instance.branch,
      'cgpa': instance.cgpa,
      'skills': instance.skills,
      'resumeUrl': instance.resumeUrl,
      'fcmToken': instance.fcmToken,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
      'isProfileComplete': instance.isProfileComplete,
      'isAdmin': instance.isAdmin,
    };
