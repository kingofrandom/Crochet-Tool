// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yarn_stash.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$YarnStashImpl _$$YarnStashImplFromJson(Map<String, dynamic> json) =>
    _$YarnStashImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      brand: json['brand'] as String,
      colorway: json['colorway'] as String,
      dyeLot: json['dye_lot'] as String?,
      quantity: (json['quantity'] as num).toDouble(),
      weight: json['weight'] as String,
      photoUrl: json['photo_url'] as String?,
      notes: json['notes'] as String?,
      purchaseLocation: json['purchase_location'] as String?,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble(),
      purchaseDate: json['purchase_date'] as String?,
      yardage: (json['yardage'] as num?)?.toDouble(),
      fiberContent: json['fiber_content'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$$YarnStashImplToJson(_$YarnStashImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'brand': instance.brand,
      'colorway': instance.colorway,
      'dye_lot': instance.dyeLot,
      'quantity': instance.quantity,
      'weight': instance.weight,
      'photo_url': instance.photoUrl,
      'notes': instance.notes,
      'purchase_location': instance.purchaseLocation,
      'purchase_price': instance.purchasePrice,
      'purchase_date': instance.purchaseDate,
      'yardage': instance.yardage,
      'fiber_content': instance.fiberContent,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
