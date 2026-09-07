// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'yarn_stash.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

YarnStash _$YarnStashFromJson(Map<String, dynamic> json) {
  return _YarnStash.fromJson(json);
}

/// @nodoc
mixin _$YarnStash {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  String get brand => throw _privateConstructorUsedError;
  String get colorway => throw _privateConstructorUsedError;
  @JsonKey(name: 'dye_lot')
  String? get dyeLot => throw _privateConstructorUsedError;
  double get quantity => throw _privateConstructorUsedError;
  String get weight => throw _privateConstructorUsedError;
  @JsonKey(name: 'photo_url')
  String? get photoUrl => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  @JsonKey(name: 'purchase_location')
  String? get purchaseLocation => throw _privateConstructorUsedError;
  @JsonKey(name: 'purchase_price')
  double? get purchasePrice => throw _privateConstructorUsedError;
  @JsonKey(name: 'purchase_date')
  String? get purchaseDate => throw _privateConstructorUsedError;
  double? get yardage => throw _privateConstructorUsedError;
  @JsonKey(name: 'fiber_content')
  String? get fiberContent => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  String? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  String? get updatedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $YarnStashCopyWith<YarnStash> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $YarnStashCopyWith<$Res> {
  factory $YarnStashCopyWith(YarnStash value, $Res Function(YarnStash) then) =
      _$YarnStashCopyWithImpl<$Res, YarnStash>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String brand,
      String colorway,
      @JsonKey(name: 'dye_lot') String? dyeLot,
      double quantity,
      String weight,
      @JsonKey(name: 'photo_url') String? photoUrl,
      String? notes,
      @JsonKey(name: 'purchase_location') String? purchaseLocation,
      @JsonKey(name: 'purchase_price') double? purchasePrice,
      @JsonKey(name: 'purchase_date') String? purchaseDate,
      double? yardage,
      @JsonKey(name: 'fiber_content') String? fiberContent,
      @JsonKey(name: 'created_at') String? createdAt,
      @JsonKey(name: 'updated_at') String? updatedAt});
}

/// @nodoc
class _$YarnStashCopyWithImpl<$Res, $Val extends YarnStash>
    implements $YarnStashCopyWith<$Res> {
  _$YarnStashCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? brand = null,
    Object? colorway = null,
    Object? dyeLot = freezed,
    Object? quantity = null,
    Object? weight = null,
    Object? photoUrl = freezed,
    Object? notes = freezed,
    Object? purchaseLocation = freezed,
    Object? purchasePrice = freezed,
    Object? purchaseDate = freezed,
    Object? yardage = freezed,
    Object? fiberContent = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      brand: null == brand
          ? _value.brand
          : brand // ignore: cast_nullable_to_non_nullable
              as String,
      colorway: null == colorway
          ? _value.colorway
          : colorway // ignore: cast_nullable_to_non_nullable
              as String,
      dyeLot: freezed == dyeLot
          ? _value.dyeLot
          : dyeLot // ignore: cast_nullable_to_non_nullable
              as String?,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as double,
      weight: null == weight
          ? _value.weight
          : weight // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      purchaseLocation: freezed == purchaseLocation
          ? _value.purchaseLocation
          : purchaseLocation // ignore: cast_nullable_to_non_nullable
              as String?,
      purchasePrice: freezed == purchasePrice
          ? _value.purchasePrice
          : purchasePrice // ignore: cast_nullable_to_non_nullable
              as double?,
      purchaseDate: freezed == purchaseDate
          ? _value.purchaseDate
          : purchaseDate // ignore: cast_nullable_to_non_nullable
              as String?,
      yardage: freezed == yardage
          ? _value.yardage
          : yardage // ignore: cast_nullable_to_non_nullable
              as double?,
      fiberContent: freezed == fiberContent
          ? _value.fiberContent
          : fiberContent // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$YarnStashImplCopyWith<$Res>
    implements $YarnStashCopyWith<$Res> {
  factory _$$YarnStashImplCopyWith(
          _$YarnStashImpl value, $Res Function(_$YarnStashImpl) then) =
      __$$YarnStashImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String brand,
      String colorway,
      @JsonKey(name: 'dye_lot') String? dyeLot,
      double quantity,
      String weight,
      @JsonKey(name: 'photo_url') String? photoUrl,
      String? notes,
      @JsonKey(name: 'purchase_location') String? purchaseLocation,
      @JsonKey(name: 'purchase_price') double? purchasePrice,
      @JsonKey(name: 'purchase_date') String? purchaseDate,
      double? yardage,
      @JsonKey(name: 'fiber_content') String? fiberContent,
      @JsonKey(name: 'created_at') String? createdAt,
      @JsonKey(name: 'updated_at') String? updatedAt});
}

