# Sahaya Voice

**Offline-first AAC app for non-verbal autistic children in Sri Lanka.**

> *"Every autistic child must have a voice, every exhausted parent must have a co-pilot, and no family should be bankrupted by disability tech."*

---

## What This Is

Sahaya Voice (සහාය Voice / சகாயம் Voice) is a free, open-source Android app that gives non-verbal autistic children a way to communicate using picture symbols and their parent's voice. It works entirely offline — no internet, no cloud, no subscriptions, no ads.

**Built for Sri Lanka's reality:**
- Works on 2 GB RAM devices (Samsung J6, Nokia C1)
- Functions without mobile data or Wi-Fi
- Labels in Sinhala, Tamil, and English
- Uses natural spoken forms, not formal dictionary language
- Culturally appropriate symbols (rice, curry, hopper, amma, appa, temple, tuk-tuk)

---

## Features

| Feature | Description |
|---------|-------------|
| **AAC Communication Board** | 200 symbols across 7 categories. Fixed-position motor-planning grid (research shows 45% faster symbol location). Parent-recorded voice audio. |
| **First-Then Schedule** | Two-slot visual schedule with countdown timer for managing transitions. |
| **Meltdown Helper** | Full-screen breathing guide (4-7-8 technique) + 6-step de-escalation cards + SOS SMS for parents. |
| **Crisis Card** | One-tap full-screen info for bystanders: child's name, triggers, how to help, emergency contact. |
| **Mood Logger** | 3-tap incident logger (mood → trigger → resolution) for pattern tracking. |
| **Offline Sharing** | Transfer profiles and recordings between devices via Wi-Fi Direct or Bluetooth — no internet needed. |
| **Parent Training** | 3 embedded videos: Getting Started, Recording Your Voice, First-Then for Transitions. |
| **Celebration Milestone** | Local encouragement notification at Day 7: *"Your child said 'water' 12 times because of you."* |

---

## Technical Stack

- **Framework:** Flutter 3.22+, Dart 3
- **Platform:** Android 8.0+ (API 26), targetSdk 34
- **State Management:** Provider only
- **Database:** sqflite (SQLite), local-only
- **Audio:** flutter_sound (AAC, mono, 22kHz, 64kbps)
- **Sharing:** flutter_p2p_connection (Wi-Fi Direct) + Bluetooth fallback
- **Symbols:** ARASAAC pictograms (CC BY-NC-SA)
- **Size Budget:** < 80 MB APK, < 100 MB installed

---

## Project Structure

```
sahaya-voice/
├── docs/                          # Agent A: Documentation
│   ├── Phase1_PRD.md             # Product Requirements Document
│   ├── Symbol_Corpus_v1.json     # 200 trilingual symbols
│   ├── CoDesign_Charter.md       # Governance framework
│   ├── Grant_Proposal_Template.md
│   ├── Clinic_Workflow.md
│   ├── Acceptance_Criteria.md
│   ├── Ethics_Charter.md
│   └── arch/
│       └── ARCHITECTURE.md       # System architecture
│
├── lib/
│   ├── main.dart                 # App entry + Provider setup
│   ├── models/                   # Agent B: Data contracts
│   │   ├── symbol_model.dart
│   │   ├── child_profile_model.dart
│   │   ├── mood_log_model.dart
│   │   ├── first_then_session_model.dart
│   │   └── app_settings_model.dart
│   ├── services/                 # Agent B: Business logic
│   │   ├── database_service.dart
│   │   ├── audio_service.dart
│   │   ├── caption_service.dart
│   │   └── sharing_service.dart
│   ├── providers/                # Agent C: State management
│   │   ├── settings_provider.dart
│   │   ├── symbol_provider.dart
│   │   ├── profile_provider.dart
│   │   ├── mood_log_provider.dart
│   │   ├── first_then_provider.dart
│   │   └── sharing_provider.dart
│   ├── screens/                  # Agent C: UI screens
│   │   ├── aac_board_screen.dart
│   │   ├── first_then_screen.dart
│   │   ├── meltdown_helper_screen.dart
│   │   ├── crisis_card_screen.dart
│   │   ├── mood_log_screen.dart
│   │   ├── settings_screen.dart
│   │   ├── sharing_screen.dart
│   │   └── video_player_screen.dart
│   ├── widgets/                  # Agent C: Reusable components
│   │   ├── symbol_cell.dart
│   │   ├── caption_bar.dart
│   │   ├── category_tabs.dart
│   │   └── crisis_card_button.dart
│   └── utils/
│       └── constants.dart
│
├── assets/
│   ├── symbols/                   # 200 ARASAAC PNGs (~6MB)
│   ├── audio/                     # Silent placeholders
│   ├── videos/                    # 3 training MP4s (~50MB)
│   └── caption_rules.json         # Grammar templates
│
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml
│
└── pubspec.yaml
```

---

## Build Instructions

