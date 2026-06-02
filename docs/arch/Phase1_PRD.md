# Sahaya Voice — Phase 1 Product Requirements Document

**Version:** 1.0.0-MVP  
**Date:** 2026-06-02  
**Status:** Draft for Co-Design Review  
**Agent Owner:** Agent A (deep-researcher)  
**Repository:** https://github.com/ijhewaratne/ChildCare

---

## 1. Vision Statement

Every autistic child in Sri Lanka must have a voice. Every exhausted parent must have a co-pilot. No family should be bankrupted by disability technology. Phase 1 of Sahaya Voice delivers exactly one thing: **Voice** — the ability for a non-verbal autistic child to communicate their basic needs, wants, and feelings using a trilingual AAC board that works entirely offline, on the cheapest Android devices their families already own.

The app is built for **Sri Lanka's specific reality**: intermittent electricity, expensive mobile data, 2 GB RAM devices, a severe shortage of speech therapists (approximately 50 qualified SLTs for 20 million people), and a multilingual population where the child may understand Sinhala or Tamil while the teacher uses English. It learns from but does not replicate Dialog's Athuru Mithuru (2018), which validated demand but remains cloud-dependent and lacks motor-planning consistency. Sahaya Voice is the first offline-first, motor-planning-based AAC designed specifically for Sri Lankan autistic children.

---

## 2. Phase 1 Scope — What We Build (IN)

| Feature | Description | Priority |
|---------|-------------|----------|
| **AAC Communication Board** | 200 core symbols across 7 categories, trilingual (Sinhala/Tamil/English), motor-planning grid with FIXED positions, parent-recorded voice audio per symbol | P0 |
| **First-Then Visual Schedule** | Two-slot visual schedule builder with draggable symbols and countdown timer, supporting transitions between activities | P0 |
| **Interactive Meltdown Helper** | Parent-facing de-escalation screen with animated breathing guide, step-by-step crisis protocol, and SOS SMS to emergency contact | P0 |
| **Crisis Card** | Static full-screen display for bystanders/strangers showing child's name, sensory triggers, communication preferences, and emergency contact — accessible in 1 tap from any screen | P0 |
| **Mood/Trigger/Resolution Logger** | Parent-facing 3-tap logging tool: select mood → select trigger → select resolution method. Stored locally with timestamp for pattern review | P1 |
| **Offline Device Sharing** | Bluetooth/Wi-Fi Direct sharing of child profiles, custom symbol packs, and recorded audio between devices without internet | P1 |
| **Parent Training Videos** | Three embedded video scripts (local MP4 files): "Getting Started with AAC", "Recording Your Voice", "First-Then for Transitions" | P1 |
| **Caption Service** | Rule-based text generator that reads symbol sequences and produces natural-language sentences (e.g., "First bath. Then story.") — NO LLM/AI | P1 |
| **Celebration Milestone** | Local encouragement notification to parent at Day 7 of consistent use, e.g., "You used the app 7 days. Your child said 'water' 12 times because of you." | P2 |

---

## 3. Phase 1 Scope — What We Do NOT Build (OUT)

The following items are explicitly excluded from Phase 1 to prevent scope creep and ensure the 6-week delivery timeline. They are documented here as future phase candidates.

| Item | Rationale for Exclusion | Future Phase |
|------|------------------------| ------------|
| Cloud sync, internet APIs, or server backends | Phase 1 must function 100% offline. Cloud introduces cost, privacy risk, and internet dependency. | Phase 2 |
| AI/LLM/MedGemma features | Rule-based captioning is sufficient. On-device AI would require >2GB RAM and increase APK size beyond 80MB. | Phase 3 |
| Full dynamic visual schedule builder | First-Then (2-slot) covers the most common transition scenario. Full schedules add cognitive load for Phase 1. | Phase 2 |
| Social games, peer matchmaker, or career modules | Out of scope for "Voice" phase. These require identity management and community infrastructure. | Phase 3+ |
| Text-to-Speech (TTS) voices | Parent recordings are more personalized, culturally appropriate, and work offline without additional packages. | Phase 2 (optional) |
| iOS support | Target hardware is low-cost Android. iOS development doubles testing matrix and build complexity. | Phase 2+ |
| Symbol editing/custom drawing | Parents can record audio and take photos; symbol drawing adds significant UI complexity. | Phase 2 |
| Multi-child profile management | Single child profile keeps data model simple. Multi-profile is a known Phase 2 requirement. | Phase 2 |
| Analytics or telemetry | Zero data leaves the device. Local usage counting only (for Celebration Milestone). | Phase 3 |

