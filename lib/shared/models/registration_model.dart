import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/timestamp_converter.dart';

part 'registration_model.freezed.dart';
part 'registration_model.g.dart';

enum RegistrationStatus { pending, selected, not_selected, withdrawn }

@freezed
class RegistrationModel with _$RegistrationModel {
  const factory RegistrationModel({
    required String registrationId,
    required String userId,
    required String companyId,
    @TimestampConverter() required DateTime registeredAt,
    @Default({}) Map<String, String> roundStatus,
    @Default(RegistrationStatus.pending) RegistrationStatus finalStatus,
    @TimestampNullableConverter() DateTime? cancelledAt,
  }) = _RegistrationModel;

  factory RegistrationModel.fromJson(Map<String, dynamic> json) =>
      _$RegistrationModelFromJson(json);
}
