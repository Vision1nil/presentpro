# PresentPro TODO

## Gesture + Gaze
- Add `head_down` to the ML training set (done in label list).
- Implement Vision-based head-down heuristic for A12+ devices.
- Add ARKit TrueDepth eye-contact detection as an optional upgrade path.
- Add gesture timestamps with descriptions to session outputs.
- Add transcript timestamps for spoken content.
- Decide transcript storage strategy (local vs sync), including encryption-at-rest, retention/deletion, and RLS rules.

## ML Pipeline
- Implement Create ML training and evaluate against 80% accuracy target.
- Add model integration once a stable `.mlmodel` is trained.