---

## 4. Detailed Feature Specifications

### 4.1 AAC Communication Board (P0)

**User Story:** As a non-verbal autistic child, I want to tap a picture and hear a familiar voice say the word, so that I can communicate my needs to anyone nearby.

**Grid Architecture:**
The AAC board uses a **fixed motor-planning grid** based on Language Acquisition through Motor Planning (LAMP) principles. Research by Thistle et al. (2018) demonstrated that preschoolers locating symbols on consistent-location grids improved response time from 6.0 seconds to 3.3 seconds over 5 sessions, while variable-location grids showed no improvement. Each symbol occupies a permanent `(grid_x, grid_y, page)` coordinate. Symbols never auto-sort, re-order, or change position based on frequency.

**Screen Layout:**
- **Top Bar (10% height):** Caption display showing current sentence being built + Clear button (X icon, 80x80dp tap target)
- **Category Tabs (8% height):** Horizontal scrollable tabs — Food/Drink, Actions, People, Places, Feelings, Descriptors, Emergency. Each tab 120dp wide, 80dp tall.
- **Symbol Grid (72% height):** 4 columns x 3 rows = 12 symbols per page. Each symbol cell 80x80dp minimum tap target. Swipe horizontal for pages within category.
- **Bottom Bar (10% height):** Play button (speaks full sentence), Home button, Settings gear (parent-protected)

**Symbol Cell Anatomy:**
- ARASAAC pictogram (500x500px source, displayed at ~120x120dp)
- Trilingual label (primary language large, secondary languages smaller below)
- Colored border indicating category (Food=green, Actions=orange, People=blue, Places=purple, Feelings=yellow, Descriptors=grey, Emergency=red outline ONLY — emergency category is the only permitted use of red in the UI)

**Audio Pipeline:**
- Format: AAC codec (MPEG-4), mono, 22.05 kHz, ~64 kbps
- File naming: `{symbol_id}_{lang_code}.m4a` (e.g., `001_si.m4a`, `001_ta.m4a`, `001_en.m4a`)
- Default: App ships with silent placeholder audio; parent records all voice
- Recording UI: Hold-to-record (≥500ms press), max 5 seconds per recording, waveform visual feedback
- Playback latency target: <300ms from tap to audio output

**Caption Service (Rule-Based):**
- Reads symbol sequence from grid taps
- Generates natural-language sentence using grammar templates
- Example templates: "[want] [water]" → "Water please." | "[feel] [sad]" → "I feel sad." | "[first] [bath] [then] [story]" → "First bath. Then story."
- Templates defined per category combination in `caption_rules.json`
- NO machine learning. NO API calls. Pure rule matching.

**User Flow:**
1. Child opens app → lands on last-used category (default: Food/Drink)
2. Child taps "water" symbol → audio "වතුර" plays, "water" appears in caption bar
3. Child taps "want" symbol → audio "ඕනේ" plays, caption updates to "Water please."
4. Child taps Play button → full sentence plays in sequence
5. Parent taps Settings → enters 4-digit PIN → accesses recording mode

---

### 4.2 First-Then Visual Schedule (P0)

**User Story:** As a parent, I want to show my child "First [non-preferred activity], Then [preferred activity]" with a countdown timer, so that transitions cause less anxiety and fewer meltdowns.

