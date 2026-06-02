# Sahaya Voice — Grant Proposal Template

**One-Page Summary + Budget Table for Year 1**  
**Total Budget: LKR 8,760,000 (~USD 29,200)**  
**Project Lead:** [Name]  
**Organization:** [Open Source Collective / Fiscal Host]  
**Contact:** [Email] | [Phone]  
**Submitted To:** [Donor Name]  
**Date:** [Date]

---

## 1. EXECUTIVE SUMMARY (200 words)

**The Problem:** In Sri Lanka, approximately 50 qualified speech-language therapists serve 20 million people. Non-verbal autistic children — estimated at 15,000–25,000 nationwide — cannot access Augmentative and Alternative Communication (AAC) tools that work on low-cost devices without internet. Existing solutions (Dialog's Athuru Mithuru, 2018) require cloud connectivity, lack motor-planning consistency, and use synthetic voices rather than a parent's voice.

**The Solution:** Sahaya Voice is an offline-first, open-source Android AAC app built specifically for Sri Lankan families. It features 200 trilingual symbols (Sinhala/Tamil/English), fixed-position motor-planning grids validated by research, parent-recorded voice audio, a First-Then visual schedule with timer, an interactive Meltdown Helper for parents, a Crisis Card for bystanders, and offline Bluetooth/Wi-Fi Direct profile sharing. The entire app functions without internet on 2 GB RAM devices.

**Innovation:** Unlike global AAC apps costing $200–$300 (Proloquo2Go, TouchChat), Sahaya Voice is free, open-source, and designed for Sri Lanka's linguistic, economic, and infrastructure reality. Motor-planning research (Thistle et al., 2018) shows fixed symbol locations reduce selection time by 45% — yet no existing Sri Lankan AAC app implements this.

**Track Record:** Built in partnership with the University of Kelaniya AAC Lab and co-designed by 4 autistic adult advisors and 5 cross-regional parent ambassadors from Colombo, Gampaha, Anuradhapura, Jaffna, and Batticaloa.

**Ask:** LKR [amount] for Year 1 development, community co-design, and pilot deployment to 100 families through government hospital clinics.

---

## 2. ALIGNMENT WITH DONOR PRIORITIES

| Target Donor | Program | Alignment |
|-------------|---------|-----------|
| **UNICEF Innovation Fund** | Open-source tech for children with disabilities in programme countries | Sri Lanka is a UNICEF programme country; offline-first design serves the unconnected; open-source code enables replication across South Asia |
| **Rotary District 3220** | Global Grants for disease prevention and treatment / basic education | Disability access aligns with Area of Focus; host club sponsorship available; community-based distribution through Rotary's Sri Lankan network |
| **Sri Lanka National Science Foundation** | TECHNOLOGY grants for locally relevant innovation | Indigenous R&D for Sri Lankan linguistic context; trilingual corpus is novel academic contribution |
| **Dialog Axiata CSR / Mobitel** | Digital inclusion and disability tech (Athuru Mithuru precedent exists) | Complements existing AAC work with differentiated offline approach; direct CSR alignment with SDG 10 (Reduced Inequalities) |

---

## 3. YEAR 1 BUDGET (LKR 8,760,000)

| Line Item | Unit Cost | Quantity | Months | Subtotal (LKR) | Justification |
|-----------|-----------|----------|--------|----------------|---------------|
| **PERSONNEL** | | | | **6,600,000** | |
| Flutter Developer (Full-time) | 200,000 | 1 | 12 | 2,400,000 | Core app development, SQLite, audio pipeline, sharing |
| Flutter Developer (Part-time, 0.5 FTE) | 100,000 | 1 | 12 | 1,200,000 | UI polish, testing, bug fixes |
| UI/UX Designer (Part-time, 0.5 FTE) | 100,000 | 1 | 12 | 1,200,000 | Symbol grid layout, Meltdown Helper animation, accessibility compliance |
| Community Coordinator (Part-time, 0.5 FTE) | 75,000 | 1 | 12 | 900,000 | Liaison with parent ambassadors, clinic scheduling, support |
| Project Lead (Stipend, not salary) | 50,000 | 1 | 12 | 600,000 | Coordination, reporting, donor relations |
| **COMMUNITY CO-DESIGN** | | | | **1,920,000** | |
| Autistic Adult Advisory Council stipends | 18,000/mo | 4 | 12 | 864,000 | LKR 15,000 + LKR 3,000 data allowance per person |
| Parent Ambassador Council stipends | 14,000/mo | 5 | 12 | 840,000 | LKR 12,000 + LKR 2,000 data allowance per person |
| Regional meetup costs (transport, venue, food) | 18,000 | 12 | 1 | 216,000 | Monthly meetups across 5 regions |
| **TECHNOLOGY & TESTING** | | | | **1,080,000** | |
| Test devices (refurbished Samsung J6, Nokia C1) | 25,000 | 8 | — | 200,000 | Testing on actual 2GB RAM target hardware |
| Tablet lending library expansion (University of Kelaniya) | 40,000 | 10 | — | 400,000 | Loaner devices for families without suitable phones |
| ARASAAC symbol licensing compliance | — | — | — | 0 | ARASAAC is CC BY-NC-SA (free for non-commercial) |
| Audio recording equipment (basic microphones) | 15,000 | 5 | — | 75,000 | For parent recording workshops |
| Development tools, code signing, app store | — | — | — | 50,000 | Play Store developer account, code signing certificates |
| Backup storage and build infrastructure | — | — | — | 55,000 | CI/CD for open-source builds |
| Internet connectivity (team) | 15,000 | 3 | 10 | 300,000 | Dev team internet allowance |
| **CAPACITY BUILDING** | | | | **160,000** | |
| Parent training video production | 30,000 | 3 | — | 90,000 | Local filming, basic editing |
| Therapist training materials (print) | 10,000 | — | — | 10,000 | Clinic workflow posters and handouts |
| Workshop facilitation (2 sessions) | 30,000 | 2 | — | 60,000 | AAC introduction workshops at partner clinics |
| **TOTAL** | | | | **LKR 8,760,000** | |

---

## 4. FUNDING STRATEGY

### 4.1 Target Split

| Source | Ask Amount (LKR) | Probability | Expected (LKR) | Timeline |
|--------|-----------------|-------------|----------------|----------|
| UNICEF Innovation Fund | 2,500,000 | 35% | 875,000 | Q2 submission, Q4 decision |
| Rotary Global Grant (D3220) | 2,000,000 | 50% | 1,000,000 | Q1 host club formation, Q2 application |
| NSF Sri Lanka Technology Grant | 1,500,000 | 40% | 600,000 | Q1 submission, Q3 decision |
| Dialog Axiata CSR | 1,500,000 | 45% | 675,000 | Q1 pitch, Q2 decision |
| Mobitel CSR | 1,000,000 | 30% | 300,000 | Q2 pitch |
| Individual donors (crowdfunding) | 260,000 | 60% | 156,000 | Ongoing |
| **Total Expected** | | | **LKR 3,606,000** | |

### 4.2 Minimum Viable Funding

If only **LKR 3,000,000** is secured:
- One full-time developer (reduced to 10 months)
- Community stipends reduced by 25% (LKR 11,250 AAAC, LKR 9,000 PAC)
- No tablet lending library expansion
- Parent videos filmed on phone, basic editing
- Reduced testing device count (4 instead of 8)

If only **LKR 1,500,000** is secured:
- One full-time developer (6 months — Phase 1 reduced scope)
- Community stipends halved
- No dedicated designer (developer handles UI)
- No test device budget (relies on emulator + advisor devices)
- No workshop facilitation

---

## 5. SUSTAINABILITY PLAN

**Year 2 Funding Sources (Pipeline):**
- Replication grants from UNICEF (Bangladesh, Nepal, India offices)
- Rotary District matching grants for expansion to 500 families
- Government of Sri Lanka assistive technology procurement (Ministry of Health)
- Academic partnerships (University of Kelaniya, University of Colombo) for research grants
- Open-source community contributions (code, translations, symbol packs)

**Cost Reduction Strategy:**
- Open-source license enables global volunteer contributions
- Community-led parent training reduces therapist dependency
- Modular architecture allows Phase 2+ features to be developed independently
- ARASAAC symbol set eliminates ongoing licensing costs

**Revenue Model (NONE):**
Sahaya Voice will never charge families, display ads, sell data, or require subscriptions. This is non-negotiable per the Ethics Charter. Sustainability comes through grant funding and institutional partnerships, not user revenue.

---

## 6. SUCCESS METRICS

| Metric | Year 1 Target | Measurement Method |
|--------|--------------|-------------------|
| Families actively using app | 100 | Weekly usage logs (local only) |
| Children making successful requests within 7 days | 60% (60/100) | Parent report + app tap data |
| Parent satisfaction score | >4.0/5.0 | Quarterly survey |
| App store rating | >4.2/5.0 | Google Play reviews |
| Clinics distributing app | 5 | Active clinic partnerships |
| Co-designer retention | >80% | Attendance tracking |
| APK size maintained | <80 MB | Build verification |
| Cold start time | <2 seconds | Performance testing |

---

## 7. ATTACHMENTS CHECKLIST

- [ ] Organization registration certificate
- [ ] University of Kelaniya AAC Lab partnership letter
- [ ] AAAC member commitment letters (4)
- [ ] PAC member commitment letters (5)
- [ ] Project Steering Committee CVs
- [ ] Year 1 detailed Gantt chart
- [ ] Budget justification narrative
- [ ] Ethics Charter (signed)
- [ ] Open-source license (MIT/Apache)
- [ ] Phase 1 PRD
- [ ] Risk analysis document
- [ ] Sustainability plan

---

## 8. REFERENCES

- Thistle, J., Holmes, S., Horn, M. & Reum, A. (2018). Consistent Symbol Location Affects Motor Learning in Preschoolers Without Disabilities: Implications for Designing AAC Displays. *American Journal of Speech-Language Pathology*, 1–8.
- UNICEF Innovation Fund. (2024). *Apply for Funding: Technology Startups*. https://www.unicef.org/innovation
- Rotary International. (2024). *Global Grant Application Guide*. 
- Sri Lanka National Science Foundation. (2024). *Technology Research Grants Application Handbook*.
- Muttiah, N. (2021). Ground Realities of Autism Spectrum Disorders in Sri Lanka. *University of Colombo Journal of Disability and Communication*.
