# PresentPro - Technical Architecture

## System Overview

PresentPro is organized into four layers:

1) **UI Layer (SwiftUI)**: Views, view models, and presentation state.
2) **Service Layer**: Camera capture, pose detection, speech recognition, and gesture classification.
3) **Domain Layer**: In-memory models for body/hand pose, gesture rules, and scoring.
4) **Data Layer (SwiftData)**: Persisted sessions, events, and user settings.

Data flow is real-time and streaming:

```
CameraService (CMSampleBuffer)
  -> PoseDetectionService (BodyPose, HandPose)
  -> GestureClassifier (GestureEvent)
  -> SessionRecorder (aggregates metrics)
SpeechAnalysisService (live transcript)
  -> SpeechEvent + metrics
  -> SessionRecorder
SessionRecorder -> SwiftData (PracticeSession, SpeechEvent, GestureEvent)
```

---

## Auth + Profiles (Supabase)

PresentPro requires login. Authentication and minimal profile data live in Supabase; real-time coaching stays on-device.

Auth flow:

```
RootView
  -> AppSession (listens to auth state changes)
    -> SupabaseService (actor)
      -> Supabase Auth + PostgREST (profiles)
```

At app start (and after sign-in/sign-up), `AppSession` fetches the current user’s `public.profiles` row and routes:
- `role = admin` → `AdminHomeView` (Practice + Data Collection)
- `role = user` → `UserHomeView` (placeholder home)

---

## Core Services

### CameraService
Responsibilities:
- Configure and run `AVCaptureSession` (front camera).
- Deliver video frames via `CMSampleBuffer`.
- Provide camera permission state.

Key behaviors:
- Use a dedicated queue for sample buffers.
- Throttle or drop frames to maintain performance.
- Expose a safe start/stop lifecycle.

### PoseDetectionService
Responsibilities:
- Run Vision requests (`VNDetectHumanBodyPoseRequest`, `VNDetectHumanHandPoseRequest`).
- Normalize and map points into app-specific models.
- Emit pose results on the main thread for UI.

Performance:
- Process every Nth frame (e.g., 2 or 3) to balance CPU and battery.
- Use a serial queue to keep results ordered.

### GestureClassifier
Responsibilities:
- Apply rule-based logic to body/hand poses.
- Track durations and transitions.
- Emit `GestureEvent` instances.

Notes:
- Prefer debounced detection to reduce flicker.
- Keep thresholds configurable for tuning.

### SpeechAnalysisService
Responsibilities:
- Configure `SFSpeechRecognizer` and `AVAudioEngine`.
- Stream transcription updates.
- Track filler words, pace, and pauses.

Notes:
- Make locale configurable.
- Treat long pauses as events rather than errors.

---

## Session Recording and Scoring

**SessionRecorder** aggregates live data into:
- Rolling metrics (pace, filler counts, gesture durations).
- Events for timeline view.
- Final computed scores at session end.

Scores should be derived, not stored, so scoring rules can evolve without data migrations.

---

## Data Layer (SwiftData)

Persisted entities:
- `PracticeSession` (summary + metrics)
- `GestureEvent` (timestamped occurrences)
- `SpeechEvent` (timestamped occurrences)

Data policy:
- Real-time audio/video processing is on-device.
- No media uploads by default (uploads, if any, should be opt-in and post-session).
- Minimal account/profile fields are stored in Supabase (`auth.users`, `public.profiles`).
- Optional pruning of older sessions (user setting).

---

## Concurrency and Threading

- Vision runs off the main thread.
- UI updates occur on main.
- SessionRecorder should be thread-safe (actor or serial queue).
- Avoid accessing SwiftData from background threads without a proper model context.

---

## Error Handling & Permissions

- Camera, Microphone, and Speech permissions must be requested before session start.
- Surface permission state in UI with clear recovery actions.
- Handle speech recognizer availability (network/locale) gracefully.

---

## Testing Strategy

- **Unit tests** for gesture rules with synthetic pose inputs.
- **Unit tests** for scoring logic using deterministic metrics.
- **Integration tests** for session recording without camera/speech (mocked services).
- **Manual tests** on-device for Vision/Speech accuracy and performance.