**Evidence Base:** Visual schedules with First-Then boards are among the most evidence-based tools for reducing transition-related meltdowns in autistic children. Up to 80% of autistic children experience time blindness (executive function deficit affecting time perception). The concrete visual pairing of a non-preferred activity with a preferred reward increases compliance and reduces anxiety (Bryan & Gast, 2000; Crozier & Tincani, 2007).

**Screen Layout:**
- **First Slot (top half):** Large symbol display (200x200dp) with activity label. Timer overlay when active.
- **Then Slot (bottom half):** Large symbol display (200x200dp) with reward/next activity label.
- **Arrow Between:** Animated right-pointing arrow (opacity fade, 200ms) reinforcing sequence
- **Timer Controls:** 1-min / 5-min / 10-min / Custom preset buttons (80x80dp each)
- **Start/Reset Button:** 80x80dp, teal color (#00897B)

**Timer Behavior:**
- Visual countdown: Circular progress ring around "First" symbol, color shifts from teal → amber → orange as time depletes
- Completion: Audio chime (gentle, not alarming), "First" symbol fades, "Then" symbol expands to center, confetti-free celebration (simple scale animation, 200ms)
- Child can tap "Then" symbol to hear the reward announced

**User Flow:**
1. Parent taps First-Then tab from main navigation
2. Parent taps "First" slot → AAC category browser opens → selects "bath" symbol
3. Parent taps "Then" slot → selects "story" symbol
4. Parent taps 5-minute timer → taps Start
5. Timer counts down visually; child sees bath symbol with shrinking ring
6. At 0:00, gentle chime plays, bath fades, story expands, child hears "Story time!"

---

### 4.3 Interactive Meltdown Helper (P0)

**User Story:** As a parent whose child is in meltdown, I need a calm, step-by-step guide that tells me exactly what to do, with a breathing animation to regulate myself, and a way to call for help if the situation becomes dangerous.

**Evidence Base:** Meltdown intervention follows 4 stages: Acceleration → Peak/Crisis → De-escalation → Recovery (Black, 2024). During acceleration, parents must lower all demands, reduce sensory input, use minimal language, and maintain safety. Breathing exercises for the parent are critical because parental dysregulation exacerbates child dysregulation.

**Screen Layout — Full Screen, Calm Colors Only:**
- **Background:** Deep teal (#004D40) — the darkest permitted color, proven calming
- **Breathing Animation (top 40%):** Expanding/contracting circle synchronized to 4-7-8 breathing (inhale 4s, hold 7s, exhale 8s). Text cue: "Breathe with me..."
- **Step Cards (middle 45%):** Swipeable cards showing current step:
  1. "Ensure safety — move sharp objects, block stairs" (amber accent)
  2. "Lower all demands — stop asking, stop talking" (amber accent)
  3. "Reduce sensory input — lights off, quiet, space" (amber accent)
  4. "Give space (stay nearby) — present but not hovering" (amber accent)
  5. "Wait for de-escalation — watch for reduced intensity" (teal accent)
  6. "Recovery — gentle return, no debrief yet" (teal accent)
- **SOS Button (bottom 15%):** Large amber button (120x80dp), "SOS — Send Help". Tapping opens confirmation dialog, then sends pre-written SMS to emergency contact: "SAHAYA SOS: [ChildName] needs immediate help. Location: [if available]. I am using the Meltdown Helper."

**Interaction Design:**
- No bounce animations. No parallax. No haptics.
- All transitions: opacity fades only, maximum 200ms duration
- Breathing circle: continuous, gentle scale transform (1.0x → 1.3x → 1.0x over 19-second cycle)
- Step cards: horizontal swipe, snap-to-card, no free scroll

**User Flow:**
1. Parent opens Meltdown Helper from main navigation (or quick-access floating button)
2. Breathing animation starts automatically; parent follows for 1-3 cycles
3. Parent swipes through step cards, following guidance
4. If child becomes physically unsafe, parent taps SOS → confirms → SMS sent
5. When child shows de-escalation signs, parent swipes to Step 5
6. App logs meltdown event (timestamp, duration if manually ended) to Mood Logger data

---

### 4.4 Crisis Card (P0)

**User Story:** When my child is in distress in public, I want to show strangers a clear, full-screen card that explains how to help without me needing to explain verbally.

**Purpose:** The Crisis Card is for BYSTANDERS, not the child. It appears on the parent's device but is designed to be shown to strangers, bus conductors, shopkeepers, or anyone encountering the child in distress.

**Screen Layout — Full Screen, Maximum Readability:**
- **Header (15%):** Large text: "MY NAME IS [child name]" in child's preferred language + English
- **Photo (20%):** Child's photo (if parent added one)
- **I CANNOT SPEAK banner (10%):** High-contrast banner, white text on teal background
- **Triggers Section (25%):** Bulleted list of sensory triggers (e.g., "Loud noises", "Crowded spaces", "Being touched unexpectedly")
- **How to Help (20%):** 3-4 bullet points (e.g., "Give space", "Speak slowly and calmly", "Do not touch me")
- **Emergency Contact (10%):** Name, relationship, phone number — callable via tap

**Access:**
- Floating button (80x80dp, teal with white medical cross) visible on ALL screens
- Tapping immediately shows Crisis Card (no PIN, no delay)
- Back gesture or tap "Close" returns to previous screen

---

### 4.5 Mood/Trigger/Resolution Logger (P1)

**User Story:** As a parent, I want to quickly log what happened before and after a difficult moment, so I can look for patterns and share useful information with my child's therapist.

**Design Principle:** 3 taps maximum. No typing required. Parent uses this during or immediately after a challenging incident.

**Screen Layout:**
- **Step 1 — Mood (taps 1):** 6 large emoji-like symbols (80x80dp each) in 2 rows:
  - Calm/Relaxed (teal), Happy/Engaged (green), Anxious/Worried (amber), Upset/Crying (orange), Angry/Aggressive (deep orange), In Pain (purple)
- **Step 2 — Trigger (tap 2):** 8 symbol buttons:
  - Loud noise, Bright light, Crowd, Transition denied, Physical discomfort, Tired, Hungry, Thirsty, Overheated, Unknown
- **Step 3 — Resolution (tap 3):** 6 symbol buttons:
  - Quiet space, Deep pressure, Water/Snack, Movement (walk/swing), Distraction, Time (waited it out), Medication, Other
- **Done Screen:** Shows summary: "[timestamp] — Anxious → Loud noise → Quiet space". Save button stores to SQLite. Optional: "Add note" opens text field (typing allowed but not required).

**Data Storage:**
- Stored in local SQLite table `mood_logs` with timestamp
- No cloud sync. Data exportable via Bluetooth/Wi-Fi Direct sharing
- Parent can view last 30 days in simple chronological list (no graphs in Phase 1)

---

### 4.6 Offline Device Sharing (P1)

**User Story:** As a parent, I want to send my child's profile and recorded symbols to their teacher's device or a new phone, without using internet or mobile data.

**Technical Approach:** Uses Wi-Fi Direct via `flutter_p2p_connection` package (BLE discovery + direct file transfer). Falls back to Bluetooth file transfer if Wi-Fi Direct unavailable.

**Shareable Content:**
- Child profile (name, photo, crisis text, triggers, emergency contact)
- Custom recorded audio files (`{symbol_id}_{lang}.m4a`)
- Mood log entries (optional, timestamp-filtered)
- Symbol pack customizations (hidden/shown symbols, reordering — though grid positions remain fixed)

**User Flow:**
1. Parent A opens Settings → "Share Profile" → selects content to share
2. App generates QR code containing Wi-Fi Direct credentials (SSID + PSK)
3. Parent B opens Settings → "Receive Profile" → scans QR code
4. Wi-Fi Direct connection established (no internet required)
5. Files transferred with progress bar. Typical transfer time: <2 minutes for full profile + 50 recordings
6. Parent B reviews imported content, confirms merge or overwrite

---

### 4.7 Parent Training Videos (P1)

**Format:** MP4 files (H.264), 720p, ~50MB total for 3 videos. Stored in `assets/videos/` and bundled with APK.

| Video | Duration | Script Summary |
|-------|----------|----------------|
| **01: Getting Started with AAC** | 4 min | What is AAC, why it helps, how to introduce the app to your child, the importance of modeling (you tap first, they watch), starting with 5 key symbols |
| **02: Recording Your Voice** | 3 min | Why your voice matters more than a robot voice, how to hold-to-record, tips for clear pronunciation, re-recording when needed, recording in multiple languages |
| **03: First-Then for Transitions** | 3 min | Why transitions are hard, how to set up First-Then, using the timer, staying consistent, what to do when it doesn't work at first |

**Video Player:** Simple full-screen player with play/pause, 10s rewind, and subtitle toggle (SRT files in EN/SI/TA).

---

### 4.8 Celebration Milestone (P2)

**Trigger:** App has been opened on 7 distinct days AND child has tapped symbols on at least 5 of those days.

**Notification Content (localized):**
- English: "You used Sahaya Voice for 7 days! Your child tapped '[most_used_symbol]' [count] times. You're building their voice together."
- Sinhala: "ඔබ දින 7ක් Sahaya Voice භාවිතා කළා! ඔබේ දරුවා '[symbol]' ලකුණ [count] වතාවක් තැබූවා. ඔබ එක්ව ඔවුන්ගේ හඬ ගොඩනඟමින් සිටිනවා."
- Tamil: "நீங்கள் 7 நாட்கள் Sahaya Voice பயன்படுத்தினீர்கள்! உங்கள் குழந்தை '[symbol]' ஐ [count] முறைத் தட்டினார்கள். நீங்கள் ஒன்றாக அவர்களின் குரலைக் கட்டுகிறீர்கள்."

**Delivery:** Local notification via `flutter_local_notifications`. No server, no FCM. Scheduled locally after Day 7 condition met.

---

## 5. User Personas

### Primary Persona: The Child
- **Age:** 4–12 years old
- **Condition:** Non-verbal autism, may have co-occurring intellectual disability
- **Device interaction:** Taps, swipes. May use fist or knuckle instead of fingertip.
- **Sensory needs:** Sensitive to bright lights, loud sounds, unexpected animations
- **Cognitive profile:** Strong visual processing, learns through repetition and motor patterns

### Secondary Persona: The Parent (Primary Caregiver)
- **Age:** 25–45 years old
- **Digital literacy:** Basic smartphone use, uses Facebook/YouTube, not tech-savvy
- **Stress level:** High — sleep-deprived, financially constrained, possibly stigmatized
- **Language:** Sinhala or Tamil first language; may know some English
- **Access to support:** May see a therapist monthly at most; relies on family/community

### Tertiary Persona: The Therapist
- **Setting:** Government hospital outpatient clinic or University of Kelaniya AAC Lab
- **Time with family:** 15–30 minutes per session
- **Needs:** Quick setup, clear instructions, ability to demonstrate and hand off

### Quaternary Persona: The Bystander
- **Setting:** Bus, shop, temple, public space
- **Needs:** Instant, clear information about how to help the distressed child

---

## 6. 6-Week Sprint Timeline

### Sprint 1: Foundation (Week 1)
**Theme:** Database, models, and audio pipeline

| Day | Agent | Deliverable |
|-----|-------|-------------|
| 1–2 | B | Finalize SQLite schema; create all Dart model classes (`Symbol`, `Profile`, `MoodLog`, `FirstThenSession`) |
| 2–3 | B | Implement `DatabaseService`: initialization (<2s), CRUD operations, migration handling |
| 3–4 | B | Implement `AudioService`: record (AAC/mono/22kHz), playback, file management, latency optimization |
| 4–5 | B | Implement `CaptionService`: rule-based sentence generation, grammar templates |
| 5 | A | Review and approve all model classes; confirm field names for Agent C integration |

**Sprint 1 Gate:** All models finalized. DB initializes in <2s on Samsung J6. Audio playback latency <300ms.

### Sprint 2: Core AAC Board (Week 2)
**Theme:** The grid, the symbols, the voice

| Day | Agent | Deliverable |
|-----|-------|-------------|
| 1–2 | C | Build `AACBoardScreen`: category tabs, fixed 4x3 grid, swipe pagination |
| 2–3 | C | Build `SymbolCell` widget: ARASAAC image display, trilingual labels, tap handling |
| 3–4 | C | Build `CaptionBar` widget: sentence display, clear button, play-full-sentence |
| 4–5 | C/D | Integrate 200-symbol corpus; wire audio playback per symbol; test grid positioning |
| 5 | B/C | Parent recording flow: hold-to-record UI, waveform, save to `{symbol_id}_{lang}.m4a` |

**Sprint 2 Gate:** Child can open app, tap symbols, hear audio, build sentences. Grid positions are fixed.

### Sprint 3: First-Then + Crisis Card (Week 3)
**Theme:** Schedules and safety

| Day | Agent | Deliverable |
|-----|-------|-------------|
| 1–2 | C | Build `FirstThenScreen`: two-slot layout, symbol picker, animated arrow |
| 2–3 | C | Timer implementation: circular countdown, presets, completion behavior |
| 3–4 | C | Build `CrisisCardScreen`: full-screen layout, trigger list, help instructions, emergency call |
| 4–5 | C | Floating Crisis Card button (80x80dp, all screens); quick access from any context |
| 5 | A/C | Write video scripts 01 and 02; prepare for recording |

**Sprint 3 Gate:** First-Then timer completes successfully. Crisis Card accessible in 1 tap from any screen.

### Sprint 4: Meltdown Helper + Mood Logger (Week 4)
**Theme:** Supporting the parent

| Day | Agent | Deliverable |
|-----|-------|-------------|
| 1–2 | C | Build `MeltdownHelperScreen`: breathing animation (4-7-8 cycle), step cards |
| 2–3 | C | SOS SMS flow: permission handling, message template, contact selection |
| 3–4 | C | Build `MoodLoggerScreen`: 3-tap flow (mood → trigger → resolution), summary view |
| 4–5 | C | Build `MoodLogListScreen`: chronological list, last 30 days view |
| 5 | B | Mood log SQLite operations; timestamp indexing |

**Sprint 4 Gate:** Breathing animation cycles correctly. SOS SMS sends. Mood log stores and retrieves.

### Sprint 5: Sharing + Training + Polish (Week 5)
**Theme:** Connectivity, education, refinement

| Day | Agent | Deliverable |
|-----|-------|-------------|
| 1–2 | B | Implement `SharingService`: Wi-Fi Direct group creation, file packaging, transfer protocol |
| 2–3 | C | Build `SharingScreen`: QR code generation, scan UI, transfer progress, import review |
| 3–4 | C | Video player integration; subtitle support (SRT); offline playback |
| 4–5 | C/D | Full trilingual string review; NotoSans font verification for Sinhala/Tamil rendering |
| 5 | ALL | Internal bug bash; performance profiling on 2GB RAM device |

**Sprint 5 Gate:** Two devices can share a profile without internet. Videos play with subtitles. All 3 languages render correctly.

### Sprint 6: Testing + Celebration + Release Prep (Week 6)
**Theme:** Validation and launch

| Day | Agent | Deliverable |
|-----|-------|-------------|
| 1–2 | C | Celebration Milestone: local notification logic, trigger detection, message personalization |
| 2–3 | ALL | Acceptance testing: 7-day child validation protocol, parent walkthrough |
| 3–4 | B/C | Final APK size optimization; asset compression; unused resource removal |
| 4–5 | A | Finalize all documentation: PRD update, clinic workflow, acceptance criteria sign-off |
| 5–6 | ALL | Release build; code freeze; tag v1.0.0 |

**Sprint 6 Gate:** APK <80MB. Cold start <2s. Audio latency <300ms. Setup <10 minutes without therapist.

---

## 7. Risk Analysis

### 7.1 Technical Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| **Audio recording latency exceeds 300ms** | Medium | High | Use `audio_session` + `flutter_sound` with optimized buffer sizes; test on actual 2GB devices early in Sprint 1 |
| **ARASAAC PNG symbols average >30KB** | Low | Medium | Compress with `oxipng` or `pngquant`; target 15-20KB per symbol; SVG fallback for larger symbols |
| **Wi-Fi Direct unreliable on low-end devices** | Medium | Medium | Implement Bluetooth fallback; test on Samsung J6 and Nokia C1 specifically |
| **Sinhala/Tamil text rendering issues** | Medium | High | Use NotoSans Sinhala/NotoSans Tamil fonts; test complex conjuncts (e.g., ස්ත්‍රී, ஸ்திரி); validate on Android 8.0 |
| **SQLite initialization >2 seconds** | Low | High | Pre-populate DB from bundled JSON; use `sqflite` batch inserts; lazy-load symbol images |
| **APK exceeds 80MB** | Medium | High | 200 ARASAAC PNGs (~6MB) + 3 videos (~50MB) + audio placeholders (~2MB) + app code (~5MB) = ~63MB. Monitor closely. |

### 7.2 Cultural & Regulatory Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| **Parent distrust of "Western" autism technology** | Medium | High | All content reviewed by Sri Lankan autistic advisors and parent ambassadors; use local terminology; avoid medicalized language |
| **Stigma prevents public Crisis Card usage** | Medium | Medium | Frame as "help card" not "disability card"; allow parent to customize displayed information; optional photo |
| **Dialog/Athuru Mithuru market entrenchment** | Medium | Medium | Differentiate on offline-first + motor planning + parent voice; partner with Kelaniya AAC Lab for clinical validation |
| **Government regulatory requirements for health apps** | Low | High | Consult Sri Lanka Medical Device Alert system; app is classified as assistive communication tool (not medical device); include disclaimer |
| **Language dialect variations (Jaffna vs. Colombo Tamil)** | Medium | Medium | Use natural spoken forms; plan for dialect customization in Phase 2; consult Tamil-speaking parents from both regions |

### 7.3 Sustainability Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| **Grant funding insufficient for Phase 2** | Medium | High | Diversify funding (UNICEF + Rotary + NSF + CSR); build measurable impact data in Phase 1 |
| **Developer attrition** | Low | High | Document all code thoroughly; use standard Flutter patterns; ensure any Flutter dev can pick up |
| **Co-designer burnout** | Medium | Medium | Pay stipends promptly; limit meeting frequency; offer async participation options; rotate advisors |

---

## 8. Non-Functional Requirements

| Requirement | Target | Measurement |
|-------------|--------|-------------|
| APK size | <80 MB | `flutter build apk --release` output |
| Installed app size | <100 MB | Android Settings → Apps → Sahaya Voice |
| Cold start time | <2 seconds | `adb shell am start -W` from launcher tap to first frame |
| Audio playback latency | <300 ms | Symbol tap to audio output via oscilloscope or slow-motion camera |
| Setup time (new parent, no therapist) | <10 minutes | Stopwatch from first open to functional AAC board with 5 recordings |
| Frame rate | 30 fps minimum | No dropped frames on Samsung J6 during normal use |
| Battery usage | <5% per hour of active use | Android battery monitor |
| Offline functionality | 100% | All features work with Wi-Fi and mobile data disabled |
| Accessibility | WCAG 2.1 AA | High contrast default; 80x80dp minimum tap targets; no red for non-emergency |

---

## 9. Data Model Summary (Agent B Owned)

The following models are owned by Agent B and defined in full in `/lib/models/`:

| Model | Key Fields | Purpose |
|-------|-----------|---------|
| `SymbolModel` | `id`, `label_en`, `label_si`, `label_ta`, `category`, `grid_x`, `grid_y`, `page`, `arasaac_keyword`, `priority_rank`, `audio_en_path`, `audio_si_path`, `audio_ta_path`, `is_visible` | Core AAC symbol data |
| `ChildProfile` | `id`, `name`, `preferred_name`, `photo_path`, `birth_date`, `primary_language`, `crisis_triggers_json`, `emergency_contact_name`, `emergency_contact_phone`, `emergency_contact_relationship`, `sensory_preferences_json`, `date_created` | Child identity and crisis info |
| `MoodLog` | `id`, `timestamp`, `mood_category`, `trigger_category`, `resolution_category`, `duration_minutes`, `notes`, `profile_id` | Parent logging entries |
| `FirstThenSession` | `id`, `first_symbol_id`, `then_symbol_id`, `timer_duration_seconds`, `completed`, `start_time`, `end_time` | Schedule session tracking |
| `AppSettings` | `profile_id`, `primary_language`, `secondary_language`, `tts_enabled` (false in P1), `high_contrast`, `pin_code`, `celebration_day_count`, `last_opened_date` | App configuration |

**Rule:** Agent C imports all models from `lib/models/`. Agent C does NOT create model classes.

---

## 10. Open Questions for Co-Design Review

1. Should the Crisis Card include a "I am not lost" / "My parent is nearby" message to prevent well-meaning strangers from calling police?
2. Should the Meltdown Helper include a "post-meltdown" parent self-care prompt (e.g., "Take 3 breaths for yourself before you debrief")?
3. What is the preferred Sinhala spoken form for "I want" — "මට ඕනේ" or "මට ඕන" or regional variant?
4. Should symbol audio default to a child's voice (parent records child) or parent's voice? Research supports parent's voice for emotional connection.
5. How should we handle siblings who also want to use the app — separate profiles (P2) or shared profile (P1)?

---

## 11. References

- Thistle, J., Holmes, S., Horn, M. & Reum, A. (2018). Consistent Symbol Location Affects Motor Learning in Preschoolers Without Disabilities: Implications for Designing AAC Displays. *American Journal of Speech-Language Pathology*, 1–8.
- Bedwani, M., Bruck, S., Costley, D. (2015). Augmentative and Alternative Communication for Children with Autism Spectrum Disorder: An Evidence-Based Evaluation of the Language Acquisition through Motor Planning Programme. *Cogent Education*, 2(1).
- Black, K. (2024). How to De-Escalate an Autistic Meltdown. *Child Mind Institute*.
- Bryan, L.C. & Gast, D.L. (2000). Teaching on-task and on-schedule behaviors to high-functioning children with autism via picture activity schedules. *Journal of Autism and Developmental Disorders*, 30(6), 553–567.
- Crozier, S. & Tincani, M. (2007). Effects of social stories on prosocial behavior of preschool children with autism spectrum disorders. *Journal of Autism and Developmental Disorders*, 37(9), 1803–1814.
- Muttiah, N. (2021). Ground Realities of Autism Spectrum Disorders in Sri Lanka. *University of Colombo Journal of Disability and Communication*.
- Dialog Axiata. (2018). Athuru Mithuru — Alternative and Augmentative Communication Application. *Dialog CSR Report*.
- University of Kelaniya. (2020). AAC Lab Services. Faculty of Medicine.
- Catala, A. (2025). Nothing About Us Without Us: Identifying Principles of Justice For Emancipatory Participatory Research in the Context of Neurodiversity. *Kennedy Institute of Ethics Journal*.
- ARASAAC. (2018). Norms for a Pictographic System. *Frontiers in Psychology*, 9, 2538.
