# Sahaya Voice — Acceptance Criteria

**Version:** 1.0.0  
**Date:** 2026-06-02  
**Agent Owner:** Agent A (deep-researcher)  
**Status:** Draft pending co-design review  
**Purpose:** Define the minimum standards that must be met before Sahaya Voice Phase 1 can be released to families.

---

## 1. CHILD VALIDATION GATE (7-Day Test)

### The Standard

A non-verbal autistic child must successfully request **water, food, toilet, or pain relief** using the Sahaya Voice app within 7 days of first introduction. This is the **primary acceptance criterion**. All technical gates exist to serve this outcome.

### Why This Standard

The 7-day child validation gate is based on AAC implementation research showing that children with autism can learn to use symbol-based AAC for requesting within 5–10 sessions when motor-planning principles are followed (Thistle et al., 2018; Bedwani et al., 2015, LAMP approach). Requesting basic needs (water, food, toilet, pain) is the functional communication goal that matters most to families — not app downloads, not symbol counts, not technical sophistication.

### Validation Protocol

**Participant:** 1 non-verbal autistic child aged 4–12, recruited through University of Kelaniya AAC Lab or partner clinic  
**Parent:** Primary caregiver who can commit to 3 daily practice sessions of 5–10 minutes  
**Therapist Facilitator:** Available for initial setup (15 min) and mid-week check-in (5 min phone/WhatsApp)  
**Duration:** 7 consecutive days

#### Day 1: Setup (15 minutes with therapist)
- Therapist installs app on parent's Android device
- 5-symbol starter pack configured (water, food/toilet/pain/help + 1 preferred item)
- Parent records voice for all 5 symbols
- Parent shown how to model (parent taps symbol, then gives item)
- Parent given pictorial handout and WhatsApp contact

#### Days 1–7: Home Practice (Parent-led)
- Minimum 3 sessions per day, 5–10 minutes each
- Parent models tapping: taps symbol, says word aloud, gives item
- Child is encouraged but NOT forced to tap
- No pressure, no correction for random taps

#### Mid-Week Check-In (Day 3 or 4)
- Therapist messages parent via WhatsApp
- 3 questions: Has child looked at symbols? Has child touched any symbol? Any technical problems?
- Troubleshooting as needed

#### Day 7: Assessment
- Therapist visits home OR conducts video call OR parent reports via structured questions
- **PASS criterion:** Child has independently tapped at least one symbol and received the corresponding item at least once
- **RECORD:** Which symbol(s), how many times, any observed patterns

#### Definition of "Successfully Requested"

| Level | Description | Counts as Pass? |
|-------|-------------|-----------------|
| **Independent tap** | Child intentionally taps symbol without physical guidance | **YES** |
| **Guided tap** | Child taps with hand-over-hand assistance, then shows understanding | Partial (needs continued support) |
| **Eye gaze + reach** | Child looks at symbol and reaches toward device | Partial (emerging communication) |
| **No response** | No observable engagement with symbols | NO — requires protocol adjustment |

### Interpretation of Results

**If 1 child passes within 7 days:** Phase 1 passes child validation gate. Proceed to release.

**If child does not pass:**
1. Assess whether the issue is:
   - **Technical:** App crash, audio not playing, symbols not visible → Fix and retest
   - **Selection:** Wrong symbols chosen (not motivating) → Re-select with parent input
   - **Method:** Parent not modeling consistently → Additional parent coaching
   - **Child readiness:** Child may need more time → Extend to 14 days with support
2. Retest with adjusted protocol
3. If 3 children consecutively fail after protocol adjustment, halt release and conduct full review

---

## 2. TECHNICAL GATES

### Gate T1: APK Size

**Standard:** APK size < 80 MB  
**Measurement:** `flutter build apk --release` output file size  
**Rationale:** Many Sri Lankan families have limited data plans. App must be downloadable without Wi-Fi. Google Play also warns users for apps >100MB.

**Budget breakdown:**
| Component | Estimated Size |
|-----------|---------------|
| 200 ARASAAC PNG symbols | ~6 MB |
| 3 training videos (720p MP4) | ~50 MB |
| Silent audio placeholders (200 x 3 languages) | ~2 MB |
| NotoSans font files (Sinhala + Tamil) | ~1.5 MB |
| Flutter framework + app code | ~15 MB |
| SQLite database + bundled data | ~2 MB |
| **Total estimated** | **~76.5 MB** |
| **Buffer** | **~3.5 MB** |

