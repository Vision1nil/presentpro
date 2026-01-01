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

- **100% on-device processing** - no cloud uploads
- Video/audio never leaves your device
- Session data stored locally only
- No account required

---

## File Structure

```
presentpro/
├── App/
│   ├── PresentProApp.swift      # App entry point
│   └── ContentView.swift        # Root navigation
├── Views/
│   ├── HomeView.swift           # Main menu
│   ├── PracticeView.swift       # Live practice session
│   ├── ResultsView.swift        # Post-session feedback
│   ├── HistoryView.swift        # Past sessions
│   ├── SettingsView.swift       # Preferences
│   └── Components/
│       ├── SkeletonOverlay.swift
│       ├── FeedbackBadge.swift
│       ├── MetricCard.swift
│       └── SessionTimerView.swift
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── PracticeViewModel.swift
│   ├── ResultsViewModel.swift
│   ├── HistoryViewModel.swift
│   └── SettingsViewModel.swift
├── Models/
│   ├── PracticeSession.swift    # SwiftData model
│   ├── GestureEvent.swift       # Gesture timestamp data
│   ├── SpeechEvent.swift        # Speech analysis data
│   ├── BodyPose.swift           # Body pose types
│   ├── HandPose.swift           # Hand pose types
│   └── SessionMode.swift        # Session modes
├── Services/
│   ├── CameraService.swift      # AVFoundation wrapper
│   ├── PoseDetectionService.swift # Vision framework
│   ├── SpeechAnalysisService.swift # Speech recognition
│   ├── GestureClassifier.swift  # Gesture rules engine
│   ├── SessionRecorder.swift    # Metrics aggregation
│   └── PermissionService.swift  # Permission flows
├── Data/
│   ├── PersistenceController.swift # SwiftData container
│   ├── SessionRepository.swift  # Read/write sessions
│   └── SettingsStore.swift      # UserDefaults wrapper
├── Engine/
│   ├── GestureRules.swift       # Detection thresholds
│   ├── SpeechRules.swift        # Filler word lists
│   ├── ScoreCalculator.swift    # Scoring logic
│   └── EventMerger.swift        # Timeline alignment
├── Utilities/
│   ├── Extensions.swift         # Helper extensions
│   ├── Constants.swift          # App constants
│   └── Logging.swift            # Logging helpers
├── Resources/
│   ├── Assets.xcassets
│   ├── Localizable.strings
│   └── PrivacyInfo.xcprivacy
├── docs/
│   ├── architecture.md
│   ├── models.md
│   └── setup.md
├── Tests/
│   ├── UnitTests/
│   │   ├── GestureClassifierTests.swift
│   │   ├── ScoreCalculatorTests.swift
│   │   └── SpeechRulesTests.swift
│   └── Mocks/
│       ├── MockCameraService.swift
│       ├── MockSpeechService.swift
│       └── MockPoseDetectionService.swift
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

- [docs/setup.md](./docs/setup.md) - Xcode project setup instructions
- [docs/architecture.md](./docs/architecture.md) - Technical implementation details
- [docs/models.md](./docs/models.md) - Data models and schemas
- [docs/ui_design.md](./docs/ui_design.md) - Screen designs and user flow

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
