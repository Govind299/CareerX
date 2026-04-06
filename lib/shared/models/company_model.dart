import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/timestamp_converter.dart';

part 'company_model.freezed.dart';
part 'company_model.g.dart';

@freezed
class CompanyModel with _$CompanyModel {
  const factory CompanyModel({
    required String companyId,
    required String name,
    String? logoUrl,
    required String role,
    required String ctc,
    required double minCgpa,
    @Default([]) List<String> allowedBranches,
    @Default([]) List<String> requiredSkills,
    @Default([]) List<String> rounds,
    @TimestampConverter() required DateTime driveDate,
    @TimestampConverter() required DateTime registrationDeadline,
    required String description,
    @Default(true) bool isActive,
    @TimestampConverter() required DateTime createdAt,
  }) = _CompanyModel;

  factory CompanyModel.fromJson(Map<String, dynamic> json) =>
      _$CompanyModelFromJson(json);
}