**If over 80 MB:** Reduce video bitrate, compress symbols further with `pngquant`, or make videos downloadable (not bundled).

### Gate T2: Cold Start Time

**Standard:** App opens to interactive AAC board in < 2 seconds on first launch (fresh install, no cached data)  
**Measurement:** `adb shell am start -W com.sahaya.voice/.MainActivity` — report `TotalTime`  
**Test device:** Samsung Galaxy J6 (2018), 2GB RAM, Android 8.0  
**Method:** Uninstall app → reinstall → launch → measure. Repeat 5 times, take median.

**Optimization strategies:**
- Pre-populate SQLite from bundled JSON on first launch using batch inserts
- Lazy-load symbol images (show grid first, load images asynchronously)
- Initialize audio engine on first symbol tap, not at startup
- Minimize `main()` initialization; defer non-critical setup

### Gate T3: Audio Latency

**Standard:** < 300 ms from symbol tap to audible audio output  
**Measurement:** High-speed camera (120fps) recording of finger tap and speaker output; or audio loopback measurement via `MediaRecorder` + tone detection  
**Test device:** Samsung Galaxy J6, internal speaker  
**Method:** Tap symbol 10 times, measure latency for each. All 10 must be <300ms.

**Optimization strategies:**
- Pre-load audio files into memory on category switch
- Use `audioplayers` package with `AudioCache` for low-latency playback
- Decode AAC to PCM on app launch, store in ring buffer
- Avoid `MediaPlayer` — use `SoundPool` equivalent via Flutter

### Gate T4: Setup Time

**Standard:** Parent with no therapist help can set up app and have functional AAC board in < 10 minutes  
**Measurement:** Stopwatch from first app open to first successful parent-recorded symbol playback  
**Test participant:** Parent with basic smartphone skills, no AAC experience, no therapist present  
**Method:** Give parent phone with pre-installed app. Observer watches but does NOT help. Time the setup.

**Steps timed:**
1. App open → profile creation (child name, language selection)
2. 5-symbol starter pack selection
3. Parent PIN setup
4. Voice recording for 5 symbols
5. First tap-to-play verification

**If >10 minutes:** Simplify onboarding flow, reduce required steps, improve in-app guidance.

### Gate T5: Accessibility Compliance

**Standard:** All interactive elements meet minimum accessibility requirements  
**Measurement:** Manual inspection + Accessibility Scanner (Android)