/// @nodoc
class __$$YarnStashImplCopyWithImpl<$Res>
    extends _$YarnStashCopyWithImpl<$Res, _$YarnStashImpl>
    implements _$$YarnStashImplCopyWith<$Res> {
  __$$YarnStashImplCopyWithImpl(
      _$YarnStashImpl _value, $Res Function(_$YarnStashImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? brand = null,
    Object? colorway = null,
    Object? dyeLot = freezed,
    Object? quantity = null,
    Object? weight = null,
    Object? photoUrl = freezed,
    Object? notes = freezed,
    Object? purchaseLocation = freezed,
    Object? purchasePrice = freezed,
    Object? purchaseDate = freezed,
    Object? yardage = freezed,
    Object? fiberContent = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_$YarnStashImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      brand: null == brand
          ? _value.brand
          : brand // ignore: cast_nullable_to_non_nullable
              as String,
      colorway: null == colorway
          ? _value.colorway
          : colorway // ignore: cast_nullable_to_non_nullable
              as String,
      dyeLot: freezed == dyeLot
          ? _value.dyeLot
          : dyeLot // ignore: cast_nullable_to_non_nullable
              as String?,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as double,
      weight: null == weight
          ? _value.weight
          : weight // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      purchaseLocation: freezed == purchaseLocation
          ? _value.purchaseLocation
          : purchaseLocation // ignore: cast_nullable_to_non_nullable
              as String?,
      purchasePrice: freezed == purchasePrice
          ? _value.purchasePrice
          : purchasePrice // ignore: cast_nullable_to_non_nullable
              as double?,
      purchaseDate: freezed == purchaseDate
          ? _value.purchaseDate
          : purchaseDate // ignore: cast_nullable_to_non_nullable
              as String?,
      yardage: freezed == yardage
          ? _value.yardage
          : yardage // ignore: cast_nullable_to_non_nullable
              as double?,
      fiberContent: freezed == fiberContent
          ? _value.fiberContent
          : fiberContent // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$YarnStashImpl implements _YarnStash {
  const _$YarnStashImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      required this.brand,
      required this.colorway,
      @JsonKey(name: 'dye_lot') this.dyeLot,
      required this.quantity,
      required this.weight,
      @JsonKey(name: 'photo_url') this.photoUrl,
      this.notes,
      @JsonKey(name: 'purchase_location') this.purchaseLocation,
      @JsonKey(name: 'purchase_price') this.purchasePrice,
      @JsonKey(name: 'purchase_date') this.purchaseDate,
      this.yardage,
      @JsonKey(name: 'fiber_content') this.fiberContent,
      @JsonKey(name: 'created_at') this.createdAt,
      @JsonKey(name: 'updated_at') this.updatedAt});

  factory _$YarnStashImpl.fromJson(Map<String, dynamic> json) =>
      _$$YarnStashImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  final String brand;
  @override
  final String colorway;
  @override
  @JsonKey(name: 'dye_lot')
  final String? dyeLot;
  @override
  final double quantity;
  @override
  final String weight;
  @override
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  @override
  final String? notes;
  @override
  @JsonKey(name: 'purchase_location')
  final String? purchaseLocation;
  @override
  @JsonKey(name: 'purchase_price')
  final double? purchasePrice;
  @override
  @JsonKey(name: 'purchase_date')
  final String? purchaseDate;
  @override
  final double? yardage;
  @override
  @JsonKey(name: 'fiber_content')
  final String? fiberContent;
  @override
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  @override
  String toString() {
    return 'YarnStash(id: $id, userId: $userId, brand: $brand, colorway: $colorway, dyeLot: $dyeLot, quantity: $quantity, weight: $weight, photoUrl: $photoUrl, notes: $notes, purchaseLocation: $purchaseLocation, purchasePrice: $purchasePrice, purchaseDate: $purchaseDate, yardage: $yardage, fiberContent: $fiberContent, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$YarnStashImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.brand, brand) || other.brand == brand) &&
            (identical(other.colorway, colorway) ||
                other.colorway == colorway) &&
            (identical(other.dyeLot, dyeLot) || other.dyeLot == dyeLot) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.weight, weight) || other.weight == weight) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.purchaseLocation, purchaseLocation) ||
                other.purchaseLocation == purchaseLocation) &&
            (identical(other.purchasePrice, purchasePrice) ||
                other.purchasePrice == purchasePrice) &&
            (identical(other.purchaseDate, purchaseDate) ||
                other.purchaseDate == purchaseDate) &&
            (identical(other.yardage, yardage) || other.yardage == yardage) &&
            (identical(other.fiberContent, fiberContent) ||
                other.fiberContent == fiberContent) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      brand,
      colorway,
      dyeLot,
      quantity,
      weight,
      photoUrl,
      notes,
      purchaseLocation,
      purchasePrice,
      purchaseDate,
      yardage,
      fiberContent,
      createdAt,
      updatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$YarnStashImplCopyWith<_$YarnStashImpl> get copyWith =>
      __$$YarnStashImplCopyWithImpl<_$YarnStashImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$YarnStashImplToJson(
      this,
    );
  }
}

abstract class _YarnStash implements YarnStash {
  const factory _YarnStash(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      required final String brand,
      required final String colorway,
      @JsonKey(name: 'dye_lot') final String? dyeLot,
      required final double quantity,
      required final String weight,
      @JsonKey(name: 'photo_url') final String? photoUrl,
      final String? notes,
      @JsonKey(name: 'purchase_location') final String? purchaseLocation,
      @JsonKey(name: 'purchase_price') final double? purchasePrice,
      @JsonKey(name: 'purchase_date') final String? purchaseDate,
      final double? yardage,
      @JsonKey(name: 'fiber_content') final String? fiberContent,
      @JsonKey(name: 'created_at') final String? createdAt,
      @JsonKey(name: 'updated_at') final String? updatedAt}) = _$YarnStashImpl;

  factory _YarnStash.fromJson(Map<String, dynamic> json) =
      _$YarnStashImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  String get brand;
  @override
  String get colorway;
  @override
  @JsonKey(name: 'dye_lot')
  String? get dyeLot;
  @override
  double get quantity;
  @override
  String get weight;
  @override
  @JsonKey(name: 'photo_url')
  String? get photoUrl;
  @override
  String? get notes;
  @override
  @JsonKey(name: 'purchase_location')
  String? get purchaseLocation;
  @override
  @JsonKey(name: 'purchase_price')
  double? get purchasePrice;
  @override
  @JsonKey(name: 'purchase_date')
  String? get purchaseDate;
  @override
  double? get yardage;
  @override
  @JsonKey(name: 'fiber_content')
  String? get fiberContent;
  @override
  @JsonKey(name: 'created_at')
  String? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  String? get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$YarnStashImplCopyWith<_$YarnStashImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
