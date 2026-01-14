# PresentPro

**AI-Powered Presentation Coach for iOS**

An iOS app that uses computer vision and speech recognition to analyze your presentation delivery and provide actionable feedback on body language, gestures, and verbal habits.

---

## Problem Statement

Students and professionals give presentations constantly -- class projects, job interviews, competition roleplays, public meetings -- but have no way to practice effectively alone.

Existing tools either:
- Only analyze audio (missing 80% of non-verbal communication)
- Just record video without analysis (you still don't know what to fix)
- Require cloud upload (privacy concerns)

**The gap:** No tool analyzes your physical delivery using computer vision with real-time feedback.

---

## Solution

PresentPro uses Apple's Vision framework to track your body pose (19 joints) and hand pose (21 points per hand) in real-time, combined with speech recognition to analyze verbal delivery.

**Core insight:** Your words might say "I'm confident" while your crossed arms say "I'm defensive." PresentPro catches these mismatches.

---

## Key Features

### 1. Real-Time Body Tracking
- 19 body joint detection via `VNDetectHumanBodyPoseRequest`
- 21 hand joint detection via `VNDetectHumanHandPoseRequest`
- Live skeleton overlay visualization
- Works on any iPhone with A12 chip or newer

### 2. Gesture Classification
| Gesture | Detection Method | Feedback |
|---------|------------------|----------|
| Arms crossed | Wrists near opposite elbows | "Defensive posture -- try open arms" |
| Hands in pockets | Wrists below hip level | "Hidden hands reduce trust -- keep visible" |
| Fidgeting | High movement variance | "Excessive movement is distracting" |
| Frozen stance | Low movement over time | "Try purposeful gestures to emphasize points" |
| Open posture | Arms away from body | ✓ Positive reinforcement |

### 3. Speech Analysis
- Real-time transcription via `SFSpeechRecognizer`
- Filler word detection: "um", "uh", "like", "you know", "so", "basically", "actually", "literally"
- Pace monitoring (words per minute)
- Pause detection (strategic vs. awkward)

### 4. Feedback System
- Real-time badges during practice
- Post-session summary with timestamps
- Specific, actionable suggestions
- Progress tracking over time

---

## Target Users

1. **Students** - Class presentations, college interviews
2. **Competitors** - DECA, debate, Model UN, Science Olympiad
3. **Job seekers** - Interview preparation
4. **Professionals** - Meeting presentations, public speaking
5. **Anyone** wanting to improve communication skills

---

## Technical Requirements

- **iOS Version:** 17.0+
- **Device:** iPhone with A12 chip or newer (iPhone XS and later)
- **Permissions:** Camera, Microphone, Speech Recognition
- **Storage:** ~50MB app size, variable for session recordings

---

## Frameworks Used

| Framework | Purpose |
|-----------|---------|
| **Vision** | Body pose + hand pose detection |
| **AVFoundation** | Camera capture, video/audio recording |
| **Speech** | Real-time speech-to-text |
| **NaturalLanguage** | Filler word classification |
| **SwiftUI** | User interface |
| **Charts** | Progress visualization |
| **SwiftData** | Local session storage |

---

## Privacy

- **100% on-device processing** - no cloud uploads of media by default
- Video/audio never leaves your device
- Session data stored locally (SwiftData) for now
- Account required (v0) to support history + future paywall; minimal profile fields stored in Supabase

---

## File Structure (Current + ML Plan)

```
PresentPro/
├── PresentPro/                  # App sources
│   ├── App/
│   ├── AppState/
│   ├── Config/
│   ├── DataCollection/
│   ├── Engine/
│   ├── Features/
│   ├── Models/
│   ├── Services/
│   ├── Utilities/
│   ├── ViewModels/
│   ├── Views/
│   └── (Planned) ML/
├── PresentProTests/
├── PresentProUITests/
├── docs/
│   ├── architecture.md
│   ├── data_collection_steps.md
│   ├── datascraping.md
│   ├── datascraping_v2.md
│   ├── gesture_plan.md
│   ├── llm_integration.md
│   ├── ml_gesture_plan.md
│   ├── models.md
│   ├── phase_1.md
│   ├── todo.md
│   └── questions.md
└── PresentPro.xcodeproj
```

---

## Development Phases

### Phase 1: Camera + Pose Detection (Week 1)
- [ ] Camera feed displaying in SwiftUI
- [ ] Body pose detection working
- [ ] Skeleton overlay rendering
- [ ] Hand pose detection added

### Phase 2: Gesture Classification (Week 2)
- [ ] Crossed arms detection
- [ ] Hands in pockets detection
- [ ] Fidgeting/movement analysis
- [ ] Open posture detection
- [ ] Real-time feedback badges

### Phase 3: Speech Analysis (Week 3)
- [ ] Speech recognition integration
- [ ] Filler word detection
- [ ] Pace calculation
- [ ] Combined audio-visual analysis

### Phase 4: Results + Polish (Week 4)
- [ ] Results screen with timeline
- [ ] Session storage with SwiftData
- [ ] Progress tracking
- [ ] UI polish and animations

---

## Related Documentation

- [docs/architecture.md](./docs/architecture.md) - Technical implementation details
- [docs/data_collection_steps.md](./docs/data_collection_steps.md) - Data capture + Create ML steps
- [docs/models.md](./docs/models.md) - Data models and schemas
- [docs/phase_1.md](./docs/phase_1.md) - Phase 1 plan
- [docs/gesture_plan.md](./docs/gesture_plan.md) - Gesture plan (rules-based)
- [docs/ml_gesture_plan.md](./docs/ml_gesture_plan.md) - ML gesture transition plan
- [docs/datascraping_v2.md](./docs/datascraping_v2.md) - Scrutinized web scraping + labeling tool spec
- [docs/llm_integration.md](./docs/llm_integration.md) - LLM integration ideas
- [docs/todo.md](./docs/todo.md) - ML + gaze follow-ups

---

## Inspiration & Personal Connection

"I present constantly -- DECA competition roleplays where judges score my delivery, sponsor pitches to fund our 80-person robotics team, public comment at Parks Commission meetings, teaching workshops through STEMUnboxed. But I had no practice partner at 11pm the night before Area competition.

I built PresentPro because I needed a coach that could watch me practice and tell me exactly what to change."

---

## Competition Targets

- **Apple Swift Student Challenge** - Primary target
- **Congressional App Challenge** - Secondary target
- **Hackathons** - Demo-ready project
- **App Store** - Long-term release goal
