# Sahaya Voice — Ethics Charter

**Version:** 1.0.0  
**Date:** 2026-06-02  
**Agent Owner:** Agent A (deep-researcher)  
**Status:** Draft for co-designer and legal review  
**Binding On:** All team members, contractors, co-designers, partner organizations, and future contributors

---

## 1. PREAMBLE

Sahaya Voice exists because families of non-verbal autistic children in Sri Lanka have been failed by commercial technology. They cannot afford $300 AAC apps. They cannot rely on cloud services that stop working when the internet fails. They cannot trust companies that monetize their children's data. This charter ensures that Sahaya Voice will never become part of that failure.

The name "Sahaya" (සහාය / सहाय / சகாயம்) means "support" or "help" across multiple South Asian languages. It is a promise, not a brand.

---

## 2. OPEN-SOURCE LICENSING

### 2.1 License Selection

Sahaya Voice is released under the **Apache License 2.0**.

**Rationale:** Apache 2.0 was selected over MIT because:
- It provides an express grant of patent rights (protecting users from patent claims)
- It requires preservation of copyright and license notices
- It is compatible with GPL v3, enabling future integration with GPL-licensed assistive technology libraries
- It is OSI-approved and FSF-approved, satisfying UNICEF Innovation Fund open-source requirements
- The trademark clause (Section 6) protects the "Sahaya Voice" name from unauthorized use

### 2.2 What This Means

| You MAY | You MAY NOT |
|---------|-------------|
| Use the app for any purpose, including commercial use | Remove the license or copyright notices |
| Modify the source code | Use the "Sahaya Voice" trademark without permission |
| Distribute copies | Hold the authors liable |
| Sublicense and create derivative works | Claim patent rights over the codebase |
| Use it privately | |

### 2.3 Source Code Availability

- All source code is maintained at https://github.com/ijhewaratne/ChildCare
- Releases are tagged with version numbers
- Build instructions are provided in README.md
- No "open core" model — there is no "pro version" with restricted features
- No delay between code commit and public availability

---

## 3. DATA OWNERSHIP & PRIVACY

### 3.1 Core Principle: The Family Owns Everything

**Every piece of data created by or about a child using Sahaya Voice belongs exclusively to that child's family.** This includes:
- Child profile information (name, photo, sensory triggers, emergency contacts)
- Parent voice recordings
- Mood log entries
- First-Then usage history
- Symbol tap patterns and frequency data
- Any notes or customizations

### 3.2 Local-Only Storage

All data is stored **exclusively on the device** using SQLite. There are no exceptions in Phase 1.

**Technical enforcement:**
- No `INTERNET` permission in AndroidManifest.xml (except for SOS SMS, which uses `SEND_SMS`)
- No analytics SDKs (Firebase, Mixpanel, Amplitude, etc.)
- No crash reporting that transmits data (local log files only)
- No cloud backup services (Google Drive, Dropbox integration)
- No automatic updates (parent must manually update via Play Store)

**The only permitted network operations are:**
1. SOS SMS via `SEND_SMS` permission (parent-initiated, explicit action)
2. Wi-Fi Direct / Bluetooth P2P file transfer (parent-initiated, device-to-device only)

### 3.3 No Data Collection, Period

Sahaya Voice does not collect:
- Device identifiers (IMEI, advertising ID, MAC address)
- Location data (except what parent enters in crisis contact — stored locally)
- Usage statistics
- Crash reports sent to servers
- Any information about the child or family transmitted off-device

### 3.4 Data Portability

Families can export all their data at any time via:
- Wi-Fi Direct / Bluetooth transfer to another device
- Future Phase 2: SD card export (JSON or CSV format)

There is no lock-in. There is no "account" to lose access to.

### 3.5 Data Deletion

- Uninstalling the app deletes all data
- No data persists on any server because no data was ever sent to a server
- Parent can delete individual mood log entries in-app

---

## 4. ZERO COMMERCIALIZATION

### 4.1 No Ads

Sahaya Voice will never display advertisements of any kind. This includes:
- Banner ads
- Interstitial ads
- Rewarded video ads
- Native ads
- Sponsored content
- "Recommended" third-party products
- Affiliate links

