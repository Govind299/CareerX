// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'company_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CompanyModel _$CompanyModelFromJson(Map<String, dynamic> json) {
  return _CompanyModel.fromJson(json);
}

/// @nodoc
mixin _$CompanyModel {
  String get companyId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get logoUrl => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  String get ctc => throw _privateConstructorUsedError;
  double get minCgpa => throw _privateConstructorUsedError;
  List<String> get allowedBranches => throw _privateConstructorUsedError;
  List<String> get requiredSkills => throw _privateConstructorUsedError;
  List<String> get rounds => throw _privateConstructorUsedError;
  @TimestampConverter()
  DateTime get driveDate => throw _privateConstructorUsedError;
  @TimestampConverter()
  DateTime get registrationDeadline => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  @TimestampConverter()
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CompanyModelCopyWith<CompanyModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CompanyModelCopyWith<$Res> {
  factory $CompanyModelCopyWith(
          CompanyModel value, $Res Function(CompanyModel) then) =
      _$CompanyModelCopyWithImpl<$Res, CompanyModel>;
  @useResult
  $Res call(
      {String companyId,
      String name,
      String? logoUrl,
      String role,
      String ctc,
      double minCgpa,
      List<String> allowedBranches,
      List<String> requiredSkills,
      List<String> rounds,
      @TimestampConverter() DateTime driveDate,
      @TimestampConverter() DateTime registrationDeadline,
      String description,
      bool isActive,
      @TimestampConverter() DateTime createdAt});
}

/// @nodoc
class _$CompanyModelCopyWithImpl<$Res, $Val extends CompanyModel>
    implements $CompanyModelCopyWith<$Res> {
  _$CompanyModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? companyId = null,
    Object? name = null,
    Object? logoUrl = freezed,
    Object? role = null,
    Object? ctc = null,
    Object? minCgpa = null,
    Object? allowedBranches = null,
    Object? requiredSkills = null,
    Object? rounds = null,
    Object? driveDate = null,
    Object? registrationDeadline = null,
    Object? description = null,
    Object? isActive = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      companyId: null == companyId
          ? _value.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      logoUrl: freezed == logoUrl
          ? _value.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      ctc: null == ctc
          ? _value.ctc
          : ctc // ignore: cast_nullable_to_non_nullable
              as String,
      minCgpa: null == minCgpa
          ? _value.minCgpa
          : minCgpa // ignore: cast_nullable_to_non_nullable
              as double,
      allowedBranches: null == allowedBranches
          ? _value.allowedBranches
          : allowedBranches // ignore: cast_nullable_to_non_nullable
              as List<String>,
      requiredSkills: null == requiredSkills
          ? _value.requiredSkills
          : requiredSkills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      rounds: null == rounds
          ? _value.rounds
          : rounds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      driveDate: null == driveDate
          ? _value.driveDate
          : driveDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      registrationDeadline: null == registrationDeadline
          ? _value.registrationDeadline
          : registrationDeadline // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CompanyModelImplCopyWith<$Res>
    implements $CompanyModelCopyWith<$Res> {
  factory _$$CompanyModelImplCopyWith(
          _$CompanyModelImpl value, $Res Function(_$CompanyModelImpl) then) =
      __$$CompanyModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String companyId,
      String name,
      String? logoUrl,
      String role,
      String ctc,
      double minCgpa,
      List<String> allowedBranches,
      List<String> requiredSkills,
      List<String> rounds,
      @TimestampConverter() DateTime driveDate,
      @TimestampConverter() DateTime registrationDeadline,
      String description,
      bool isActive,
      @TimestampConverter() DateTime createdAt});
}

