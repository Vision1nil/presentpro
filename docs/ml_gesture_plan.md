# PresentPro ML Gesture Plan (Draft)

Goal: move gesture detection to a custom ML model (single combined model) while keeping the current Vision pose pipeline for landmark extraction and overlays.

This plan reflects the current decisions and can be refined once the data collection tooling is built.

---

## 1) Model Options (Decision Locked)

### Option A: Single Combined Model (confirmed)
- Input: body + hands in one feature vector.
- Output: one gesture label (multi-class).
- Benefit: captures full-body context (hand shape + arm position + torso posture).
- Trade-off: needs a strategy for missing joints (partial body/hand visibility).

### Option B: Separate Models
- Input: body model + hand model(s).
- Output: two labels merged in logic.
- Benefit: easier to train on partial visibility.
- Trade-off: loses combined context and needs merging logic.

Decision: Option A is final, and the model should support partial visibility (e.g., half body).

---

## 2) Gesture Set (Final)

Total classes: 15 (15ish target, plus neutral and head_down).

| ID | Label | Description | Category |
|----|-------|-------------|----------|
| N1 | arms_crossed | Arms folded across chest | Negative |
| N2 | hands_in_pockets_lap | One or both hands in pockets or resting in lap | Negative |
| N3 | hands_behind_back | Hands clasped behind body | Negative |
| N4 | self_touch_face | Hand touching face, mouth, or chin (including chin resting on hand) | Negative |
| N5 | self_touch_neck | Hand touching neck or throat | Negative |
| N6 | arm_gripping | Hand gripping opposite upper arm | Negative |
| N7 | slouching | Shoulders hunched forward, poor posture | Negative |
| N8 | head_down | Head tilted down / not looking at audience | Negative |
| P1 | open_posture | Arms relaxed at sides or open, shoulders back | Positive |
| P2 | steeple | Fingertips of both hands touching, pointing upward | Positive |
| P3 | open_palms | Palms visible and facing outward toward audience | Positive |
| P4 | referring_to_item | Gesture indicating a physical or visual item/slide | Positive |
| C1 | pointing | Index finger extended and pointing outward | Caution |
| C2 | fist | Hand closed into a tight fist | Caution |
| B1 | neutral | No specific pose, transitional or resting state | Neutral |

---

## 3) Data Collection Plan (Phase 1)

### 3.1 Capture Tool (in-app, not production)
- New view from Home screen: "Data Collection".
- Uses Vision to extract body + hand landmarks.
- Timed capture mode:
  - Tap "Capture".
  - 3-second countdown.
  - Captures 10 consecutive frames (10 samples).
- Samples are stored locally and exported to CSV for Create ML training.

### 3.2 Sample Requirements (ballpark)
- Minimum viable: 50-100 per class.
- Demo-ready: 100-200 per class.
- Strong: 200-400 per class.

Total samples for 15 classes:
- Minimum: 750-1500
- Recommended: 1500-3000

### 3.3 Data Mix
- Initial data: personal + family only.
- Future: allow additional datasets (e.g., scraped or external) without code changes.

### 3.4 Review Flow
- Export-first workflow (no in-app review for now).
- Review and clean in a spreadsheet or script after export if needed.

---

## 4) Training Plan (Phase 2)

### 4.1 Normalize Features
- Build a normalized feature vector per sample.
- Normalize by center + scale of all joints.
- Keep consistent joint order for body + left hand + right hand.
- Use upper body through the waist (include hips + root; exclude knees/ankles).
- Include a visibility mask to handle missing joints.

### 4.2 Train Model
- Use Create ML (tabular or classifier).
- Train, evaluate, and export `.mlmodel`.
- Define a minimum acceptable confidence threshold.
- Minimum acceptable overall accuracy: 80%.

### 4.3 Model QA
- Track confusion matrix per class.
- Re-collect data for weak classes.

---

## 5) Integration Plan (Phase 3)

### 5.1 Runtime Inference
- Feed normalized pose vector into ML model.
- Apply smoothing window (e.g., 5 frames).
- Only show feedback when confidence >= threshold.

### 5.2 Feedback Mapping
- Map each label to UI messaging.
- Separate positive vs warning tone.

---

## 6) Data Export Format (Confirmed)

CSV, one row per sample.

Header layout (example):
```
label,
body_x0,body_y0,body_v0, ... body_x14,body_y14,body_v14,
left_x0,left_y0,left_v0, ... left_x20,left_y20,left_v20,
right_x0,right_y0,right_v0, ... right_x20,right_y20,right_v20
```

Notes:
- `v` is the visibility mask (1 = visible, 0 = missing).
- Missing joints use `x=0,y=0` with `v=0`.
- Upper-body joints in order: nose, neck, leftEye, rightEye, leftEar, rightEar, leftShoulder, rightShoulder, leftElbow, rightElbow, leftWrist, rightWrist, leftHip, rightHip, root.

## 7) File/Folder Plan (Proposed)

```
PresentPro/
├── ML/
│   └── GestureClassifier.mlmodel
├── DataCollection/
│   ├── GestureDataCollectionView.swift
│   ├── GestureSampleStore.swift
│   └── GestureExport.swift
├── Services/
│   ├── GestureMLClassifier.swift
│   └── PoseFeatureEncoder.swift
├── Models/
│   ├── GestureLabel.swift
│   └── GestureSample.swift
└── docs/
    └── ml_gesture_plan.md
```

---

## 8) Open Questions (Must Confirm)

None for now.

---

## 9) Data Collection Implementation Checklist

### UI + Flow
- Add "Data Collection" button on Home screen.
- Create `GestureDataCollectionView` with:
  - Camera preview.
  - Skeleton overlay for body + hands.
  - Gesture label picker (select the pose you're performing).
  - "Capture" button with 3-second countdown.
  - Progress indicator for 10 samples captured.
  - Export button.

### Sampling Logic
- Capture the latest body + hand poses during countdown.
- On capture start:
  - Wait 3 seconds.
  - Record 10 consecutive frames (one per pose update).
- Store samples in memory; persist to disk after capture session if needed.

### Feature Encoding
- Build a fixed joint order:
  - 19 body joints.
  - 21 left-hand joints.
  - 21 right-hand joints.
- For each joint:
  - x, y (normalized).
  - visibility flag (1/0).
- Missing joints: x=0, y=0, v=0.

### Export
- Export CSV to Documents directory.
- CSV header includes label + all joint columns.
- Present iOS share sheet to move the file to Mac.

---

## 10) Training Checklist (Create ML)

1. Open Create ML.
2. New Project → Tabular Classifier.
3. Import exported CSV.
4. Target column: `label`.
5. Train model and check accuracy (>= 80%).
6. Export `.mlmodel`.
7. Add `.mlmodel` to Xcode `ML/`.
