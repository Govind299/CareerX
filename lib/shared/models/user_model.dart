import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/timestamp_converter.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String uid,
    required String name,
    required String email,
    String? photoUrl,
    required String branch,
    required double cgpa,
    @Default([]) List<String> skills,
    String? resumeUrl,
    String? fcmToken,
    @TimestampConverter() required DateTime createdAt,
    @Default(false) bool isProfileComplete,
    @Default(false) bool isAdmin,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