/// @nodoc
class __$$CompanyModelImplCopyWithImpl<$Res>
    extends _$CompanyModelCopyWithImpl<$Res, _$CompanyModelImpl>
    implements _$$CompanyModelImplCopyWith<$Res> {
  __$$CompanyModelImplCopyWithImpl(
      _$CompanyModelImpl _value, $Res Function(_$CompanyModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? companyId = null,
    Object? name = null,
    Object? logoUrl = freezed,
    Object? role = null,
    Object? ctc = null,
    Object? minCgpa = null,
    Object? allowedBranches = null,
    Object? requiredSkills = null,
    Object? rounds = null,
    Object? driveDate = null,
    Object? registrationDeadline = null,
    Object? description = null,
    Object? isActive = null,
    Object? createdAt = null,
  }) {
    return _then(_$CompanyModelImpl(
      companyId: null == companyId
          ? _value.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      logoUrl: freezed == logoUrl
          ? _value.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      ctc: null == ctc
          ? _value.ctc
          : ctc // ignore: cast_nullable_to_non_nullable
              as String,
      minCgpa: null == minCgpa
          ? _value.minCgpa
          : minCgpa // ignore: cast_nullable_to_non_nullable
              as double,
      allowedBranches: null == allowedBranches
          ? _value._allowedBranches
          : allowedBranches // ignore: cast_nullable_to_non_nullable
              as List<String>,
      requiredSkills: null == requiredSkills
          ? _value._requiredSkills
          : requiredSkills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      rounds: null == rounds
          ? _value._rounds
          : rounds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      driveDate: null == driveDate
          ? _value.driveDate
          : driveDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      registrationDeadline: null == registrationDeadline
          ? _value.registrationDeadline
          : registrationDeadline // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CompanyModelImpl implements _CompanyModel {
  const _$CompanyModelImpl(
      {required this.companyId,
      required this.name,
      this.logoUrl,
      required this.role,
      required this.ctc,
      required this.minCgpa,
      final List<String> allowedBranches = const [],
      final List<String> requiredSkills = const [],
      final List<String> rounds = const [],
      @TimestampConverter() required this.driveDate,
      @TimestampConverter() required this.registrationDeadline,
      required this.description,
      this.isActive = true,
      @TimestampConverter() required this.createdAt})
      : _allowedBranches = allowedBranches,
        _requiredSkills = requiredSkills,
        _rounds = rounds;

  factory _$CompanyModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$CompanyModelImplFromJson(json);

  @override
  final String companyId;
  @override
  final String name;
  @override
  final String? logoUrl;
  @override
  final String role;
  @override
  final String ctc;
  @override
  final double minCgpa;
  final List<String> _allowedBranches;
  @override
  @JsonKey()
  List<String> get allowedBranches {
    if (_allowedBranches is EqualUnmodifiableListView) return _allowedBranches;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allowedBranches);
  }

  final List<String> _requiredSkills;
  @override
  @JsonKey()
  List<String> get requiredSkills {
    if (_requiredSkills is EqualUnmodifiableListView) return _requiredSkills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_requiredSkills);
  }

  final List<String> _rounds;
  @override
  @JsonKey()
  List<String> get rounds {
    if (_rounds is EqualUnmodifiableListView) return _rounds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_rounds);
  }

  @override
  @TimestampConverter()
  final DateTime driveDate;
  @override
  @TimestampConverter()
  final DateTime registrationDeadline;
  @override
  final String description;
  @override
  @JsonKey()
  final bool isActive;
  @override
  @TimestampConverter()
  final DateTime createdAt;

  @override
  String toString() {
    return 'CompanyModel(companyId: $companyId, name: $name, logoUrl: $logoUrl, role: $role, ctc: $ctc, minCgpa: $minCgpa, allowedBranches: $allowedBranches, requiredSkills: $requiredSkills, rounds: $rounds, driveDate: $driveDate, registrationDeadline: $registrationDeadline, description: $description, isActive: $isActive, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CompanyModelImpl &&
            (identical(other.companyId, companyId) ||
                other.companyId == companyId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.ctc, ctc) || other.ctc == ctc) &&
            (identical(other.minCgpa, minCgpa) || other.minCgpa == minCgpa) &&
            const DeepCollectionEquality()
                .equals(other._allowedBranches, _allowedBranches) &&
            const DeepCollectionEquality()
                .equals(other._requiredSkills, _requiredSkills) &&
            const DeepCollectionEquality().equals(other._rounds, _rounds) &&
            (identical(other.driveDate, driveDate) ||
                other.driveDate == driveDate) &&
            (identical(other.registrationDeadline, registrationDeadline) ||
                other.registrationDeadline == registrationDeadline) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      companyId,
      name,
      logoUrl,
      role,
      ctc,
      minCgpa,
      const DeepCollectionEquality().hash(_allowedBranches),
      const DeepCollectionEquality().hash(_requiredSkills),
      const DeepCollectionEquality().hash(_rounds),
      driveDate,
      registrationDeadline,
      description,
      isActive,
      createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CompanyModelImplCopyWith<_$CompanyModelImpl> get copyWith =>
      __$$CompanyModelImplCopyWithImpl<_$CompanyModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CompanyModelImplToJson(
      this,
    );
  }
}

abstract class _CompanyModel implements CompanyModel {
  const factory _CompanyModel(
          {required final String companyId,
          required final String name,
          final String? logoUrl,
          required final String role,
          required final String ctc,
          required final double minCgpa,
          final List<String> allowedBranches,
          final List<String> requiredSkills,
          final List<String> rounds,
          @TimestampConverter() required final DateTime driveDate,
          @TimestampConverter() required final DateTime registrationDeadline,
          required final String description,
          final bool isActive,
          @TimestampConverter() required final DateTime createdAt}) =
      _$CompanyModelImpl;

  factory _CompanyModel.fromJson(Map<String, dynamic> json) =
      _$CompanyModelImpl.fromJson;

  @override
  String get companyId;
  @override
  String get name;
  @override
  String? get logoUrl;
  @override
  String get role;
  @override
  String get ctc;
  @override
  double get minCgpa;
  @override
  List<String> get allowedBranches;
  @override
  List<String> get requiredSkills;
  @override
  List<String> get rounds;
  @override
  @TimestampConverter()
  DateTime get driveDate;
  @override
  @TimestampConverter()
  DateTime get registrationDeadline;
  @override
  String get description;
  @override
  bool get isActive;
  @override
  @TimestampConverter()
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$CompanyModelImplCopyWith<_$CompanyModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
