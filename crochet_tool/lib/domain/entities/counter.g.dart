// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CounterImpl _$$CounterImplFromJson(Map<String, dynamic> json) =>
    _$CounterImpl(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      label: json['label'] as String,
      currentCount: (json['currentCount'] as num).toInt(),
      maxCount: (json['maxCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$CounterImplToJson(_$CounterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'projectId': instance.projectId,
      'label': instance.label,
      'currentCount': instance.currentCount,
      'maxCount': instance.maxCount,
    };
