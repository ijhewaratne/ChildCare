# Sahaya Voice — Agent C Integration Notes
## UI/Accessibility Engineer (ok-computer) Deliverables

---

## Files Delivered (22 files)

### Core Application
| File | Description |
|------|-------------|
| `lib/main.dart` | MaterialApp root, Provider setup, high-contrast theme, route table |
| `pubspec.yaml` | Dependencies: provider, sqflite, audioplayers, image_picker, url_launcher, flutter_tts, flutter_bluetooth_serial |
| `android/app/src/main/AndroidManifest.xml` | Permissions + Crisis Card activity shortcut |

### Screens (8 files)
| File | Route | Description |
|------|-------|-------------|
| `lib/screens/splash_screen.dart` | `/` | 2-sec static hold, auto-route to setup or grid |
| `lib/screens/profile_setup_screen.dart` | `/profile_setup` | 5-step wizard (name → photo → emergency → crisis text → triggers) |
| `lib/screens/aac_grid_screen.dart` | `/aac_grid` | THE CORE: 6×4 fixed grid, category tabs, symbol overlay, parent menu via long-press |
| `lib/screens/first_then_screen.dart` | `/first_then` | 2-slot visual schedule, 3-min shrinking timer, rule-based caption |
| `lib/screens/meltdown_helper_screen.dart` | `/meltdown_helper` | 4-step de-escalation, 4-7-8 breathing, SOS SMS |
| `lib/screens/crisis_card_screen.dart` | `/crisis_card` | Full-screen bystander info, tap-to-call emergency |
| `lib/screens/mood_logger_screen.dart` | `/mood_logger` | 3-tap flow (mood → trigger → resolution), weekly summary |
| `lib/screens/parent_dashboard_screen.dart` | `/parent_dashboard` | Training videos, mood history, Bluetooth share, backup export |

### Reusable Widgets (3 files)
| File | Description |
|------|-------------|
| `lib/widgets/symbol_button.dart` | 80×80dp tap target, image + label, no-ripple color-change feedback |
| `lib/widgets/category_tab.dart` | Horizontal scrollable, color-coded dots, active underline |
| `lib/widgets/audio_player_widget.dart` | Play icon + linear progress indicator, no waveforms |

### Model Stubs (Agent B owns these — field names are FINAL)
| File | Key Fields Used by UI |
|------|----------------------|
| `lib/models/symbol_model.dart` | `symbol_id`, `label_en`, `label_si`, `label_ta`, `category`, `image_path`, `audio_path_*`, `grid_x`, `grid_y` |
| `lib/models/mood_log_model.dart` | `mood`, `trigger`, `resolution`, `timestamp` |
| `lib/models/profile_model.dart` | `name`, `photo_path`, `emergency_contact_*`, `crisis_text_*`, `sensory_triggers` |
| `lib/models/first_then_model.dart` | `first_symbol_id`, `then_symbol_id`, `duration_seconds` |

### Service Stubs (Agent B owns implementations)
| File | Key Methods Called by UI |
|------|--------------------------|
| `lib/services/database_service.dart` | `initialize()`, `hasProfile()`, `insertProfile()`, `getCurrentProfile()`, `getSymbols()`, `insertMoodLog()`, `getRecentMoodLogs()`, `exportBackup()` |
| `lib/services/audio_service.dart` | `playSymbolAudio()`, `playTTS()` |
| `lib/services/bluetooth_share_service.dart` | `discoverAndShareProfile()`, `stopDiscovery()` |
| `lib/services/rule_based_caption_service.dart` | `generateFirstThenCaption()` |

---

## Integration Points for Other Agents

### Agent A (Docs/Content)
- Crisis card text templates are pre-filled in `profile_setup_screen.dart` Step 4
- Training video list in `parent_dashboard_screen.dart` references 3 video slots
- Parent video scripts go in `/content/` — UI reads from local assets when available

### Agent B (Data/Services) — CRITICAL
- **Database schema**: UI expects tables `profiles`, `symbols`, `mood_logs`, `first_then_schedules` with exact column names as in `database_service.dart`
- **Symbol grid positions**: `grid_x` (0-5), `grid_y` (0-3) are FIXED. Never sort/reorder in queries.
- **Audio paths**: Format `{symbol_id}_{lang}.m4a` (e.g., `want_en.m4a`)
- **Fill service stubs**: `AudioService.playTTS()`, `BluetoothShareService.discoverAndShareProfile()`, etc.
- **Seed 200 symbols**: Use ARASAAC PNGs at `assets/symbols/{symbol_id}.png`

### Agent D (Symbols/Content)
- Symbol images: `assets/symbols/{symbol_id}.png` (ARASAAC format)
- Audio recordings: `assets/audio/{symbol_id}_{lang}.m4a` (AAC, mono, 22kHz)
- Training videos: `assets/videos/training_1.mp4`, `training_2.mp4`, `training_3.mp4`
- Crisis text templates: Pre-filled in ProfileSetupScreen (editable by parent)

---

## Accessibility Compliance Checklist

| Requirement | Implementation |
|-------------|----------------|
| Min tap target 80×80dp | `SymbolButton` enforces via grid cell sizing |
| High contrast default | Theme uses `#000000` on `#F5F5F5`, black borders on inputs |
| No red for non-emergency | Teal primary, amber warnings, coral only for emergency category |
| Animations: opacity only, max 200ms | `AnimatedOpacity` + `AnimatedContainer` with 100-200ms durations |
| No bounce, parallax, haptics | None used anywhere |
| Sinhala/Tamil rendering | `fontFamily: 'NotoSans'` set globally in theme |
| No custom icon fonts | Only Material Icons used |
| Images disposed on tab change | `GridView.builder` handles this automatically |

---

## Memory Optimization for 2GB RAM Devices

- `GridView.builder` (not `GridView.count`) for lazy symbol loading
- `Image.asset` with `errorBuilder` handles missing symbol files gracefully
- No `cached_network_image` — everything is local/offline
- Audio player is a singleton via Provider
- Crisis card has zero animations
- Splash screen is static (no Lottie, no video)