### Prerequisites

- Flutter 3.22+ (`flutter doctor` to verify)
- Android SDK (minSdk 26, targetSdk 34)
- Android device or emulator (Android 8.0+)

### Clone and Build

```bash
# Clone the repo
git clone https://github.com/ijhewaratne/ChildCare.git
cd ChildCare

# Get dependencies
flutter pub get

# Build APK (debug)
flutter build apk --debug

# Build APK (release, size-optimized)
flutter build apk --release --split-debug-info=symbols/

# Install on device
flutter install
```

### Asset Setup

Before first build, populate the `assets/` directories:

```bash
# 1. Download 200 ARASAAC symbols (CC BY-NC-SA)
#    Place PNG files in assets/symbols/ as {id}.png (e.g., F001.png)
#    Total target: ~6MB

# 2. Generate silent audio placeholders
#    200 symbols × 3 languages = 600 empty .m4a files
#    Format: {symbol_id}_{lang}.m4a (e.g., F001_si.m4a)

# 3. Place parent training videos in assets/videos/
#    getting_started.mp4, recording_voice.mp4, first_then.mp4

# 4. Download NotoSans fonts
#    NotoSans-Regular.ttf, NotoSans-Bold.ttf
#    NotoSansSinhala-Regular.ttf, NotoSansSinhala-Bold.ttf
#    NotoSansTamil-Regular.ttf, NotoSansTamil-Bold.ttf
#    Place in assets/fonts/
```

---

## Symbol Corpus

The 200-symbol corpus is defined in `docs/Symbol_Corpus_v1.json`. Categories:

| Category | Count | Examples |
|----------|-------|----------|
| Food & Drink | 40 | rice, curry, hopper, string hoppers, water, milk, tea |
| Actions | 40 | eat, drink, sleep, play, help, go, want |
| People | 25 | amma, appa, akka, aiya, teacher, doctor, friend |
| Places & Social | 25 | home, school, temple, bus, tuk-tuk, toilet |
| Feelings & Body | 30 | happy, sad, pain, tummy ache, headache, fever |
| Descriptors | 20 | big, small, hot, cold, more, finished |
| Emergency | 20 | help, ambulance, medicine, allergy, bleeding |

All labels use **natural spoken Sinhala/Tamil**, not formal dictionary forms.

---

## Architecture Principles

1. **Offline-first.** Zero cloud dependencies. Everything works without internet.
2. **Fixed motor-planning grid.** Symbol positions never change. Research-validated.
3. **Parent voice, not robot voice.** Personalized recordings in any language.
4. **High contrast default.** Accessibility-first, 80×80dp minimum tap targets.
5. **Muted palette.** No red for non-emergency UI. Teal/blue for calm.
6. **SQLite single source of truth.** No SharedPreferences for structured data.
7. **Agent ownership.** Models in `lib/models/` (Agent B). Screens in `lib/screens/` (Agent C). No cross-over.

---

## Acceptance Criteria

| Gate | Target | How to Test |
|------|--------|-------------|
| Child validation | Non-verbal child requests water/food/toilet/pain in 7 days | Structured 7-day protocol with therapist |
| APK size | < 80 MB | `flutter build apk --release` |
| Cold start | < 2 seconds | `adb shell am start -W` |
| Audio latency | < 300 ms | High-speed camera or audio loopback |
| Setup time | < 10 minutes | Stopwatch, parent without therapist |
| Offline | 100% features | Airplane mode test |

Full criteria: `docs/Acceptance_Criteria.md`

---

## Co-Design Governance

- **4 autistic adult advisors** with binding veto power on awareness content
- **5 parent ambassadors** from Colombo, Gampaha, Anuradhapura, Jaffna, Batticaloa
- All materials reviewed for non-stigmatizing language
- Stipends paid (no reimbursement model)

Full charter: `docs/CoDesign_Charter.md`

---

## Ethics

- **License:** Apache 2.0 (open source)
- **Data:** Family-owned, local-only, never leaves device
- **No ads, no in-app purchases, no data sale**
- **Cannot be sold** without advisory council approval
- **No AI/ML** in Phase 1. Future AI requires ethics board review.

Full charter: `docs/Ethics_Charter.md`

---

## Contributors

This project is developed by a multi-agent team:

| Agent | Role | Owns |
|-------|------|------|
| **A** | deep-researcher | Documentation, content strategy, symbol corpus |
| **B** | Architecture & Data | Models, database, audio, captions, sharing |
| **C** | UI/UX | Screens, widgets, providers, user flows |
| **D** | Assets (future) | Symbol metadata, ARASAAC mapping, video scripts |

---

## Contact

- **Repository:** https://github.com/ijhewaratne/ChildCare
- **Partnership inquiries:** [email]
- **Clinical partner:** University of Kelaniya AAC Lab

---

*Sahaya means "support" in Sinhala and Tamil. This app is a promise, not a product.*