### 4.2 No In-App Purchases

There are no in-app purchases. No premium features. No subscription tiers. No "unlock more symbols for $4.99." All 200 symbols, all features, all languages — fully free.

### 4.3 No Data Monetization

Sahaya Voice will never:
- Sell user data to any entity
- Share user data with "partners"
- Anonymize and aggregate data for "insights" sold to third parties
- Provide data to insurance companies
- Provide data to educational technology companies
- Provide data to researchers without explicit opt-in (Phase 3+)
- Use data to train machine learning models without explicit opt-in (Phase 3+)

### 4.4 "Cannot Be Sold" Clause

The Sahaya Voice project, including its codebase, trademark, and assets, **cannot be sold to a for-profit entity** without:
1. Approval by 3/4 of the Autistic Adult Advisory Council
2. Approval by 4/5 of the Parent Ambassador Council
3. Written assurance that the acquiring entity will uphold all provisions of this Ethics Charter for a minimum of 10 years
4. Public disclosure of the acquisition terms
5. A 90-day public comment period

If sold in violation of this clause, the Apache 2.0 license ensures the community can fork the project and continue development independently.

---

## 5. LANGUAGE & REPRESENTATION

### 5.1 Non-Stigmatizing Language

All project materials use:
- **Identity-first OR person-first language** based on the preference of the individual or family being discussed
- **Neurodiversity-affirming framing:** Autism is a neurological difference, not a disease to be cured
- **Strengths-based descriptions:** Focus on what autistic people CAN do, not deficits

**Forbidden language in all project materials:**
| Do NOT Use | Use Instead |
|-----------|-------------|
| "suffering from autism" | "autistic person" or "person with autism" (their preference) |
| "autism epidemic" | "increased recognition and diagnosis" |
| "trapped in their own world" | "has a rich inner experience" |
| "low functioning" / "high functioning" | "has high support needs" / "has lower support needs" |
| "normal" (to describe non-autistic people) | "non-autistic" or "neurotypical" |
| "overcome autism" | "develop communication skills" |
| "awareness" (when meaning "acceptance") | "acceptance" and "understanding" |

### 5.2 Image Representation

- Symbols use ARASAAC's diverse skin tone options where available
- No imagery that depicts autistic people as broken, missing, or incomplete
- No puzzle piece symbolism
- No "light it up blue" references
- Crisis Card uses child's actual photo only with explicit parent consent

---

## 6. AI & AUTOMATED SYSTEMS

### 6.1 Phase 1: No AI

Sahaya Voice Phase 1 contains NO artificial intelligence, machine learning, large language models, or automated decision-making systems. Specifically:

- **Caption service:** Rule-based text templates, not NLP or LLM
- **Symbol prediction:** None. Grid positions are fixed.
- **Voice:** Parent recordings only. No TTS. No voice cloning.
- **Recommendations:** None. No algorithmic suggestions.
- **Mood log analysis:** None in Phase 1. Simple chronological list only.

### 6.2 Future Phase AI Content Review

If AI/ML features are proposed for Phase 2 or beyond, they MUST pass:

**AI Ethics Review Process:**
1. **AAAC Review:** All AI proposals reviewed by Autistic Adult Advisory Council for potential harm
2. **Bias Audit:** Algorithm tested for bias against autistic communication patterns
3. **Explainability:** Any AI output must be explainable to a non-technical parent
4. **Opt-in Only:** AI features are disabled by default; parent must explicitly enable
5. **On-Device Only:** Any ML model must run entirely on-device (no cloud inference)
6. **No Behavioral Prediction:** AI must NOT predict meltdowns, emotions, or behaviors (surveillance concern)
7. **Human Override:** Every AI suggestion can be overridden by the user

**Prohibited AI Uses (Permanent Ban):**
- Facial emotion recognition on the child
- Behavioral prediction or "risk scoring"
- Automated ABA prompting or reinforcement
- Data aggregation across users for any purpose
- Voice cloning without explicit ongoing consent
- "Autism detection" or screening features

### 6.3 AI Content Review Board

