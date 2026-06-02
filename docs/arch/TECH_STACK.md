# Sahaya Voice — Technical Stack

## Platform
- **Framework**: Flutter 3.22+, Dart 3
- **minSdk**: Android 8.0 (API 26) — covers 95%+ of active Android devices in Sri Lanka
- **targetSdk**: 34 — Google Play compliance as of 2024

## Core Dependencies

| Package | Version | Purpose | Justification |
|---------|---------|---------|---------------|
| `sqflite` | ^2.3.0 | SQLite database | Battle-tested local relational DB; zero-config; handles structured data better than SharedPreferences |
| `provider` | ^6.1.0 | State management | Lightweight; built by Flutter team; sufficient for Phase 1 complexity; no code generation |
| `path_provider` | ^2.1.0 | File system paths | Required for accessing app documents/temporary directories across Android versions |
| `image_picker` | ^1.0.0 | Photo selection | Official Flutter plugin; handles camera + gallery with runtime permissions |
| `record` | ^5.0.0 | Audio recording | Supports AAC codec at specified sample rates; actively maintained |
| `audioplayers` | ^6.0.0 | Audio playback | Low-latency playback (<300ms achievable); supports multiple concurrent players |
| `flutter_nearby_connections` | ^1.1.0 | P2P device sharing | Wi-Fi Direct + Bluetooth fallback; no internet required; proven for offline file transfer |
| `permission_handler` | ^11.0.0 | Runtime permissions | Unified API for Bluetooth, storage, microphone, SMS permissions on Android |
| `encrypt` | ^5.0.0 | AES-256 encryption | Pure Dart implementation; no native dependencies; secures export/import payloads |
| `intl` | ^0.19.0 | Localization | Official Dart i18n; Sinhala/Tamil locale support; date/number formatting |
| `path` | ^1.9.0 | Path manipulation | Cross-compatible path joining; avoids Windows/Unix path separator issues |

## Development Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_test` | SDK | Unit and widget testing |
| `sqflite_common_ffi` | ^2.3.0 | SQLite in-memory testing (desktop FFI) |
| `mockito` | ^5.4.0 | Mock generation for service tests |
| `build_runner` | ^2.4.0 | Code generation for mocks |

## Audio Specification
- **Codec**: AAC (MPEG-4)
- **Sample Rate**: 22,050 Hz (mono)
- **Container**: .m4a
- **File Naming**: `{symbol_id}_{lang}.m4a` — e.g., `bathroom_si.m4a`
- **Max Duration**: 5 seconds per recording
- **Storage**: App documents directory (not external storage)

## Database
- **Engine**: SQLite via sqflite
- **Migration Strategy**: Versioned `onUpgrade` callbacks; re-installation checks bundled symbol seeding
- **First-Launch Target**: <2 seconds to interactive (async symbol preload with splash screen)

## Security
- **Export Encryption**: AES-256-CBC with 32-byte key derived from user passphrase + PBKDF2
- **Key Storage**: Android Keystore (not in SharedPreferences)
- **No network transmission** — all data stays on device

## Build Constraints
- **APK Target**: <80 MB
- **Installed Target**: <100 MB
- **RAM Target**: Runs on 2 GB RAM devices (Samsung J6, Nokia C1)
- **ProGuard**: Enabled for release builds
- **ABI Filters**: armeabi-v7a, arm64-v8a (drop x86, x86_64 for size)

## Architecture Pattern
- **Models**: Immutable Dart classes with `fromMap`/`toMap` for sqflite serialization
- **Services**: Singleton pattern; abstract interfaces where swappable (CaptionService)
- **UI**: Provider for reactive state; screens consume model imports only from `lib/models/`
- **No dependency injection framework** — manual service wiring in `main.dart`