| Check | Standard | Test |
|-------|----------|------|
| Tap target size | ≥ 80 x 80 dp | Ruler measurement on screenshot |
| High contrast mode | Default; text passes WCAG AA | a11y scanner / manual check |
| No red for non-emergency | Red (#F44336) only for Emergency category | Color inspection |
| Animation duration | ≤ 200ms, opacity fades only | Stopwatch / code review |
| No haptic feedback | Verify no `HapticFeedback` calls | Code search |
| Screen reader labels | All symbols have `contentDescription` | TalkBack navigation test |
| Font scaling | App respects system font size | Set font to largest, verify layout |

### Gate T6: Offline Functionality

**Standard:** 100% of Phase 1 features work without internet  
**Measurement:** Enable airplane mode, disable Wi-Fi, disable mobile data. Test every feature.

**Test checklist:**
- [ ] AAC board displays all 200 symbols
- [ ] Symbol tap plays parent-recorded audio
- [ ] Caption service generates sentences
- [ ] First-Then schedule runs with timer
- [ ] Meltdown Helper breathing animation works
- [ ] SOS SMS sends (SMS does not require internet)
- [ ] Crisis Card displays
- [ ] Mood Logger stores entries
- [ ] Bluetooth sharing transfers profile
- [ ] Training videos play (bundled, not streamed)
- [ ] App opens without network timeout delays

### Gate T7: Database Initialization

**Standard:** SQLite database initializes from bundled data in < 2 seconds  
**Measurement:** Timer from `openDatabase()` to first query returning results  
**Method:** Fresh install, first launch. Log timestamp at DB open and first successful SELECT.

**Optimization:**
- Ship pre-populated SQLite file in `assets/` instead of running INSERTs on first launch
- `sqflite` `openDatabase` with `readOnly: false` on copied file
- Alternative: Run migrations lazily; show UI immediately, populate DB in background

### Gate T8: Battery Efficiency

**Standard:** < 5% battery per hour of active use  
**Measurement:** Android Settings → Battery → Sahaya Voice, after 1 hour active use  
**Test:** Continuous symbol tapping and audio playback for 60 minutes on full charge.

---

## 3. CO-DESIGN VALIDATION GATES

### Gate C1: Co-Designer Approval

**Standard:** All 4 AAAC members and at least 4 of 5 PAC members approve the release  
**Process:** Show final app to each co-designer individually. Record their approval or concerns. Address all concerns before release.

### Gate C2: Language Review

**Standard:** All Sinhala and Tamil labels reviewed by native speakers for natural spoken forms  
**Process:** PAC members from each language community review all 200 symbols. Flag any labels that sound formal, bookish, or regionally inappropriate.

### Gate C3: Cultural Appropriateness

**Standard:** No symbols or content deemed culturally inappropriate by PAC  
**Checklist:**
- [ ] Religious symbols (temple, mosque, church) are respectful and inclusive
- [ ] Family terms (amma, appa) match how families actually refer to each other
- [ ] Food symbols represent Sri Lankan diet, not Western defaults
- [ ] No imagery or language that could reinforce stigma

---

## 4. PASS / FAIL SUMMARY MATRIX

| Gate | Category | Standard | Measurement | Owner |
|------|----------|----------|-------------|-------|
| **CHILD** | Validation | Request water/food/toilet/pain in 7 days | Structured 7-day protocol | Therapist + Parent |
| T1 | Technical | APK < 80 MB | `flutter build apk` output | Agent B |
| T2 | Technical | Cold start < 2s | `adb shell am start -W` | Agent B |
| T3 | Technical | Audio latency < 300ms | High-speed camera / audio loopback | Agent B |
| T4 | Technical | Setup < 10 min (no therapist) | Stopwatch, parent test | Agent C |
| T5 | Accessibility | WCAG 2.1 AA + project constraints | a11y scanner + manual | Agent C |
| T6 | Offline | 100% features without internet | Airplane mode test | Agent B |
| T7 | Database | DB init < 2s | Logged timestamps | Agent B |
| T8 | Performance | Battery < 5%/hour | Android battery monitor | Agent B |
| C1 | Co-design | 4/4 AAAC + 4/5 PAC approve | Individual review sessions | Agent A |
| C2 | Co-design | All labels reviewed | PAC sign-off sheet | Agent A |
| C3 | Co-design | No cultural concerns | PAC discussion | Agent A |

**Release Decision:**
- **ALL gates must pass** for v1.0.0 release
- If Child gate passes but technical gate fails: Fix technical issue, retest technical gate only
- If Child gate fails: Halt release, investigate, adjust protocol, retest

---

## 5. DOCUMENTATION CHECKLIST

Before release, the following must be complete:

- [ ] Phase 1 PRD updated to reflect final implementation
- [ ] Symbol Corpus v1.0 finalized and loaded in app
- [ ] Co-Design Charter signed by all parties
- [ ] Ethics Charter signed by all team members
- [ ] Clinic Workflow printed and distributed to partner clinics
- [ ] Parent handout printed in Sinhala and Tamil
- [ ] README.md in GitHub repo with build instructions
- [ ] LICENSE file (MIT or Apache 2.0)
- [ ] CHANGELOG.md with v1.0.0 entry
- [ ] All acceptance criteria test results documented

---

## 6. REFERENCES

- Thistle, J., Holmes, S., Horn, M. & Reum, A. (2018). Consistent Symbol Location Affects Motor Learning in Preschoolers Without Disabilities: Implications for Designing AAC Displays. *American Journal of Speech-Language Pathology*, 1–8.
- Bedwani, M., Bruck, S., Costley, D. (2015). Augmentative and Alternative Communication for Children with Autism Spectrum Disorder: An Evidence-Based Evaluation of the Language Acquisition through Motor Planning Programme. *Cogent Education*, 2(1).
- Light, J. & McNaughton, D. (2014). Communicative Competence for Individuals who require AAC. *Research, Policy, and Practice*.
- World Wide Web Consortium. (2018). *Web Content Accessibility Guidelines (WCAG) 2.1*.
- Google. (2024). *Android Accessibility Scanner User Guide*.
