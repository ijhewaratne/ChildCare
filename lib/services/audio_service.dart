// lib/services/audio_service.dart
// Audio recording and playback service for parent-recorded symbol audio.
// Merged from the flutter_sound copy onto the live app API surface.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// Exception for audio operation failures.
class AudioServiceException implements Exception {
  final String message;
  final String? code;

  const AudioServiceException(this.message, {this.code});

  @override
  String toString() => 'AudioServiceException[$code]: $message';
}

/// Handles low-latency playback and parent voice recording for symbol audio.
///
/// Format: MPEG-4 (`.m4a`), AAC codec, mono, 22.05kHz, 64kbps.
/// File naming: `{symbol_id}_{lang}.m4a`
class AudioService extends ChangeNotifier {
  FlutterSoundPlayer? _player;
  FlutterSoundRecorder? _recorder;
  Future<void>? _initializationFuture;

  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isRecording = false;
  String? _currentlyPlayingPath;

  final _playbackStateController = StreamController<PlaybackState>.broadcast();
  Stream<PlaybackState> get playbackState => _playbackStateController.stream;

  final _recordingStateController =
      StreamController<RecordingState>.broadcast();
  Stream<RecordingState> get recordingState => _recordingStateController.stream;

  bool get isInitialized => _isInitialized;
  bool get isPlaying => _isPlaying;
  bool get isRecording => _isRecording;
  String? get currentlyPlayingPath => _currentlyPlayingPath;

  /// Initialize audio playback/recording engines.
  /// Safe to call multiple times.
  Future<void> initialize() {
    return _initializationFuture ??= _initializeInternal();
  }

