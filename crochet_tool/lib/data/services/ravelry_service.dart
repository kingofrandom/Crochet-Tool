import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Pattern data structure returned from the Edge Function
class PatternData {
  final String? title;
  final String? designer;
  final String? description;
  final String? imageUrl;
  final String? savedImageUrl;
  final List<String>? photoUrls;
  final List<String>? savedPhotoUrls;
  final String? thumbnailUrl;
  final String? yarnWeight;
  final String? hookSize;
  final List<String>? hookSizes;
  final String? yardage;
  final String? difficulty;
  final String? category;
  final String? notes;
  final String sourceUrl;
  final String? gauge;
  final String? finishedDimensions;
  final List<Map<String, String?>>? suggestedYarns;
  final String? craft;
  final String? published;
  final String? language;
  final String? patternFileUrl;
  final String? savedPatternFileUrl;
  final bool? isFree;
  final String? purchaseUrl;

  PatternData({
    this.title,
    this.designer,
    this.description,
    this.imageUrl,
    this.savedImageUrl,
    this.photoUrls,
    this.savedPhotoUrls,
    this.thumbnailUrl,
    this.yarnWeight,
    this.hookSize,
    this.hookSizes,
    this.yardage,
    this.difficulty,
    this.category,
    this.notes,
    required this.sourceUrl,
    this.gauge,
    this.finishedDimensions,
    this.suggestedYarns,
    this.craft,
    this.published,
    this.language,
    this.patternFileUrl,
    this.savedPatternFileUrl,
    this.isFree,
    this.purchaseUrl,
  });

  factory PatternData.fromJson(Map<String, dynamic> json) {
    return PatternData(
      title: json['title'] as String?,
      designer: json['designer'] as String?,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      savedImageUrl: json['savedImageUrl'] as String?,
      photoUrls: json['photoUrls'] != null
          ? List<String>.from(json['photoUrls'] as List)
          : null,
      savedPhotoUrls: json['savedPhotoUrls'] != null
          ? List<String>.from(json['savedPhotoUrls'] as List)
          : null,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      yarnWeight: json['yarnWeight'] as String?,
      hookSize: json['hookSize'] as String?,
      hookSizes: json['hookSizes'] != null
          ? List<String>.from(json['hookSizes'] as List)
          : null,
      yardage: json['yardage'] as String?,
      difficulty: json['difficulty'] as String?,
      category: json['category'] as String?,
      notes: json['notes'] as String?,
      sourceUrl: json['sourceUrl'] as String,
      gauge: json['gauge'] as String?,
      finishedDimensions: json['finishedDimensions'] as String?,
      suggestedYarns: json['suggestedYarns'] != null
          ? (json['suggestedYarns'] as List)
              .map((e) => Map<String, String?>.from(e as Map))
              .toList()
          : null,
      craft: json['craft'] as String?,
      published: json['published'] as String?,
      language: json['language'] as String?,
      patternFileUrl: json['patternFileUrl'] as String?,
      savedPatternFileUrl: json['savedPatternFileUrl'] as String?,
      isFree: json['isFree'] as bool?,
      purchaseUrl: json['purchaseUrl'] as String?,
    );
  }
}

/// Service for interacting with Ravelry pattern import functionality
class RavelryService {
  final SupabaseClient _supabaseClient;

  RavelryService(this._supabaseClient);

  /// Parse a pattern URL and extract pattern information
  /// 
  /// Supports:
  /// - Ravelry URLs (uses API if credentials configured, otherwise HTML parsing)
  /// - General pattern websites (uses Open Graph and HTML parsing)
  /// 
  /// [url] The pattern URL to parse
  /// [saveImage] Whether to download and save images to Supabase Storage
  /// 
  /// Returns [PatternData] with extracted information, or null on error
  Future<PatternData?> parsePatternUrl({
    required String url,
    bool saveImage = false,
  }) async {
    try {
      final session = _supabaseClient.auth.currentSession;
      if (session == null) {
        debugPrint('❌ No active session for Ravelry service');
        return null;
      }

      final response = await _supabaseClient.functions.invoke(
        'parse-pattern-url',
        body: {
          'url': url,
          'saveImage': saveImage,
        },
      );

      if (response.status != 200) {
        final errorData = response.data;
        debugPrint('❌ Pattern URL parsing failed: $errorData');
        return null;
      }

      final responseData = response.data as Map<String, dynamic>;
      
      if (responseData['success'] == true && responseData['data'] != null) {
        return PatternData.fromJson(responseData['data'] as Map<String, dynamic>);
      } else {
        debugPrint('❌ Pattern parsing returned no data');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error parsing pattern URL: $e');
      return null;
    }
  }

  /// Check if a URL is a Ravelry pattern URL
  static bool isRavelryUrl(String url) {
    return url.contains('ravelry.com/patterns/');
  }
}

