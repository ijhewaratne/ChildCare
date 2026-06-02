// lib/services/asset_service.dart
// Agent B: ok-computer
// Load bundled symbols from assets, copy to app documents for parent overrides.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Exception for asset operation failures.
class AssetServiceException implements Exception {
  final String message;
  final String? code;

  const AssetServiceException(this.message, {this.code});

  @override
  String toString() => 'AssetServiceException[$code]: $message';
}

/// Manages bundled symbol assets and their deployment to the app documents directory.
///
/// ## Design Rationale
/// Bundled assets (from `assets/symbols/`) are read-only at runtime.
/// To allow parents to override symbol images with custom photos,
/// we copy the bundled PNGs to the app documents directory on first launch.
/// The AAC board reads from documents, not from bundled assets directly.
///
/// ## Directory Structure (app documents)
/// ```
/// app_documents/
///   symbols/
///     bathroom.png
///     eat.png
///     water.png
///     ... (200 core symbols)
///   audio/
///     bathroom_si.m4a
///     ... (parent recordings)
/// ```
///
/// ## Override Workflow
/// 1. Parent taps "customize symbol" in UI
/// 2. [image_picker] captures new photo
/// 3. Photo replaces the PNG in documents directory
/// 4. Original bundled PNG is preserved (can be restored)
class AssetService {
  /// Relative path within app assets where symbol PNGs are bundled.
  static const String _bundleSymbolDir = 'assets/symbols';

  /// Subdirectory name in app documents for symbol images.
  static const String _docsSymbolDirName = 'symbols';

  /// File that tracks whether assets have been deployed.
  static const String _deployFlagFile = '.assets_deployed';

  bool _initialized = false;

  // ─────────────────────────────────────────────
  // Initialization
  // ─────────────────────────────────────────────

  /// Initialize asset service. Copies bundled symbols to documents if needed.
  /// Safe to call multiple times.
  ///
  /// Returns number of symbol images deployed (0 if already done).
  Future<int> init() async {
    if (_initialized) return 0;

    final docsDir = await getApplicationDocumentsDirectory();
    final symbolDir = Directory(p.join(docsDir.path, _docsSymbolDirName));

    // Create directories if needed
    if (!await symbolDir.exists()) {
      await symbolDir.create(recursive: true);
    }

    // Check if already deployed
    final flagFile = File(p.join(symbolDir.path, _deployFlagFile));
    if (await flagFile.exists()) {
      _initialized = true;
      return 0;
    }

    // Deploy bundled symbols
    final deployedCount = await _deployBundledSymbols(symbolDir);

    // Write flag file
    await flagFile.writeAsString(
      'deployed_at: ${DateTime.now().toIso8601String()}',
    );

    _initialized = true;
    debugPrint('[AssetService] Deployed $deployedCount symbols to documents.');
    return deployedCount;
  }

  Future<int> _deployBundledSymbols(Directory targetDir) async {
    int deployed = 0;

    try {
      // Load manifest to discover bundled assets
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final symbolAssets = manifest
          .listAssets()
          .where((path) =>
              path.startsWith('$_bundleSymbolDir/') &&
              (path.endsWith('.png') ||
                  path.endsWith('.jpg') ||
                  path.endsWith('.jpeg')))
          .toList();

      for (final assetPath in symbolAssets) {
        final fileName = p.basename(assetPath);
        final targetPath = p.join(targetDir.path, fileName);

        // Skip if already exists (parent may have customized)
        if (await File(targetPath).exists()) continue;

        try {
          final bytes = await rootBundle.load(assetPath);
          final buffer = bytes.buffer.asUint8List();
          await File(targetPath).writeAsBytes(buffer);
          deployed++;
        } catch (e) {
          debugPrint('[AssetService] Failed to deploy $assetPath: $e');
        }
      }
    } catch (e) {
      debugPrint('[AssetService] Manifest loading failed: $e');
      // Fallback: try known symbol list
      deployed = await _deployKnownSymbols(targetDir);
    }

    return deployed;
  }

  /// Fallback deployment using a hardcoded list of expected symbols.
  /// This handles cases where AssetManifest is not available.
  Future<int> _deployKnownSymbols(Directory targetDir) async {
    int deployed = 0;

    // Core symbols that must exist (subset for robustness)
    const coreSymbols = [
      'bathroom', 'eat', 'drink', 'water', 'sleep', 'yes', 'no',
      'help', 'hurt', 'sick', 'happy', 'sad', 'angry', 'scared',
      'mom', 'dad', 'teacher', 'friend', 'play', 'stop', 'go',
      'want', 'need', 'more', 'done', 'home', 'school', 'outside',
      'ball', 'book', 'tablet', 'music', 'hug', 'toothbrush',
      'bath', 'wash_hands', 'clothes', 'shoes', 'car', 'bus',
    ];

    for (final symbolId in coreSymbols) {
      final assetPath = '$_bundleSymbolDir/$symbolId.png';
      final targetPath = p.join(targetDir.path, '$symbolId.png');

      if (await File(targetPath).exists()) continue;

      try {
        final bytes = await rootBundle.load(assetPath);
        final buffer = bytes.buffer.asUint8List();
        await File(targetPath).writeAsBytes(buffer);
        deployed++;
      } catch (e) {
        debugPrint('[AssetService] Fallback deploy failed for $symbolId: $e');
      }
    }

    return deployed;
  }

  // ─────────────────────────────────────────────
  // Symbol Image Paths
  // ─────────────────────────────────────────────

