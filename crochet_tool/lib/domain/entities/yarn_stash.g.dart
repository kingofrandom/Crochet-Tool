// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yarn_stash.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$YarnStashImpl _$$YarnStashImplFromJson(Map<String, dynamic> json) =>
    _$YarnStashImpl(
      id: json['id'] as String,
      userId: json['userId'] as String,
      brand: json['brand'] as String,
      colorway: json['colorway'] as String,
      dyeLot: json['dyeLot'] as String?,
      quantity: (json['quantity'] as num).toDouble(),
      weight: json['weight'] as String,
      photoUrl: json['photoUrl'] as String?,
      notes: json['notes'] as String?,
      purchaseLocation: json['purchaseLocation'] as String?,
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
      purchaseDate: json['purchaseDate'] as String?,
      yardage: (json['yardage'] as num?)?.toDouble(),
      fiberContent: json['fiberContent'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$$YarnStashImplToJson(_$YarnStashImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'brand': instance.brand,
      'colorway': instance.colorway,
      'dyeLot': instance.dyeLot,
      'quantity': instance.quantity,
      'weight': instance.weight,
      'photoUrl': instance.photoUrl,
      'notes': instance.notes,
      'purchaseLocation': instance.purchaseLocation,
      'purchasePrice': instance.purchasePrice,
      'purchaseDate': instance.purchaseDate,
      'yardage': instance.yardage,
      'fiberContent': instance.fiberContent,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
