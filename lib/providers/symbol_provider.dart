// /lib/providers/symbol_provider.dart
// Agent C: ChangeNotifier for AAC symbol grid state + caption building.

import 'package:flutter/foundation.dart';

import '../services/database_service.dart';
import '../services/audio_service.dart';
import '../services/caption_service.dart';
import '../models/symbol_model.dart';

class SymbolProvider extends ChangeNotifier {
  final DatabaseService _db;

  List<SymbolModel> _allSymbols = [];
  List<SymbolModel> _currentSymbols = [];
  String _currentCategory = 'food_drink';
  int _currentPage = 1;
  final List<SymbolModel> _sentence = [];
  bool _isLoading = true;
  String? _lastPlayedSymbolId;

  // Tap counting for celebration milestone.
  final Map<String, int> _tapCounts = {};

  SymbolProvider(this._db);

  // ── Getters ──
  List<SymbolModel> get currentSymbols => _currentSymbols;
  String get currentCategory => _currentCategory;
  int get currentPage => _currentPage;
  List<SymbolModel> get sentence => List.unmodifiable(_sentence);
  bool get isLoading => _isLoading;
  String? get lastPlayedSymbolId => _lastPlayedSymbolId;
  bool get hasSentence => _sentence.isNotEmpty;
  Map<String, int> get tapCounts => Map.unmodifiable(_tapCounts);

  int get maxPage {
    final catSymbols = _allSymbols.where((s) => s.category == _currentCategory && s.isVisible);
    if (catSymbols.isEmpty) return 1;
    return catSymbols.map((s) => s.gridPage).reduce((a, b) => a > b ? a : b);
  }

  // ── Initialization ──

  Future<void> initialize() async {
    await _loadSymbols();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadSymbols() async {
    _allSymbols = await _db.rawQuery(
          'SELECT * FROM symbols ORDER BY priority_rank ASC',
        ).then(
          (rows) => rows.map((r) => SymbolModel.fromMap(r)).toList(),
        );
    await _filterCategory(_currentCategory);
  }

  // ── Category / Page Navigation ──

  Future<void> setCategory(String category) async {
    _currentCategory = category;
    _currentPage = 1;
    await _filterCategory(category);
    notifyListeners();
  }

  void nextPage() {
    if (_currentPage < maxPage) {
      _currentPage++;
      _filterCategory(_currentCategory);
      notifyListeners();
    }
  }

  void prevPage() {
    if (_currentPage > 1) {
      _currentPage--;
      _filterCategory(_currentCategory);
      notifyListeners();
    }
  }

  Future<void> _filterCategory(String category) async {
    _currentSymbols = await _db.getSymbolsForPage(category, _currentPage);
  }

  // ── Symbol Tapping & Sentence Building ──

  /// Called when child taps a symbol.
  void tapSymbol(SymbolModel symbol) {
    _sentence.add(symbol);
    _lastPlayedSymbolId = symbol.id;

    // Track tap counts for celebration.
    _tapCounts[symbol.labelEn] = (_tapCounts[symbol.labelEn] ?? 0) + 1;

    notifyListeners();
  }

  void clearSentence() {
    _sentence.clear();
    notifyListeners();
  }

  void removeLastSymbol() {
    if (_sentence.isNotEmpty) {
      _sentence.removeLast();
      notifyListeners();
    }
  }

  /// Generate caption from current sentence.
  String getCaption(String language) {
    if (_sentence.isEmpty) return '';
    // Will be called by UI with CaptionService.
    return _sentence.map((s) => s.labelFor(language)).join(' ');
  }

  // ── Visibility (parent-controlled) ──

  Future<void> setSymbolVisible(String symbolId, bool visible) async {
    await _db.setSymbolVisible(symbolId, visible);
    await _loadSymbols();
    notifyListeners();
  }

  // ── Audio Path Updates ──

  Future<void> updateSymbolAudio(String symbolId, String language, String? path) async {
    await _db.updateSymbolAudio(symbolId, language, path);
    await _loadSymbols();
    notifyListeners();
  }
}
