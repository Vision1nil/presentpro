# PresentPro - Data Models

## Overview

PresentPro uses SwiftData for persistence and Codable structs for in-memory data during practice sessions. Persisted models should remain small and stable; derived metrics should be computed rather than stored when possible.

---

## Remote Models (Supabase)

PresentPro uses Supabase for authentication and a minimal app-facing profile record.

### `auth.users` (Supabase-managed)

- Credentials + provider identities (email/password now; Apple later).
- Not accessed directly from the app; accessed via Supabase Auth SDK.

### `public.profiles`

App-facing user profile and role gating.

```sql
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  first_name text,
  last_name text,
  date_of_birth date,
  role text not null default 'user',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
```

Notes:
- Created automatically via a DB trigger at signup (see `docs/profiles_trigger.md`).
- RLS allows users to read only their own profile row; updates are disabled to prevent self-promotion.

### App model: `UserProfile`

`UserProfile` is a lightweight struct derived from `public.profiles` for routing + UI.

---

## SwiftData Models

### PracticeSession

Primary model storing completed practice sessions.

```swift
import SwiftData
import Foundation

@Model
final class PracticeSession {
    // Identifiers
    var id: UUID = UUID()

    // Timing
    var startTime: Date = Date()
    var endTime: Date?
    var durationSeconds: Double = 0

    // Session configuration
    var modeRaw: String = SessionMode.freeform.rawValue
    var prompt: String?

    // Speech metrics
    var fillerWordCount: Int = 0
    var totalWordCount: Int = 0
    var averagePaceWpm: Double = 0
    var fullTranscript: String = ""

    // Gesture metrics (seconds)
    var crossedArmsSeconds: Double = 0
    var handsInPocketsSeconds: Double = 0
    var fidgetingSeconds: Double = 0
    var openPostureSeconds: Double = 0

    // Events (encoded as JSON)
    var gestureEventsData: Data?
    var speechEventsData: Data?

    init(mode: SessionMode = .freeform, prompt: String? = nil) {
        self.modeRaw = mode.rawValue
        self.prompt = prompt
    }
}
```

### SessionMode

```swift
enum SessionMode: String, Codable, CaseIterable {
    case freeform
    case timed60
    case timed120
    case interview
    case deca

    var durationSeconds: Double? {
        switch self {
        case .freeform: return nil
        case .timed60: return 60
        case .timed120: return 120
        case .interview: return nil
        case .deca: return 600
        }
    }
}
```

### TranscriptSession (Self Practice, v0)

SwiftData model for locally-stored, on-device transcripts collected during **Self Practice** sessions.

```swift
import Foundation
import SwiftData

@Model
final class TranscriptSession {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var subjectRaw: String
    var prompt: String
    var durationSeconds: Int
    var fullText: String
    var tokensData: Data // JSON-encoded [TranscriptToken]
}
```

Notes:
- Stored locally only (not uploaded to Supabase).
- Retention is currently 7 days (old sessions pruned automatically).
- Users can delete all transcripts from the Profile screen.

---

## Codable Structs (In-Memory)

### TranscriptToken

Word-level timing extracted from `SFSpeechTranscriptionSegment` for timestamped transcript display and future summaries.

```swift
struct TranscriptToken: Codable {
    let timeOffsetSeconds: Double
    let durationSeconds: Double
    let text: String
}
```

### BodyPose

```swift
struct BodyPose {
    var points: [BodyJoint: CGPoint]
    var confidence: Float
    var timestamp: Date
}

enum BodyJoint: String, CaseIterable {
    case nose, neck
    case leftEye, rightEye
    case leftEar, rightEar
    case leftShoulder, rightShoulder
    case leftElbow, rightElbow
    case leftWrist, rightWrist
    case leftHip, rightHip
    case leftKnee, rightKnee
    case leftAnkle, rightAnkle
    case root
}
```

### HandPose

```swift
struct HandPose {
    var points: [HandJoint: CGPoint]
    var chirality: Chirality
    var confidence: Float

    enum Chirality {
        case left
        case right
    }
}

enum HandJoint: String, CaseIterable {
    case wrist
    case thumbCMC, thumbMP, thumbIP, thumbTip
    case indexMCP, indexPIP, indexDIP, indexTip
    case middleMCP, middlePIP, middleDIP, middleTip
    case ringMCP, ringPIP, ringDIP, ringTip
    case littleMCP, littlePIP, littleDIP, littleTip
}
```

### GestureEvent

```swift
struct GestureEvent: Codable, Identifiable {
    var id: UUID = UUID()
    var type: GestureType
    var startTimestamp: TimeInterval
    var endTimestamp: TimeInterval?
}

enum GestureType: String, Codable, CaseIterable {
    case crossedArms
    case handsInPockets
    case fidgeting
    case frozenStance
    case openPosture
    case pointingGesture
    case countingGesture
    case handsBehindBack
}
```

### SpeechEvent

```swift
struct SpeechEvent: Codable, Identifiable {
    var id: UUID = UUID()
    var type: SpeechEventType
    var timestamp: TimeInterval
    var value: String
}

enum SpeechEventType: String, Codable, CaseIterable {
    case fillerWord
    case longPause
    case fastPace
    case slowPace
}
```

---

## Notes

- Computed scores should live in a scorer/engine layer, not as stored fields.
- Keep event arrays compact; avoid per-frame persistence.
- Consider model versioning if schemas evolve.
