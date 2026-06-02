// /lib/models/symbol_model.dart
// Agent B: Data contract for AAC symbols.
// Agent C imports this. Do NOT modify field names without updating Agent C.

import 'dart:convert';

/// Represents a single AAC symbol (pictogram + labels + audio).
///
/// Grid positions (gridX, gridY, gridPage) are FIXED at install time and
/// never change. This is the motor-planning guarantee per Phase 1 PRD.
///
/// Symbol IDs follow the format: {category_prefix}{rank}
///   F = food_drink, A = actions, P = people, L = places_social,
///   E = feelings_body, D = descriptors, M = emergency
class SymbolModel {
  final String id;
  final String labelEn;
  final String labelSi;
  final String labelTa;
  final String category;
  final String arasaacKeyword;
  final int priorityRank;
  final int gridX;
  final int gridY;
  final int gridPage;
  final bool isVisible;
  final String? audioEnPath;
  final String? audioSiPath;
  final String? audioTaPath;
  final String? categoryColor;

  const SymbolModel({
    required this.id,
    required this.labelEn,
    required this.labelSi,
    required this.labelTa,
    required this.category,
    required this.arasaacKeyword,
    required this.priorityRank,
    required this.gridX,
    required this.gridY,
    required this.gridPage,
    this.isVisible = true,
    this.audioEnPath,
    this.audioSiPath,
    this.audioTaPath,
    this.categoryColor,
  });

  /// Deserialize from SQLite row map.
  factory SymbolModel.fromMap(Map<String, dynamic> map) {
    return SymbolModel(
      id: map['id'] as String,
      labelEn: map['label_en'] as String,
      labelSi: map['label_si'] as String,
      labelTa: map['label_ta'] as String,
      category: map['category'] as String,
      arasaacKeyword: map['arasaac_keyword'] as String,
      priorityRank: map['priority_rank'] as int,
      gridX: map['grid_x'] as int,
      gridY: map['grid_y'] as int,
      gridPage: map['grid_page'] as int,
      isVisible: (map['is_visible'] as int) == 1,
      audioEnPath: map['audio_en_path'] as String?,
      audioSiPath: map['audio_si_path'] as String?,
      audioTaPath: map['audio_ta_path'] as String?,
      categoryColor: map['category_color'] as String?,
    );
  }

  /// Serialize to SQLite row map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label_en': labelEn,
      'label_si': labelSi,
      'label_ta': labelTa,
      'category': category,
      'arasaac_keyword': arasaacKeyword,
      'priority_rank': priorityRank,
      'grid_x': gridX,
      'grid_y': gridY,
      'grid_page': gridPage,
      'is_visible': isVisible ? 1 : 0,
      'audio_en_path': audioEnPath,
      'audio_si_path': audioSiPath,
      'audio_ta_path': audioTaPath,
      'category_color': categoryColor,
    };
  }

  /// Deserialize from bundled JSON (Symbol_Corpus_v1.json format).
  factory SymbolModel.fromJson(Map<String, dynamic> json) {
    final rank = json['priority_rank'] as int;
    final category = json['category'] as String;

    // Compute fixed grid position from priority rank within category.
    // 4 columns × 3 rows = 12 symbols per page.
    final zeroBasedIndex = _rankWithinCategory(category, rank);
    final gridX = zeroBasedIndex % 4;
    final gridY = zeroBasedIndex ~/ 4 % 3;
    final gridPage = (zeroBasedIndex ~/ 12) + 1;

    return SymbolModel(
      id: json['id'] as String,
      labelEn: json['label_en'] as String,
      labelSi: json['label_si'] as String,
      labelTa: json['label_ta'] as String,
      category: category,
      arasaacKeyword: json['arasaac_keyword'] as String,
      priorityRank: rank,
      gridX: gridX,
      gridY: gridY,
      gridPage: gridPage,
      isVisible: true,
      audioEnPath: null,
      audioSiPath: null,
      audioTaPath: null,
      categoryColor: _categoryColor(category),
    );
  }

  /// Returns a copy with updated audio path for the given language.
  SymbolModel copyWithAudioPath(String language, String? path) {
    return SymbolModel(
      id: id,
      labelEn: labelEn,
      labelSi: labelSi,
      labelTa: labelTa,
      category: category,
      arasaacKeyword: arasaacKeyword,
      priorityRank: priorityRank,
      gridX: gridX,
      gridY: gridY,
      gridPage: gridPage,
      isVisible: isVisible,
      audioEnPath: language == 'en' ? path : audioEnPath,
      audioSiPath: language == 'si' ? path : audioSiPath,
      audioTaPath: language == 'ta' ? path : audioTaPath,
      categoryColor: categoryColor,
    );
  }

  /// Returns a copy with updated visibility.
  SymbolModel copyWithVisibility(bool visible) {
    return SymbolModel(
      id: id,
      labelEn: labelEn,
      labelSi: labelSi,
      labelTa: labelTa,
      category: category,
      arasaacKeyword: arasaacKeyword,
      priorityRank: priorityRank,
      gridX: gridX,
      gridY: gridY,
      gridPage: gridPage,
      isVisible: visible,
      audioEnPath: audioEnPath,
      audioSiPath: audioSiPath,
      audioTaPath: audioTaPath,
      categoryColor: categoryColor,
    );
  }

  /// Get label for the given language code ('en', 'si', 'ta').
  String labelFor(String language) {
    switch (language) {
      case 'si':
        return labelSi;
      case 'ta':
        return labelTa;
      case 'en':
      default:
        return labelEn;
    }
  }

  /// Get audio path for the given language code.
  String? audioPathFor(String language) {
    switch (language) {
      case 'si':
        return audioSiPath;
      case 'ta':
        return audioTaPath;
      case 'en':
      default:
        return audioEnPath;
    }
  }

  /// Returns true if this symbol has a recording for the given language.
  bool hasRecordingFor(String language) => audioPathFor(language) != null;

  // ── Private helpers ──

  /// Map category name to display color (per PRD Section 4.1).
  static String _categoryColor(String category) {
    switch (category) {
      case 'food_drink':
        return '#4CAF50';
      case 'actions':
        return '#FF9800';
      case 'people':
        return '#2196F3';
      case 'places_social':
        return '#9C27B0';
      case 'feelings_body':
        return '#FFC107';
      case 'descriptors':
        return '#9E9E9E';
      case 'emergency':
        return '#F44336';
      default:
        return '#607D8B';
    }
  }

  /// Compute zero-based index within category from global priority rank.
  static int _rankWithinCategory(String category, int globalRank) {
    const categoryOffsets = {
      'food_drink': 0,
      'actions': 40,
      'people': 80,
      'places_social': 105,
      'feelings_body': 130,
      'descriptors': 160,
      'emergency': 180,
    };
    final offset = categoryOffsets[category] ?? 0;
    return globalRank - offset - 1;
  }

  @override
  String toString() => 'SymbolModel($id: $labelEn)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SymbolModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