Before any AI feature is implemented, an independent review board consisting of:
- 2 AAAC members
- 1 PAC member
- 1 external AI ethics expert (Sri Lankan academic preferred)
- 1 disability rights lawyer

Must approve the feature by majority vote. AAAC members each hold individual veto power over AI features.

---

## 7. PARTNERSHIP ETHICS

### 7.1 No Partnership With

Sahaya Voice will not partner with organizations that:
- Promote "cures" for autism (chelation, MMS, hyperbaric oxygen as "cure")
- Oppose vaccination (anti-vaccine organizations)
- Practice or promote compliance-based ABA without consent frameworks
- Have been found guilty of abuse of autistic people
- Lobby against autistic people's rights or self-determination
- Use puzzle piece imagery or "light it up blue" as primary branding

### 7.2 Due Diligence

Before entering any partnership, the Project Steering Committee will:
1. Research the organization's public statements about autism
2. Consult the AAAC for awareness-content concerns
3. Review the partnership for data access implications
4. Ensure partnership does not restrict open-source licensing

### 7.3 Transparency

All partnerships, funding sources, and conflicts of interest are publicly listed in the GitHub repository `PARTNERS.md` file, updated within 14 days of any change.

---

## 8. TEAM ACCOUNTABILITY

### 8.1 Code of Conduct

All contributors to Sahaya Voice must adhere to the Contributor Covenant Code of Conduct v2.1, with the following additions specific to our community:

- Respect communication differences. Some team members may be non-speaking or have atypical speech patterns.
- Do not require video-on for meetings. Camera participation is always optional.
- Provide agendas in advance. Unstructured meetings are inaccessible to many autistic people.
- Accept feedback without defensiveness. Co-designers are experts on their own experience.

### 8.2 Enforcement

Violations of this Ethics Charter or the Code of Conduct are reported to the Project Lead. The Project Lead investigates with input from the PSC. Consequences range from warning to removal from the project, depending on severity.

The AAAC can request removal of any team member by majority vote if that member's conduct violates the ethical standards of this charter.

---

## 9. AMENDMENT PROCESS

This Ethics Charter can only be amended by:
1. Proposal by any PSC voting member OR 2 AAAC members
2. Discussion at PSC meeting with both AAAC and PAC representatives present
3. AAAC approval: 3 of 4 members
4. PAC approval: 4 of 5 members
5. 30-day public comment period on proposed amendment
6. Final approval by original thresholds after comment period

**Non-Amendable Provisions:**
The following provisions cannot be amended:
- Section 4.4 (Cannot Be Sold — requires 3/4 AAAC + 4/5 PAC)
- Section 3.1 (Family Data Ownership)
- Section 4.1 (No Ads)
- Section 4.2 (No In-App Purchases)

---

## 10. SIGNATORIES

By signing below, each signatory commits to upholding all provisions of this Ethics Charter in their work on Sahaya Voice.

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Project Lead | | | |
| Technical Lead | | | |
| Design/UX Lead | | | |
| AAAC Representative 1 | | | |
| AAAC Representative 2 | | | |
| AAAC Representative 3 | | | |
| AAAC Representative 4 | | | |
| PAC Representative 1 (Colombo) | | | |
| PAC Representative 2 (Gampaha) | | | |
| PAC Representative 3 (Anuradhapura) | | | |
| PAC Representative 4 (Jaffna) | | | |
| PAC Representative 5 (Batticaloa) | | | |

---

## 11. REFERENCES

- Autistic Self Advocacy Network. (2024). *Position Statements*. https://autisticadvocacy.org/
- Catalina, A. (2025). Nothing About Us Without Us: Identifying Principles of Justice For Emancipatory Participatory Research in the Context of Neurodiversity. *Kennedy Institute of Ethics Journal*.
- Apache Software Foundation. (2004). *Apache License, Version 2.0*.
- Contributor Covenant. (2021). *Code of Conduct, Version 2.1*.
- United Nations Convention on the Rights of Persons with Disabilities. (2006). Article 24 (Education) and Article 26 (Habilitation and Rehabilitation).
- Fricker, M. (2007). *Epistemic Injustice: Power and the Ethics of Knowing*. Oxford University Press.
