// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'registration_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RegistrationModelImpl _$$RegistrationModelImplFromJson(
        Map<String, dynamic> json) =>
    _$RegistrationModelImpl(
      registrationId: json['registrationId'] as String,
      userId: json['userId'] as String,
      companyId: json['companyId'] as String,
      registeredAt: const TimestampConverter().fromJson(json['registeredAt']),
      roundStatus: (json['roundStatus'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
      finalStatus: $enumDecodeNullable(
              _$RegistrationStatusEnumMap, json['finalStatus']) ??
          RegistrationStatus.pending,
      cancelledAt:
          const TimestampNullableConverter().fromJson(json['cancelledAt']),
    );

Map<String, dynamic> _$$RegistrationModelImplToJson(
        _$RegistrationModelImpl instance) =>
    <String, dynamic>{
      'registrationId': instance.registrationId,
      'userId': instance.userId,
      'companyId': instance.companyId,
      'registeredAt': const TimestampConverter().toJson(instance.registeredAt),
      'roundStatus': instance.roundStatus,
      'finalStatus': _$RegistrationStatusEnumMap[instance.finalStatus]!,
      'cancelledAt':
          const TimestampNullableConverter().toJson(instance.cancelledAt),
    };

const _$RegistrationStatusEnumMap = {
  RegistrationStatus.pending: 'pending',
  RegistrationStatus.selected: 'selected',
  RegistrationStatus.not_selected: 'not_selected',
  RegistrationStatus.withdrawn: 'withdrawn',
};