  /// Get the absolute path to a symbol image in the documents directory.
  /// This is the path that UI widgets should use for Image.file().
  ///
  /// Returns null if the image does not exist.
  Future<String?> getSymbolImagePath(String symbolId) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final symbolPath = p.join(docsDir.path, _docsSymbolDirName, '$symbolId.png');

    if (await File(symbolPath).exists()) {
      return symbolPath;
    }

    // Try fallback to bundled asset (read-only)
    try {
      await rootBundle.load('$_bundleSymbolDir/$symbolId.png');
      // Return the asset path for Image.asset()
      return '$_bundleSymbolDir/$symbolId.png';
    } catch (_) {
      return null;
    }
  }

  /// Check if a custom symbol image exists (has been overridden by parent).
  Future<bool> hasCustomImage(String symbolId) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final symbolPath = p.join(docsDir.path, _docsSymbolDirName, '$symbolId.png');
    return File(symbolPath).exists();
  }

  // ─────────────────────────────────────────────
  // Custom Symbol Management
  // ─────────────────────────────────────────────

  /// Install a custom symbol image (from image_picker or camera).
  ///
  /// [sourcePath] — the temporary path from image_picker
  /// [symbolId] — the symbol to override
  ///
  /// The source file is COPIED (not moved) to preserve the temp file
  /// contract with image_picker.
  Future<String> installCustomImage({
    required String sourcePath,
    required String symbolId,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final symbolDir = Directory(p.join(docsDir.path, _docsSymbolDirName));

    if (!await symbolDir.exists()) {
      await symbolDir.create(recursive: true);
    }

    final targetPath = p.join(symbolDir.path, '$symbolId.png');

    // Backup original if this is first override
    final backupPath = p.join(symbolDir.path, '.$symbolId.original');
    final targetFile = File(targetPath);
    if (await targetFile.exists() && !await File(backupPath).exists()) {
      await targetFile.copy(backupPath);
    }

    // Copy new image
    final sourceFile = File(sourcePath);
    await sourceFile.copy(targetPath);

    debugPrint('[AssetService] Custom image installed: $targetPath');
    return targetPath;
  }

  /// Restore the original bundled image for a symbol.
  /// Returns true if restoration was successful.
  Future<bool> restoreOriginalImage(String symbolId) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final symbolDir = p.join(docsDir.path, _docsSymbolDirName);
    final backupPath = p.join(symbolDir, '.$symbolId.original');
    final targetPath = p.join(symbolDir, '$symbolId.png');

    final backupFile = File(backupPath);
    if (!await backupFile.exists()) {
      debugPrint('[AssetService] No backup found for $symbolId');
      return false;
    }

    await backupFile.copy(targetPath);
    await backupFile.delete();

    debugPrint('[AssetService] Restored original for $symbolId');
    return true;
  }

  /// Add a completely custom symbol with a new image.
  /// Used when parents create symbols not in the core 200.
  ///
  /// Returns the path where the image was stored.
  Future<String> addCustomSymbol({
    required String symbolId,
    required String sourcePath,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final symbolDir = Directory(p.join(docsDir.path, _docsSymbolDirName));

    if (!await symbolDir.exists()) {
      await symbolDir.create(recursive: true);
    }

    final targetPath = p.join(symbolDir.path, '${symbolId}_custom.png');
    await File(sourcePath).copy(targetPath);

    debugPrint('[AssetService] Custom symbol added: $targetPath');
    return targetPath;
  }

  // ─────────────────────────────────────────────
  // Utility
  // ─────────────────────────────────────────────

  /// Get all symbol image files currently in documents directory.
  /// Returns list of file paths.
  Future<List<String>> listSymbolImages() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final symbolDir = Directory(p.join(docsDir.path, _docsSymbolDirName));

    if (!await symbolDir.exists()) return [];

    final files = <String>[];
    await for (final entity in symbolDir.list()) {
      if (entity is File &&
          !p.basename(entity.path).startsWith('.') &&
          (entity.path.endsWith('.png') ||
              entity.path.endsWith('.jpg') ||
              entity.path.endsWith('.jpeg'))) {
        files.add(entity.path);
      }
    }

    return files;
  }

  /// Get total size of all symbol images in bytes.
  Future<int> getTotalSymbolImageSize() async {
    final paths = await listSymbolImages();
    int total = 0;

    for (final path in paths) {
      try {
        total += await File(path).length();
      } catch (_) {
        // Skip unreadable files
      }
    }

    return total;
  }

  /// Preload critical symbol images into memory for faster AAC board rendering.
  /// Should be called after init() during app startup.
  ///
  /// [symbolIds] — list of symbol IDs to preload (e.g., first page of AAC board)
  /// [maxCount] — maximum number of images to preload
  ///
  /// Returns number of images successfully preloaded.
  Future<int> preloadSymbols(List<String> symbolIds, {int maxCount = 24}) async {
    int loaded = 0;
    final toLoad = symbolIds.take(maxCount);

    for (final symbolId in toLoad) {
      try {
        final path = await getSymbolImagePath(symbolId);
        if (path != null && !path.startsWith('assets/')) {
          // File-based image — read into memory
          final file = File(path);
          if (await file.exists()) {
            await file.readAsBytes();
            loaded++;
          }
        } else if (path != null) {
          // Asset-based image — precache
          await rootBundle.load(path);
          loaded++;
        }
      } catch (e) {
        debugPrint('[AssetService] Preload failed for $symbolId: $e');
      }
    }

    debugPrint('[AssetService] Preloaded $loaded symbol images.');
    return loaded;
  }
}
