// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'company_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CompanyModelImpl _$$CompanyModelImplFromJson(Map<String, dynamic> json) =>
    _$CompanyModelImpl(
      companyId: json['companyId'] as String,
      name: json['name'] as String,
      logoUrl: json['logoUrl'] as String?,
      role: json['role'] as String,
      ctc: json['ctc'] as String,
      minCgpa: (json['minCgpa'] as num).toDouble(),
      allowedBranches: (json['allowedBranches'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      requiredSkills: (json['requiredSkills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      rounds: (json['rounds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      driveDate: const TimestampConverter().fromJson(json['driveDate']),
      registrationDeadline:
          const TimestampConverter().fromJson(json['registrationDeadline']),
      description: json['description'] as String,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$$CompanyModelImplToJson(_$CompanyModelImpl instance) =>
    <String, dynamic>{
      'companyId': instance.companyId,
      'name': instance.name,
      'logoUrl': instance.logoUrl,
      'role': instance.role,
      'ctc': instance.ctc,
      'minCgpa': instance.minCgpa,
      'allowedBranches': instance.allowedBranches,
      'requiredSkills': instance.requiredSkills,
      'rounds': instance.rounds,
      'driveDate': const TimestampConverter().toJson(instance.driveDate),
      'registrationDeadline':
          const TimestampConverter().toJson(instance.registrationDeadline),
      'description': instance.description,
      'isActive': instance.isActive,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };
