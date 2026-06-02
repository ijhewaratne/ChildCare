# Sahaya Voice — Ethics & Data Policy
## UNCRPD Compliance · Child Rights-First Design · Offline-First Privacy

---

## 1. Guiding Principles

### 1.1 UN Convention on the Rights of Persons with Disabilities (UNCRPD)
Sahaya Voice is designed in alignment with:

- **Article 3:** Respect for inherent dignity, individual autonomy, and independence
- **Article 7:** Children with disabilities have the right to express their views freely
- **Article 21:** Freedom of expression and opinion, including the freedom to seek, receive, and impart information and ideas on an equal basis with others
- **Article 24:** Right to education (communication access as prerequisite)
- **Article 25:** Right to the enjoyment of the highest attainable standard of health
- **Article 26:** Habilitation and rehabilitation — AAC as habilitation tool

**We interpret Article 21 as requiring free access to AAC for all non-verbal persons.** Not "affordable." Not "subsidized." Free.

### 1.2 Our Core Ethical Commitments

1. **Communication is a human right** — not a premium feature, not a therapy goal, not a privilege.
2. **The child's data belongs to the child** — we collect nothing we don't absolutely need.
3. **Parents are co-pilots, not surveillance operators** — the app empowers, not monitors.
4. **Cultural respect** — built by and for Sri Lankan families, not imported and translated.
5. **No financial barrier** — free forever. No subscriptions. No freemium. No data sales.
6. **Offline-first is a privacy feature** — if data never leaves the device, it cannot be breached, subpoenaed, or monetized.

---

## 2. Data Collection Policy

### 2.1 What We Collect: NOTHING on a server
Sahaya Voice is **100% offline**. All data stays on the device.

| Data Type | Stored Where | Shared? | Encrypt? | Purpose |
|-----------|-------------|---------|----------|---------|
| Child's name | Device SQLite | Never | No | Crisis card display |
| Child's photo | Device file system | Never | No | Crisis card, profile |
| Emergency contact | Device SQLite | Never | No | SOS SMS, crisis card |
| Crisis card text | Device SQLite | Never | No | Bystander display |
| Sensory triggers | Device SQLite | Never | No | Meltdown helper context |
| Mood logs | Device SQLite | Never | No | Parent pattern recognition |
| Parent audio recordings | Device file system | Never | No | AAC voice output |
| Symbol tap data | NOWHERE | N/A | N/A | Not logged |
| Location | NOWHERE | N/A | N/A | Not collected |
| Usage analytics | NOWHERE | N/A | N/A | Not collected |
| Device ID | NOWHERE | N/A | N/A | Not collected |
| IP address | NOWHERE | N/A | N/A | App works offline |

### 2.2 What We Do NOT Collect

The following are **explicitly excluded** from Phase 1 and all future phases:

- ❌ Cloud accounts or user registration
- ❌ Behavioral tracking or analytics
- ❌ GPS location
- ❌ Browsing history or device usage outside the app
- ❌ Third-party SDKs (Facebook, Google Analytics, Firebase, etc.)
- ❌ Advertising identifiers (AAID/IDFA)
- ❌ Crash reporting that includes personal data
- ❌ Machine learning training data from children's communication
- ❌ Biometric data

### 2.3 Bluetooth/Wi-Fi Direct Sharing

When parents choose to share a profile with another device:

- **Method:** Peer-to-peer Bluetooth or Wi-Fi Direct
- **Data shared:** Profile text + symbol pack + audio recordings
- **Server involved:** None. Direct device-to-device only.
- **Encryption:** Not implemented in Phase 1 (range-limited physical proximity mitigates risk)
- **Consent:** Explicit user action required (tap "Share Profile" button)
- **Logging:** No log of sharing events is kept

---

## 3. Child Rights Framework

### 3.1 AAC as a Right, Not a Product

> "Augmentative and alternative communication (AAC) refers to ways (other than speech) that are used to send a message from one person to another. People who have complex communication needs may use AAC to communicate. Everyone has the right to communicate." — ASHA

Sahaya Voice operates on the principle that:

1. **Every person has a right to communicate** their needs, preferences, thoughts, and feelings.
2. **AAC is not a "last resort"** after years of failed speech therapy. It should be introduced early.
3. **AAC does not impede speech development** — research consistently shows it supports speech emergence.
4. **Parents cannot be expected to pay** for a basic human right. This app is free.

### 3.2 Autistic-Specific Ethical Considerations

Based on autistic self-advocacy community input and research:

| Principle | Implementation |
|-----------|---------------|
| **Nothing About Us Without Us** | Future phases will include autistic adult consultants in design decisions |
| **Presume Competence** | UI never infantilizes; symbols are age-neutral |
| **Respect Stimming & Sensory Needs** | Meltdown Helper validates sensory overwhelm rather than suppressing it |
| **No Behaviorist Coercion** | No ABA-style reward systems. No "compliance" tracking. |
| **Communication, Not Performance** | Child can tap the same symbol 47 times. No discouragement. |
| **Identity-First Language** | "Autistic child" not "child with autism" — respecting community preference |
| **Neurodiversity Paradigm** | Autism is a neurotype, not a disease to be cured |

