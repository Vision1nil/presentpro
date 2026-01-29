# Transcript Feature Fix Plan (v0) — Issues + Checklist

Date: 2026-01-29

Scope: Self Practice transcript capture, merge logic, persistence, and review UI.

## Checklist

- [x] Prevent duplicated text during speech restarts (route change / interruption) by making token timestamps monotonic across restarts.
- [x] Ignore stale recognition callbacks (old tasks) so late partials/errors can’t corrupt the current transcript.
- [x] Fix audio tap concurrency hazard (`@MainActor` service reading `request` from audio thread) by removing cross-actor access from the tap closure.
- [x] Deactivate `AVAudioSession` on stop/finalize to avoid holding audio resources longer than needed.
- [x] Stop the Self Practice session cleanly on speech errors (don’t keep timer/camera running; don’t save bogus records).
- [x] Stop or finalize the Self Practice session when the app backgrounds (privacy + timing correctness).
- [x] Reduce UI churn: don’t publish transcript updates during the live session if the UI isn’t rendering them.
- [x] Reduce review-screen work: compute timestamped chunks once instead of recomputing on every render.
- [x] Make 7-day retention real: prune transcripts at app start (not only on Profile open / new saves).

## Notes / Expected Outcomes

- No “same phrase twice” transcripts after Bluetooth/route changes.
- No transcript corruption from late callbacks after restarts.
- No background audio capture or runaway timers.
- Review screen stays smooth on long transcripts.
