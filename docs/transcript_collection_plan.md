# Transcript Collection (v0) — Plan + Open Questions

## Goal
Add on-device speech-to-text transcript collection for **Self Practice** (real-time feedback + future LLM summary), without uploading transcripts to Supabase.

This phase focuses on:
- Collecting a transcript during a timed practice session.
- A clearer session flow: **Setup → Session → Transcript Review**.
- Keeping real-time stable (no heavy work on the main thread).

---

## UX Flow (Self Practice)

### A) Setup screen (before camera)
When the user taps **Self Practice** on Home:
1. Navigate to **SelfPracticeSetupView**.
2. Screen content:
   - **Subject (required)**: dropdown/picker with:
     - Job interview prep
     - Class presentation
     - Public speaking
     - DECA
   - **Prompt block (optional)**: “What is this presentation for?” (single block, fixed height)
     - Guidance: “Aim for 25–30 words.”
     - Show a word counter (e.g., `12 / 30`).
     - Warn styling at **25+** words (still allowed).
     - Hard stop at **30 words** (disable Start + show inline error).
   - **Duration slider**: 3–15 minutes (step = 1 minute, default = 5 minutes).
     - Show the selected time prominently (e.g., `7:00`).
   - **Start session** button.
3. Permissions handling:
   - If Speech recognition isn’t authorized/available: **block Self Practice** and show a clear message + CTAs:
     - “Enable Speech Recognition” (request/open Settings)
     - “Use Real-time Practice instead” (no transcript)
   - Camera permission is still required for the session screen.
   - Microphone permission is required (even if camera is granted).

### B) Session screen (camera + live coaching + transcript)
After “Start session”:
1. Navigate to **SelfPracticeSessionView**.
2. Immediately start:
   - Camera pipeline (existing pose + gesture flow).
   - Speech transcription service initializes and is ready, but **does not start recording** until the countdown completes.
3. Show a **5-second “Get ready” countdown overlay**:
   - Camera preview visible so user can frame themselves.
   - Session timer does **not** start decrementing until countdown completes.
   - Transcript collection starts **after** countdown completes.
4. During the session:
   - **Top bar** shows timer (`MM:SS`) (replaces hamburger/profile controls while live).
   - **Bottom** shows a prominent **End session** button.
   - (Optional) small “Listening…” indicator, but do not stream full transcript live unless requested.
5. Session ends when:
   - Timer hits 0, or
   - User taps End session.
6. On end:
   - Stop camera + pose service.
   - Stop audio engine + recognition task.
   - Freeze transcript (final string + optional segments).

### C) Transcript Review screen
After session ends:
1. Navigate to **TranscriptReviewView**.
2. For v0, show:
   - Prompt (read-only)
   - Duration
   - Full transcript in a readable block
   - Buttons: Done, Copy (optional)

---

## Storage (local-only)

### v0 minimum
- Persist transcript **on-device only** (not Supabase).
- Store at least the most recent session transcript so the review screen can render after app relaunch (recommended).
- Retention policy: keep transcripts for **7 days**, then prune automatically.
- Manual delete: add **Clear all transcripts** in Profile.

### Storage decision (v0)
Use **SwiftData** for local persistence (which is SQLite-backed under the hood) so we can:
- Prune by date efficiently (7-day retention).
- Support “Clear all transcripts” cleanly.
- Integrate naturally with the future `PracticeSession` model (per `docs/architecture.md`).

---

## Data Model (in-memory, v0)

### Session config
`SelfPracticeConfig`:
- `subject: PracticeSubject`
- `prompt: String` (optional; may be empty)
- `durationSeconds: Int`

### Transcript record
`TranscriptRecord`:
- `sessionId: UUID`
- `createdAt: Date`
- `subject: PracticeSubject`
- `prompt: String`
- `durationSeconds: Int`
- `fullText: String`
- `tokens: [TranscriptToken]` (required in v0)

`TranscriptToken` (word-level timing):
- `timeOffsetSeconds: Double`
- `durationSeconds: Double`
- `text: String`

We store word-level tokens now so we can build timestamped displays and future summaries without reprocessing audio.

---

## Services (Speech)

### `SpeechTranscribing` (protocol)
- `func start() async throws`
- `func stop() async`
- `var updates: AsyncStream<SpeechTranscriptionUpdate> { get }`

`SpeechTranscriptionUpdate` can carry:
- partial text updates (throttled),
- “finalized” segments,
- error states (recognizer unavailable, permission denied, etc.).

### `SpeechTranscriptionService` (implementation)
Uses:
- `AVAudioSession` (category `.playAndRecord`, mode `.spokenAudio`)
- `AVAudioEngine` to tap microphone buffers
- `SFSpeechRecognizer` + `SFSpeechAudioBufferRecognitionRequest`

Performance:
- Throttle UI-facing text updates (e.g., max 4–6 updates/sec).
- Do all recognition work off-main; deliver updates on main.

Privacy:
- Do not write audio to disk.
- Store only text.
- Require on-device speech recognition (`requiresOnDeviceRecognition = true`) to keep this privacy-first.

---

## ViewModels / State machine (recommended)

Create a dedicated `SelfPracticeSessionViewModel` that coordinates:
- Camera/pose pipeline (reuse `PracticeViewModel` or refactor into a shared service)
- Speech transcription service
- Countdown + session timer
- Final transcript assembly

State:
- `.setup(config)`
- `.countdown(remaining: Int)`
- `.running(remainingSeconds: Int)`
- `.ended(transcriptRecord)`
- `.error(message)`

This keeps the UI deterministic and avoids spaghetti logic in the view.

---

## Edge cases to handle
- Speech recognition not available on device/locale.
- Permission denied (Mic or Speech) — **block Self Practice** and offer Real-time Practice as an alternative.
- App backgrounded mid-session: stop and save partial transcript.
- Timer hits 0 while recognition is mid-partial: finalize and stop cleanly.

---

## Implementation steps (suggested order)
1. Add Setup screen + config model (`SelfPracticeSetupView`).
2. Add `SpeechTranscriptionService` + permissions gating UI.
3. Add `SelfPracticeSessionView` (countdown + timer + start/stop orchestration).
4. Add Transcript Review screen.
5. Add local persistence via SwiftData (`TranscriptSession` model + store).
6. Add 7-day pruning + “Clear all transcripts” on Profile.
7. Hook the Home “Self Practice” tile to this flow.

---

## Confirmed decisions
- Prompt: optional (may be empty); subject is required.
- Word limit: warn after 25, hard max 30.
- Duration: 3–15 minutes, step 1 minute, default 5.
- Countdown: transcript + timer start after the 5-second “get ready”.
- Permissions: block Self Practice if Speech permission is unavailable; offer Real-time Practice as fallback.
- Retention: keep transcripts for 7 days; add “Clear all transcripts” in Profile.

## One remaining detail (default proposal)
- Speech language: use the device language automatically (`Locale.current`). If you want to force English for v0, we can do that too.
