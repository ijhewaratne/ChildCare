// lib/services/caption_service.dart
// Shared caption generation contract plus default rule-free helpers.
//
// IMPLEMENTATION NOTE:
// Phase 1 uses [RuleBasedCaptionService] — string templates only, NO LLM.
// Phase 2 may swap in an AI-based implementation without changing UI code.

import '../models/symbol_model.dart';

/// Generates human-readable sentences from AAC symbol selections.
///
/// This is the interface that Agent C's UI code depends on.
/// The implementation is injected at app startup:
///
/// ```dart
/// // main.dart
/// final captionService = RuleBasedCaptionService(); // Phase 1
/// // final captionService = AiCaptionService(apiKey: '...'); // Phase 2
/// ```
///
/// ## Usage
/// ```dart
/// final caption = captionService.generateFirstThen('bath', 'story', 'en');
/// // → "First bath. Then story."
/// ```
abstract class CaptionService {
  /// Optional initialization hook for implementations that need assets or setup.
  /// Stateless implementations can rely on this default no-op.
  Future<void> initialize() async {}

  /// Generate a First-Then sentence from two symbol labels.
  ///
  /// [first] — label of the FIRST activity (e.g., "bath", "homework")
  /// [then] — label of the THEN activity (e.g., "story", "play")
  /// [lang] — language code: 'si' (Sinhala), 'ta' (Tamil), 'en' (English)
  ///
  /// Returns a complete sentence in the requested language.
  /// Falls back to English if the language is not supported.
  String generateFirstThen(String first, String then, String lang);

  /// Check if a language is supported by this caption service.
  bool supportsLanguage(String lang);

  /// List all supported language codes.
  List<String> get supportedLanguages;

  /// Generate a caption from a tapped symbol sequence.
  /// Default behavior is simple concatenation of localized labels.
  String generateCaption(List<SymbolModel> symbols, String lang) {
    if (symbols.isEmpty) return '';
    if (symbols.length == 1) return symbols.first.labelFor(lang);

    final labels = symbols.map((symbol) => symbol.labelFor(lang)).toList();
    var sentence = labels.join(' ').trim();
    if (sentence.isEmpty) return '';

    sentence = sentence[0].toUpperCase() + sentence.substring(1);
    if (!sentence.endsWith('.') &&
        !sentence.endsWith('?') &&
        !sentence.endsWith('!')) {
      sentence = '$sentence.';
    }

    return sentence;
  }

  /// Convenience helper for callers that already have concrete symbols.
  String generateFirstThenCaption(
    SymbolModel first,
    SymbolModel then,
    String lang,
  ) {
    return generateFirstThen(first.labelFor(lang), then.labelFor(lang), lang);
  }

  /// Default celebration/usage summary helper.
  String generateUsageSummary(Map<String, int> tapCounts, String lang) {
    if (tapCounts.isEmpty) {
      return _tr(
        lang,
        en: 'Your child is exploring the app!',
        si: 'ඔබේ දරුවා යෙදුම ගවේෂණය කරමින් සිටී!',
        ta: 'உங்கள் குழந்தை பயன்பாட்டை ஆராய்கிறார்கள்!',
      );
    }

    final sortedEntries = tapCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sortedEntries.first;

    return _tr(
      lang,
      en: 'Your child tapped \'${top.key}\' ${top.value} times.',
      si: 'ඔබේ දරුවා \'${top.key}\' ලකුණ ${top.value} වතාවක් තැබූවා.',
      ta: 'உங்கள் குழந்தை \'${top.key}\' ஐ ${top.value} முறைத் தட்டினார்கள்.',
    );
  }
}

String _tr(
  String lang, {
  required String en,
  required String si,
  required String ta,
}) {
  switch (lang) {
    case 'si':
      return si;
    case 'ta':
      return ta;
    case 'en':
    default:
      return en;
  }
}