  Future<void> _initializeInternal() async {
    if (_isInitialized) return;

    _player = FlutterSoundPlayer();
    _recorder = FlutterSoundRecorder();

    await _player!.openPlayer();
    await _recorder!.openRecorder();
    await _player!.setVolume(1.0);

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _ensureInitialized() async {
    await initialize();
    if (!_isInitialized || _player == null || _recorder == null) {
      throw const AudioServiceException(
        'Audio service failed to initialize',
        code: 'INIT_FAILED',
      );
    }
  }

  // ─────────────────────────────────────────────
  // Playback
  // ─────────────────────────────────────────────

  /// Play audio file at [path].
  /// Throws [AudioServiceException] when the file is missing.
  Future<Duration?> play(String path) async {
    await _ensureInitialized();

    final file = File(path);
    if (!file.existsSync()) {
      await _playFallbackBeep();
      throw AudioServiceException(
        'Audio file not found: $path',
        code: 'FILE_NOT_FOUND',
      );
    }

    if (_isPlaying) {
      await stop();
    }

    _isPlaying = true;
    _currentlyPlayingPath = path;
    _playbackStateController.add(PlaybackState(path: path, isPlaying: true));
    notifyListeners();

    try {
      final duration = await _player!.startPlayer(
        fromURI: path,
        codec: Codec.aacMP4,
        whenFinished: _onPlaybackComplete,
      );
      return duration;
    } catch (e) {
      _onPlaybackComplete();
      throw AudioServiceException(
        'Playback failed: $e',
        code: 'PLAY_FAILED',
      );
    }
  }

  /// Plays a sequence of file paths with a short gap between clips.
  Future<void> playSequence(List<String> filePaths) async {
    for (final path in filePaths) {
      await play(path);
      await _waitForPlaybackEnd();
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  Future<void> _waitForPlaybackEnd() async {
    while (_isPlaying) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Play audio for a symbol.
  ///
  /// Accepts either:
  /// - `playSymbolAudio('bathroom', 'si')`
  /// - `playSymbolAudio(symbolLikeObject, 'si')`
  Future<String?> playSymbolAudio(Object symbolOrId, [String? lang]) async {
    String? directPath;
    String? symbolId;
    final resolvedLang = (lang ?? 'en').toLowerCase();

    if (symbolOrId is String) {
      symbolId = symbolOrId;
    } else {
      final dynamic symbol = symbolOrId;
      directPath = _tryReadString(() => symbol.audioPathFor(resolvedLang)) ??
          _tryReadString(() => symbol.audioSiPath) ??
          _tryReadString(() => symbol.audioTaPath) ??
          _tryReadString(() => symbol.audioEnPath);
      symbolId = _tryReadString(() => symbol.id);
    }

    if (directPath != null && directPath.isNotEmpty) {
      await play(directPath);
      return directPath;
    }

    if (symbolId == null || symbolId.isEmpty) {
      return null;
    }

    final path = await getRecordingPath(symbolId, resolvedLang);
    if (!File(path).existsSync()) {
      return null;
    }

    await play(path);
    return path;
  }

  /// Stop current playback.
  Future<void> stop() async {
    if (_player == null || !_isPlaying) {
      _currentlyPlayingPath = null;
      return;
    }

    try {
      await _player!.stopPlayer();
    } catch (_) {}

    _onPlaybackComplete();
  }

  /// Alias kept for compatibility with the copy API.
  Future<void> stopPlayback() => stop();

  /// Pause current playback.
  Future<void> pause() async {
    if (_player == null || !_isPlaying) return;

    await _player!.pausePlayer();
    _isPlaying = false;
    _playbackStateController.add(
      PlaybackState(path: _currentlyPlayingPath, isPlaying: false),
    );
    notifyListeners();
  }

  void _onPlaybackComplete() {
    _isPlaying = false;
    _currentlyPlayingPath = null;
    _playbackStateController.add(const PlaybackState(isPlaying: false));
    notifyListeners();
  }

  Future<void> _playFallbackBeep() async {
    try {
      await _ensureInitialized();
      _isPlaying = true;
      notifyListeners();
      await _player!.startPlayer(
        fromDataBuffer: _placeholderBeepBytes,
        codec: Codec.pcm16,
        whenFinished: _onPlaybackComplete,
      );
    } catch (_) {
      _onPlaybackComplete();
    }
  }

  // ─────────────────────────────────────────────
  // Recording
  // ─────────────────────────────────────────────

  /// Start recording and return the output path.
  Future<String?> startRecording(
    String symbolId,
    String language, {
    int maxDurationSeconds = 5,
  }) async {
    await _ensureInitialized();

    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      throw const AudioServiceException(
        'Microphone permission denied',
        code: 'PERMISSION_DENIED',
      );
    }

    if (_isRecording) {
      await cancelRecording();
    }

    final outputPath = await _buildAudioPath(symbolId, language);
    final outputFile = File(outputPath);
    if (outputFile.existsSync()) {
      outputFile.deleteSync();
    }

    try {
      await _recorder!.startRecorder(
        toFile: outputPath,
        codec: Codec.aacMP4,
        sampleRate: 22050,
        bitRate: 64000,
      );
    } catch (e) {
      throw AudioServiceException(
        'Recording start failed: $e',
        code: 'RECORD_START_FAILED',
      );
    }

    _isRecording = true;
    _recordingStateController.add(RecordingState.recording);
    notifyListeners();

    if (maxDurationSeconds > 0) {
      Future.delayed(Duration(seconds: maxDurationSeconds), () async {
        if (_isRecording) {
          try {
            await stopRecording();
          } catch (_) {}
        }
      });
    }

    return outputPath;
  }

  /// Stop the current recording and return the resulting file path.
  Future<String?> stopRecording() async {
    if (_recorder == null || !_isRecording) {
      throw const AudioServiceException(
        'No recording in progress',
        code: 'NOT_RECORDING',
      );
    }

    try {
      final path = await _recorder!.stopRecorder();
      _isRecording = false;
      _recordingStateController.add(RecordingState.stopped);
      notifyListeners();

      if (path == null) {
        throw const AudioServiceException(
          'Recording failed — no output path',
          code: 'RECORDING_FAILED',
        );
      }

      final file = File(path);
      if (!file.existsSync() || file.lengthSync() == 0) {
        throw const AudioServiceException(
          'Recording produced empty file',
          code: 'EMPTY_RECORDING',
        );
      }

      return path;
    } catch (e) {
      _isRecording = false;
      _recordingStateController.add(RecordingState.stopped);
      notifyListeners();
      if (e is AudioServiceException) rethrow;
      throw AudioServiceException(
        'Recording stop failed: $e',
        code: 'RECORD_STOP_FAILED',
      );
    }
  }

  /// Cancel current recording and delete the partial file.
  Future<void> cancelRecording() async {
    if (_recorder == null || !_isRecording) return;

    try {
      final path = await _recorder!.stopRecorder();
      _isRecording = false;
      _recordingStateController.add(RecordingState.cancelled);
      notifyListeners();

      if (path != null) {
        final file = File(path);
        if (file.existsSync()) {
          file.deleteSync();
        }
      }
    } catch (e) {
      _isRecording = false;
      _recordingStateController.add(RecordingState.cancelled);
      notifyListeners();
      throw AudioServiceException(
        'Recording cancel failed: $e',
        code: 'RECORD_CANCEL_FAILED',
      );
    }
  }

  // ─────────────────────────────────────────────
  // File Management
  // ─────────────────────────────────────────────

  Future<String> _buildAudioPath(String symbolId, String lang) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(docsDir.path, 'audio'));
    if (!audioDir.existsSync()) {
      audioDir.createSync(recursive: true);
    }

    return p.join(audioDir.path, '${symbolId}_${lang.toLowerCase()}.m4a');
  }

  Future<String> getRecordingPath(String symbolId, String language) {
    return _buildAudioPath(symbolId, language);
  }

  Future<bool> hasRecording(String symbolId, String language) async {
    final path = await _buildAudioPath(symbolId, language);
    return File(path).existsSync();
  }

  Future<void> deleteRecording(String symbolId, String language) async {
    final path = await _buildAudioPath(symbolId, language);
    final file = File(path);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }

  Future<Map<String, String>> getSymbolRecordings(String symbolId) async {
    final result = <String, String>{};
    for (final lang in ['si', 'ta', 'en']) {
      final path = await _buildAudioPath(symbolId, lang);
      if (File(path).existsSync()) {
        result[lang] = path;
      }
    }
    return result;
  }

  Future<double?> getRecordingSizeKb(String symbolId, String language) async {
    final path = await _buildAudioPath(symbolId, language);
    final file = File(path);
    if (!file.existsSync()) return null;
    return file.lengthSync() / 1024.0;
  }

  Future<int> getTotalAudioSize() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(docsDir.path, 'audio'));
    if (!audioDir.existsSync()) return 0;

