# Gesture Classification Plan (Phase 2 - Draft)

## Goals

- Add basic, reliable gesture detection with clear feedback.
- Keep detection rules deterministic and testable.
- Integrate framing guide so it responds to body visibility.
- Provide lightweight UI feedback without overwhelming users.

---

## Brainstorming: Starter Gesture Set

High-confidence, low-risk gestures first:

1) **Arms crossed**
   - Wrists near opposite elbows + wrists closer than shoulder width.
2) **Hands in pockets / hidden hands**
   - Wrists below hip line and near hips.
3) **Open posture**
   - Hands wider than shoulders and above hip level.
4) **Frozen stance**
   - Low movement variance over a time window.
5) **Fidgeting**
   - High movement variance over a time window.

Optional later:
- **Pointing gesture** (index finger extended, hand raised).
- **Counting gesture** (raised fingers count).
- **Hands behind back** (wrists behind torso, hard with 2D).

---

## System Design Overview

### Backend (System Processing)

**Input:** `BodyPose`, `HandPose` (smoothed) at ~10–15 fps  
**Output:** `GestureEvent` + live `currentGestures` set

Pipeline:
1) **Pose sampling** (from PoseDetectionService)
2) **Gesture rules engine**
3) **Debounce and duration tracking**
4) **Event emission**
5) **UI feedback**

### Frontend (User Experience)

**During practice:**
- Small banner or badges when a gesture persists.
- Framing guide disappears when body is fully visible.
- “Move back” or “Move closer” hints if body visibility drops.

**After session:**
- Timeline of detected gestures (not in Phase 2 scope).

---

## Framing Guide Integration

### Detection Rules (Body Visibility)

Define “body visible” if:
- Core joints present: `neck`, both shoulders, both hips
- At least 8–10 body joints detected
- Body confidence > 0.3

Pseudo:
```swift
let required: [BodyJoint] = [.neck, .leftShoulder, .rightShoulder, .leftHip, .rightHip]
let hasRequired = required.allSatisfy { pose.points[$0] != nil }
let jointCount = pose.points.count
let isVisible = hasRequired && jointCount >= 10 && pose.confidence > 0.3
```

### UI Behavior

- If `isVisible == true`: hide framing guide.
- If false for > 1s: show framing guide + hint:
  - If shoulders missing or too few joints: “Move back”
  - If hips missing but shoulders visible: “Step back to show full body”
  - If joints are large and concentrated at top: “Move farther from camera”

---

## Gesture Rules (Detailed)

### 1) Arms Crossed

Signals:
- Left wrist close to right elbow OR right wrist close to left elbow.
- Wrists roughly centered (not far to sides).
- Wrists closer together than shoulder width.

Pseudo:
```swift
func isArmsCrossed(_ body: BodyPose) -> Bool {
    guard let lw = body.points[.leftWrist],
          let rw = body.points[.rightWrist],
          let le = body.points[.leftElbow],
          let re = body.points[.rightElbow],
          let ls = body.points[.leftShoulder],
          let rs = body.points[.rightShoulder] else { return false }

    let shoulderWidth = distance(ls, rs)
    let wristsClose = distance(lw, rw) < shoulderWidth * 0.6
    let leftNearRightElbow = distance(lw, re) < shoulderWidth * 0.5
    let rightNearLeftElbow = distance(rw, le) < shoulderWidth * 0.5

    return wristsClose && (leftNearRightElbow || rightNearLeftElbow)
}
```

### 2) Hands in Pockets / Hidden Hands

Signals:
- Wrist below hip and near hip for > N frames.

```swift
func isHandsHidden(_ body: BodyPose) -> Bool {
    guard let lw = body.points[.leftWrist],
          let rw = body.points[.rightWrist],
          let lh = body.points[.leftHip],
          let rh = body.points[.rightHip] else { return false }

    let hipWidth = distance(lh, rh)
    let leftHidden = lw.y > lh.y && distance(lw, lh) < hipWidth * 0.6
    let rightHidden = rw.y > rh.y && distance(rw, rh) < hipWidth * 0.6
    return leftHidden || rightHidden
}
```

### 3) Open Posture

Signals:
- Hands spread wider than shoulders.
- Hands above hip line.
- Not crossed arms.

```swift
func isOpenPosture(_ body: BodyPose) -> Bool {
    guard let lw = body.points[.leftWrist],
          let rw = body.points[.rightWrist],
          let ls = body.points[.leftShoulder],
          let rs = body.points[.rightShoulder],
          let lh = body.points[.leftHip],
          let rh = body.points[.rightHip] else { return false }

    let shoulderWidth = distance(ls, rs)
    let handsWide = distance(lw, rw) > shoulderWidth * 1.2
    let hipY = (lh.y + rh.y) / 2
    let handsVisible = lw.y < hipY && rw.y < hipY

    return handsWide && handsVisible && !isArmsCrossed(body)
}
```

### 4) Frozen Stance

Signals:
- Very low movement variance over 2–3 seconds.

```swift
movementVariance < 0.005 over 2s window
```

### 5) Fidgeting

Signals:
- High movement variance over 2–3 seconds.

```swift
movementVariance > 0.02 over 2s window
```

---

## Gesture State & Debouncing

Use a state machine to avoid flicker:

- `candidate` if rule true for >= 0.5s
- `active` if candidate persists for >= 1.0s
- `cooldown` to avoid immediate re-trigger

Pseudo:
```swift
struct GestureState {
    var isActive = false
    var lastChange: TimeInterval = 0
}

if ruleTrue {
   if !state.isActive && elapsed > 1.0 { activate() }
} else if state.isActive && elapsed > 0.5 { deactivate() }
```

---

## Feedback UI (Phase 2)

### Live badges

- Small banner at bottom: “Open posture ✓”
- Only show one at a time; prioritize negative feedback.
- Use 2–3s auto-dismiss for transient gestures.

### Positioning feedback

- “Move back” or “Move closer” text near framing guide.
- Hide guide when body is clearly visible.

---

## Suggested File Additions

- `Engine/GestureRules.swift`
- `Engine/MovementAnalyzer.swift`
- `Services/GestureClassifier.swift`
- `Models/GestureEvent.swift`
- `Views/Components/FeedbackBadge.swift`

---

## Minimal Phase 2 Checklist

- Implement `GestureRules` for 3–5 gestures.
- Add movement variance tracker.
- Implement debounced `GestureClassifier`.
- Add “Live feedback badge” UI.
- Connect classifier to PracticeView.
- Integrate framing guide visibility rules.

