# PresentPro Agent Guidelines

## Purpose

PresentPro is an iOS app that coaches presentation delivery using on-device computer vision and speech analysis. The product must remain privacy-first and real-time friendly.

## Core Principles

- Privacy first: keep processing on-device; any cloud/LLM use must be opt-in and post-session.
- Real-time stability: no heavy work on the main thread; avoid unpredictable latency.
- Deterministic feedback for live coaching; richer analysis belongs in post-session summaries.
- Build incrementally and keep the app shippable at each phase.

## Architecture Expectations

- UI in SwiftUI, state in ViewModels.
- Services for Camera, Pose, Speech, and Gesture classification.
- SwiftData for persistence; keep models stable and small.
- SessionRecorder aggregates metrics and events (single source of truth).
- Rules and thresholds live in Engine/ (configurable and testable).

## Code Style

- Swift concurrency (async/await) where appropriate.
- Prefer protocol-driven design for service mocking.
- Minimal dependencies; use Apple frameworks unless justified.
- Keep files focused: one main type per file.
- Use descriptive names; avoid abbreviations.

## Performance & UX

- Process every Nth frame for Vision when needed.
- Debounce gesture changes to avoid UI flicker.
- Pause processing on background or when permissions are missing.
- Always surface permission state and recovery steps in UI.

## Testing

- Unit tests for gesture rules and scoring.
- Mock services for camera/speech in tests.
- Avoid per-frame persistence; store events/metrics only.

## Docs to Keep in Sync

- `docs/architecture.md`
- `docs/models.md`
- `docs/llm_integration.md`