    int total = 0;
    await for (final entity in audioDir.list()) {
      if (entity is File && entity.path.endsWith('.m4a')) {
        total += entity.lengthSync();
      }
    }
    return total;
  }

  Future<int> cleanupOrphanedFiles(List<String> validSymbolIds) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(docsDir.path, 'audio'));
    if (!audioDir.existsSync()) return 0;

    int deleted = 0;
    await for (final entity in audioDir.list()) {
      if (entity is! File || !entity.path.endsWith('.m4a')) continue;

      final name = p.basenameWithoutExtension(entity.path);
      final underscoreIndex = name.lastIndexOf('_');
      if (underscoreIndex <= 0) continue;

      final symbolId = name.substring(0, underscoreIndex);
      if (!validSymbolIds.contains(symbolId)) {
        entity.deleteSync();
        deleted++;
      }
    }

    return deleted;
  }

  // ─────────────────────────────────────────────
  // Disposal
  // ─────────────────────────────────────────────

  @override
  void dispose() {
    unawaited(stop());
    unawaited(_player?.closePlayer() ?? Future<void>.value());
    unawaited(_recorder?.closeRecorder() ?? Future<void>.value());
    unawaited(_playbackStateController.close());
    unawaited(_recordingStateController.close());
    super.dispose();
  }

  static String? _tryReadString(String? Function() read) {
    try {
      final value = read();
      if (value == null || value.trim().isEmpty) return null;
      return value;
    } catch (_) {
      return null;
    }
  }

  static final Uint8List _placeholderBeepBytes = _generateBeep();

  static Uint8List _generateBeep() {
    const sampleRate = 22050;
    const durationSeconds = 0.15;
    final sampleCount = (sampleRate * durationSeconds).toInt();
    final bytes = BytesBuilder();

    for (var i = 0; i < sampleCount; i++) {
      final t = i / sampleRate;
      final envelope = t < 0.01
          ? t / 0.01
          : t > durationSeconds - 0.01
              ? (durationSeconds - t) / 0.01
              : 1.0;
      final sign = (i ~/ 11) % 2 == 0 ? 1 : -1;
      final sample = (32767 * 0.2 * envelope * sign).toInt();
      bytes.addByte(sample & 0xFF);
      bytes.addByte((sample >> 8) & 0xFF);
    }

    return bytes.toBytes();
  }
}

class PlaybackState {
  final String? path;
  final bool isPlaying;

  const PlaybackState({this.path, required this.isPlaying});

  @override
  String toString() => 'PlaybackState(path: $path, playing: $isPlaying)';
}

enum RecordingState {
  idle,
  recording,
  stopped,
  cancelled,
}
