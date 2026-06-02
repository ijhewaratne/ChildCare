// lib/services/rule_based_caption_service.dart
// Agent B: ok-computer
// Rule-based caption generation — string templates only. NO LLM. NO AI.
//
// This implementation uses simple string interpolation with language-specific
// templates. It is deterministic, offline, zero-latency, and requires no
// external dependencies or API keys.
//
// Phase 1 ONLY. Replace with AI implementation in Phase 2 if needed.

import 'caption_service.dart';

/// Rule-based caption service using static string templates.
///
/// Supports three languages with culturally appropriate phrasing:
/// - English: "First {first}. Then {then}."
/// - Sinhala: "පළමු {first}. පසුව {then}."
/// - Tamil: "முதலில் {first}. பின்னர் {then}."
///
/// ## Extension
/// To add more languages, add entries to [_templates] map.
/// To add more sentence types, add new methods following the same pattern.
class RuleBasedCaptionService extends CaptionService {
  // ─────────────────────────────────────────────
  // Language Templates
  // ─────────────────────────────────────────────

  /// Templates for First-Then sentences.
  /// Key: language code ('si', 'ta', 'en')
  /// Value: template function (first, then) → sentence
  static final Map<String, String Function(String, String)> _templates = {
    // English — simple, direct, autism-friendly
    'en': (first, then) => 'First $first. Then $then.',

    // Sinhala — culturally natural phrasing
    // "පළමු [activity]. පසුව [reward]."
    'si': (first, then) => 'පළමු $first. පසුව $then.',

    // Tamil — culturally natural phrasing
    // "முதலில் [activity]. பின்னர் [reward]."
    'ta': (first, then) => 'முதலில் $first. பின்னர் $then.',
  };

  /// Templates for single-symbol statements (AAC board output).
  static final Map<String, String Function(String)> _singleTemplates = {
    'en': (symbol) => symbol,
    'si': (symbol) => symbol,
    'ta': (symbol) => symbol,
  };

  /// Language display names for UI reference.
  static const Map<String, String> languageNames = {
    'en': 'English',
    'si': 'සිංහල',
    'ta': 'தமிழ்',
  };

  /// Fallback language if requested language is not supported.
  static const String _fallbackLang = 'en';

  // ─────────────────────────────────────────────
  // CaptionService Implementation
  // ─────────────────────────────────────────────

  @override
  String generateFirstThen(String first, String then, String lang) {
    final normalizedLang = _normalizeLang(lang);
    final template = _templates[normalizedLang] ?? _templates[_fallbackLang]!;

    // Clean inputs — remove trailing periods to avoid double periods
    final cleanFirst = _sanitizeInput(first);
    final cleanThen = _sanitizeInput(then);

    return template(cleanFirst, cleanThen);
  }

  @override
  bool supportsLanguage(String lang) {
    return _templates.containsKey(_normalizeLang(lang));
  }

  @override
  List<String> get supportedLanguages => _templates.keys.toList();

  // ─────────────────────────────────────────────
  // Extended API (beyond base interface)
  // ─────────────────────────────────────────────

  /// Generate a single-symbol caption (just the label itself).
  /// Used when child taps a single symbol on the AAC board.
  String generateSingle(String symbol, String lang) {
    final normalizedLang = _normalizeLang(lang);
    final template =
        _singleTemplates[normalizedLang] ?? _singleTemplates[_fallbackLang]!;
    return template(_sanitizeInput(symbol));
  }

  /// Generate a sentence from multiple tapped symbols (AAC board sentence strip).
  ///
  /// e.g., ["I", "want", "water"] → "I want water."
  ///
  /// [symbols] — ordered list of symbol labels tapped by the child
  /// [lang] — language code
  ///
  /// Returns joined sentence with period at end.
  String generateSentence(List<String> symbols, String lang) {
    if (symbols.isEmpty) return '';
    if (symbols.length == 1) return generateSingle(symbols.first, lang);

    final cleanSymbols = symbols.map(_sanitizeInput).toList();

    // Join with spaces, capitalize first letter
    var sentence = cleanSymbols.join(' ');
    sentence = _capitalizeFirst(sentence);

    // Add trailing period if not present
    if (!sentence.endsWith('.') &&
        !sentence.endsWith('?') &&
        !sentence.endsWith('!')) {
      sentence = '$sentence.';
    }

    return sentence;
  }

  /// Generate a First-Then sentence using symbol IDs (looked up from labels).
  ///
  /// This is a convenience method that UI code can use directly when
  /// only symbol IDs are available.
  ///
  /// [firstLabel] — display label of the FIRST symbol
  /// [thenLabel] — display label of the THEN symbol
  /// [lang] — language code
  ///
  /// Returns the formatted sentence.
  String generateFromLabels({
    required String firstLabel,
    required String thenLabel,
    required String lang,
  }) {
    return generateFirstThen(firstLabel, thenLabel, lang);
  }

  // ─────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────

  /// Normalize language code to supported format.
  /// Handles common variants: 'sin' → 'si', 'tam' → 'ta', 'eng' → 'en'
  static String _normalizeLang(String lang) {
    final lower = lang.toLowerCase().trim();
    switch (lower) {
      case 'sin':
      case 'sinhala':
      case 'si':
        return 'si';
      case 'tam':
      case 'tamil':
      case 'ta':
        return 'ta';
      case 'eng':
      case 'english':
      case 'en':
      default:
        return 'en';
    }
  }

  /// Sanitize user-provided symbol text to prevent formatting issues.
  static String _sanitizeInput(String input) {
    return input
        .trim()
        .replaceAll(RegExp(r'\.+$'), '') // Remove trailing periods
        .replaceAll(RegExp(r'\s+'), ' '); // Collapse multiple spaces
  }

  /// Capitalize the first character of a string.
  static String _capitalizeFirst(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }
}
