# PresentPro - LLM Integration (Future Feature)

## Goal

Keep real-time coaching deterministic and low-latency while using an LLM for richer post-session feedback.

---

## Proposed Split

**Real-time (rules-based):**
- Gesture badges and posture prompts.
- Filler word counts and pace meter.
- Clear, predictable feedback with minimal latency.

**Post-session (LLM):**
- Analyze transcript plus session metrics.
- Provide higher-level coaching, rewrites, and practice drills.
- Summarize strengths, weaknesses, and next steps.

---

## Input to LLM

Send a compact payload after the session:
- Full transcript.
- Session metrics summary (gesture durations, pace stats, filler counts).
- Key timestamps (peaks, problem windows).
- Session mode (freeform, timed, interview, etc.).

---

## Output from LLM

Expected response fields:
- 3 strengths.
- 3 improvement areas.
- 3 actionable edits (phrase-level rewrites).
- 2-3 targeted practice drills.
- Optional audience-specific advice.

---

## Privacy and Opt-In

- Make LLM feedback optional and explicit.
- Allow local-only mode with no upload.
- Show exactly what is sent before submission.

---

## UI Placement

Results screen:
- Show deterministic stats first.
- Show LLM feedback in a separate "Coach Notes" section.

