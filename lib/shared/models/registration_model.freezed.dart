// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registration_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RegistrationModel _$RegistrationModelFromJson(Map<String, dynamic> json) {
  return _RegistrationModel.fromJson(json);
}

/// @nodoc
mixin _$RegistrationModel {
  String get registrationId => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get companyId => throw _privateConstructorUsedError;
  @TimestampConverter()
  DateTime get registeredAt => throw _privateConstructorUsedError;
  Map<String, String> get roundStatus => throw _privateConstructorUsedError;
  RegistrationStatus get finalStatus => throw _privateConstructorUsedError;
  @TimestampNullableConverter()
  DateTime? get cancelledAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $RegistrationModelCopyWith<RegistrationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RegistrationModelCopyWith<$Res> {
  factory $RegistrationModelCopyWith(
          RegistrationModel value, $Res Function(RegistrationModel) then) =
      _$RegistrationModelCopyWithImpl<$Res, RegistrationModel>;
  @useResult
  $Res call(
      {String registrationId,
      String userId,
      String companyId,
      @TimestampConverter() DateTime registeredAt,
      Map<String, String> roundStatus,
      RegistrationStatus finalStatus,
      @TimestampNullableConverter() DateTime? cancelledAt});
}

/// @nodoc
class _$RegistrationModelCopyWithImpl<$Res, $Val extends RegistrationModel>
    implements $RegistrationModelCopyWith<$Res> {
  _$RegistrationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? registrationId = null,
    Object? userId = null,
    Object? companyId = null,
    Object? registeredAt = null,
    Object? roundStatus = null,
    Object? finalStatus = null,
    Object? cancelledAt = freezed,
  }) {
    return _then(_value.copyWith(
      registrationId: null == registrationId
          ? _value.registrationId
          : registrationId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      companyId: null == companyId
          ? _value.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      registeredAt: null == registeredAt
          ? _value.registeredAt
          : registeredAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      roundStatus: null == roundStatus
          ? _value.roundStatus
          : roundStatus // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      finalStatus: null == finalStatus
          ? _value.finalStatus
          : finalStatus // ignore: cast_nullable_to_non_nullable
              as RegistrationStatus,
      cancelledAt: freezed == cancelledAt
          ? _value.cancelledAt
          : cancelledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RegistrationModelImplCopyWith<$Res>
    implements $RegistrationModelCopyWith<$Res> {
  factory _$$RegistrationModelImplCopyWith(_$RegistrationModelImpl value,
          $Res Function(_$RegistrationModelImpl) then) =
      __$$RegistrationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String registrationId,
      String userId,
      String companyId,
      @TimestampConverter() DateTime registeredAt,
      Map<String, String> roundStatus,
      RegistrationStatus finalStatus,
      @TimestampNullableConverter() DateTime? cancelledAt});
}

/// @nodoc
class __$$RegistrationModelImplCopyWithImpl<$Res>
    extends _$RegistrationModelCopyWithImpl<$Res, _$RegistrationModelImpl>
    implements _$$RegistrationModelImplCopyWith<$Res> {
  __$$RegistrationModelImplCopyWithImpl(_$RegistrationModelImpl _value,
      $Res Function(_$RegistrationModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? registrationId = null,
    Object? userId = null,
    Object? companyId = null,
    Object? registeredAt = null,
    Object? roundStatus = null,
    Object? finalStatus = null,
    Object? cancelledAt = freezed,
  }) {
    return _then(_$RegistrationModelImpl(
      registrationId: null == registrationId
          ? _value.registrationId
          : registrationId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      companyId: null == companyId
          ? _value.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      registeredAt: null == registeredAt
          ? _value.registeredAt
          : registeredAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      roundStatus: null == roundStatus
          ? _value._roundStatus
          : roundStatus // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      finalStatus: null == finalStatus
          ? _value.finalStatus
          : finalStatus // ignore: cast_nullable_to_non_nullable
              as RegistrationStatus,
      cancelledAt: freezed == cancelledAt
          ? _value.cancelledAt
          : cancelledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RegistrationModelImpl implements _RegistrationModel {
  const _$RegistrationModelImpl(
      {required this.registrationId,
      required this.userId,
      required this.companyId,
      @TimestampConverter() required this.registeredAt,
      final Map<String, String> roundStatus = const {},
      this.finalStatus = RegistrationStatus.pending,
      @TimestampNullableConverter() this.cancelledAt})
      : _roundStatus = roundStatus;

  factory _$RegistrationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RegistrationModelImplFromJson(json);

  @override
  final String registrationId;
  @override
  final String userId;
  @override
  final String companyId;
  @override
  @TimestampConverter()
  final DateTime registeredAt;
  final Map<String, String> _roundStatus;
  @override
  @JsonKey()
  Map<String, String> get roundStatus {
    if (_roundStatus is EqualUnmodifiableMapView) return _roundStatus;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_roundStatus);
  }

  @override
  @JsonKey()
  final RegistrationStatus finalStatus;
  @override
  @TimestampNullableConverter()
  final DateTime? cancelledAt;

  @override
  String toString() {
    return 'RegistrationModel(registrationId: $registrationId, userId: $userId, companyId: $companyId, registeredAt: $registeredAt, roundStatus: $roundStatus, finalStatus: $finalStatus, cancelledAt: $cancelledAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegistrationModelImpl &&
            (identical(other.registrationId, registrationId) ||
                other.registrationId == registrationId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.companyId, companyId) ||
                other.companyId == companyId) &&
            (identical(other.registeredAt, registeredAt) ||
                other.registeredAt == registeredAt) &&
            const DeepCollectionEquality()
                .equals(other._roundStatus, _roundStatus) &&
            (identical(other.finalStatus, finalStatus) ||
                other.finalStatus == finalStatus) &&
            (identical(other.cancelledAt, cancelledAt) ||
                other.cancelledAt == cancelledAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      registrationId,
      userId,
      companyId,
      registeredAt,
      const DeepCollectionEquality().hash(_roundStatus),
      finalStatus,
      cancelledAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RegistrationModelImplCopyWith<_$RegistrationModelImpl> get copyWith =>
      __$$RegistrationModelImplCopyWithImpl<_$RegistrationModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RegistrationModelImplToJson(
      this,
    );
  }
}

abstract class _RegistrationModel implements RegistrationModel {
  const factory _RegistrationModel(
          {required final String registrationId,
          required final String userId,
          required final String companyId,
          @TimestampConverter() required final DateTime registeredAt,
          final Map<String, String> roundStatus,
          final RegistrationStatus finalStatus,
          @TimestampNullableConverter() final DateTime? cancelledAt}) =
      _$RegistrationModelImpl;

  factory _RegistrationModel.fromJson(Map<String, dynamic> json) =
      _$RegistrationModelImpl.fromJson;

  @override
  String get registrationId;
  @override
  String get userId;
  @override
  String get companyId;
  @override
  @TimestampConverter()
  DateTime get registeredAt;
  @override
  Map<String, String> get roundStatus;
  @override
  RegistrationStatus get finalStatus;
  @override
  @TimestampNullableConverter()
  DateTime? get cancelledAt;
  @override
  @JsonKey(ignore: true)
  _$$RegistrationModelImplCopyWith<_$RegistrationModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