### 3.3 Design Features That Protect Child Autonomy

1. **Fixed grid positions** — The child builds motor memory and can communicate independently even when stressed.
2. **No "Are you sure?" dialogs** — The child's first choice is respected.
3. **No usage tracking** — We don't monitor which symbols are tapped or how often.
4. **Offline-only** — No data leaves the device. The child's communication patterns are private.
5. **Parent mode is hidden** — Long-press gesture required. The child's interface is uncluttered.
6. **No gamification** — No points, stars, or rewards for communication. Communication is its own reward.

---

## 4. Parental Role & Boundaries

### 4.1 What Parents Can Do

- Set up the child's profile and crisis card
- Record their own voice for symbols
- Log mood entries to identify patterns
- Share the profile with caregivers via Bluetooth
- Access the Meltdown Helper during crises
- Export a backup of all data

### 4.2 What Parents Cannot Do (By Design)

- ❌ View a "history" of what symbols the child tapped
- ❌ Set usage goals or quotas
- ❌ Receive "progress reports" on communication frequency
- ❌ See timestamps of when symbols were used
- ❌ Lock or restrict access to certain symbols
- ❌ Remotely monitor the device
- ❌ Track the child's location

**The app intentionally does not provide surveillance features.** The child's AAC use is private.

---

## 5. Cultural & Linguistic Ethics

### 5.1 Sri Lankan Context

- **Trilingual by design:** Sinhala, Tamil, and English have equal priority. Not translated as an afterthought.
- **Local foods included:** Pittu, hoppers, string hoppers, sambol — not just "apple" and "bread."
- **Local family structures:** Grandparents, aunts, uncles integrated into people category.
- **Religious diversity:** Temple, church, mosque, kovil all represented.
- **Local flora and fauna:** Mango, coconut, king coconut — not just "orange" and "grapes."

### 5.2 Linguistic Justice

- Tamil is an official language of Sri Lanka with ~5 million speakers. It is not a "minority language." It is a co-equal language.
- All three language labels display **simultaneously** on symbol overlay, not via a toggle that hides one.
- Parent recording scripts are provided in all three languages, not just English.
- The app works fully in Sinhala-only, Tamil-only, English-only, or any combination.

---

## 6. Open Source & Sustainability Commitment

### 6.1 Licensing

- **Phase 1:** Source code available for review. Full open-source license TBD (likely AGPL or GPL).
- **Symbols:** ARASAAC symbols used where available (Creative Commons BY-NC-SA). Custom symbols created where gaps exist.
- **Audio:** Parent recordings are the parent's own data. Not our property.

### 6.2 Sustainability Without Exploitation

| Funding Model | Status | Notes |
|---------------|--------|-------|
| User subscription | ❌ Never | Communication is a right |
| In-app purchases | ❌ Never | No premium features |
| Advertisements | ❌ Never | Especially no targeted ads |
| Data monetization | ❌ Never | No data leaves the device |
| NGO/Grant funding | ✅ Primary | UNICEF, WHO, disability rights orgs |
| Government partnership | ✅ Target | Sri Lankan Ministry of Health |
| Open-source contribution | ✅ Welcome | Developer community support |
| Academic partnership | ✅ Welcome | Research collaboration (with ethics approval) |

### 6.3 Future Phase Ethics Gate

Before any Phase 2+ feature is developed, it must pass this checklist:

- [ ] Does it work offline? (If not, justify)
- [ ] Does it collect any new data? (If yes, justify + get consent)
- [ ] Does it respect child autonomy? (No coercion, no surveillance)
- [ ] Does it benefit the child or the parent more? (Child must benefit equally or more)
- [ ] Does it include Sinhala and Tamil from day one? (No "later translation")
- [ ] Has an autistic adult reviewed it? (Nothing about us without us)
- [ ] Is it free? (No cost to families)

---

## 7. Medical Disclaimer

> **Sahaya Voice is an assistive communication tool, not a medical device.** It does not diagnose, treat, or cure any condition. It should be used as part of a broader communication support plan developed with speech-language pathologists, occupational therapists, and educators. The Meltdown Helper provides de-escalation guidance based on best practices, but in emergencies, always call local emergency services.

---

## 8. Contact & Reporting

For ethical concerns, data policy questions, or to report violations:

- **Email:** ethics@sahaya.voice (monitored by independent ethics advisor)
- **GitHub Issues:** Public tracker for technical ethics concerns
- **Local Partners:** Sarvodaya Suwasetha, Autism Sri Lanka

---

## 9. Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01 | Initial Phase 1 policy |

---

*"Communication is the first human right. Everything else follows."*
*Sahaya Voice Ethics Board*
