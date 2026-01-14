# PresentPro Web Data Tool (Scrutinized Spec)

This document is a revised + corrected version of `docs/datascraping.md`, updated to match the current PresentPro project decisions from this chat:

- **Gesture labels updated** (current 15-label set).
- **Export format must match the iOS app** (`PoseFeatureEncoder.csvHeader()`): fixed joint order + `x,y,visibility` triples.
- **Body joints are “upper body through waist”** (hips + root included; knees/ankles excluded).
- This tool is **separate from the iOS app** and is meant to supplement the in-app data collection flow.

The goal is to build a **local macOS tool** (run on your Mac) that:
1) downloads images/videos into pose-specific folders,  
2) runs Apple Vision on those assets to extract landmarks,  
3) lets you *verify* labels quickly (instead of full manual labeling),  
4) exports a Create ML–ready CSV compatible with your in-app exports.

---

## 0) Reality Check (Scrutiny / Risks)

### Legal / licensing risk (important)
- “Web scraping” can violate site Terms of Service and/or copyright.
- **Default recommendation:** use **official APIs** (Unsplash/Pexels) and only download assets with licenses that allow your intended use.
- Do not ship scraped assets in the app; only ship the trained `.mlmodel`.

### Data mismatch (domain shift)
- Stock photos / TED screenshots may be **third-person, wide-angle**, with different framing than **front-camera, portrait** iPhone capture.
- Expect scraped data to help **generalization**, but your in-app data will remain the most “on-distribution”.

### Label ambiguity (needs careful sampling)
Some labels are inherently close:
- `open_posture` vs `neutral`
- `referring_to_item` vs `pointing` vs `open_palms`
- `head_down` may correlate with missing eye/ear joints (partial visibility)

Mitigation: targeted queries + “expected pose” foldering + fast verify/skip labeling.

### Vision limitations
- Vision may return **no body observation** when the person is partially occluded.
- Our tool must keep samples even with missing joints (we train with a **visibility mask**), but it should filter out images where *nothing* is detected.

---

## 0.1 System Architecture (v1)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           SYSTEM ARCHITECTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐     │
│  │                 │    │                 │    │                 │     │
│  │  Image Scraper  │───►│  Vision CLI     │───►│  SQLite DB      │     │
│  │  (Python)       │    │  (Swift)        │    │                 │     │
│  │                 │    │                 │    │                 │     │
│  └─────────────────┘    └────────┬────────┘    └────────┬────────┘     │
│                                  │                      │              │
│                                  ▼                      ▼              │
│                    ┌──────────────────────────────┐                    │
│                    │ FastAPI Backend              │                    │
│                    │ (localhost:8000)             │                    │
│                    │ • serves images              │                    │
│                    │ • queues processing jobs     │                    │
│                    │ • manages labeling state     │                    │
│                    │ • exports CSV                │                    │
│                    └──────────────┬───────────────┘                    │
│                                   │                                    │
│                                   ▼                                    │
│                    ┌──────────────────────────────┐                    │
│                    │ Web UI (localhost:3000)      │                    │
│                    │ • verify/skip/relabel        │                    │
│                    │ • keyboard-first labeling    │                    │
│                    │ • skeleton overlay           │                    │
│                    └──────────────────────────────┘                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 1) Current Gesture Labels (15)

**NEGATIVE (Alert User)**
- `arms_crossed` — Arms folded across chest.
- `hands_in_pockets_lap` — One or both hands in pockets or resting in lap.
- `hands_behind_back` — Hands clasped behind body.
- `self_touch_face` — Hand touching face, mouth, or chin (including chin resting on hand).
- `self_touch_neck` — Hand touching neck or throat.
- `arm_gripping` — Hand gripping opposite upper arm.
- `slouching` — Shoulders hunched forward, poor posture.
- `head_down` — Head tilted down / not looking at audience.

**POSITIVE (Reinforce)**
- `open_posture` — Arms relaxed at sides or open, shoulders back.
- `steeple` — Fingertips of both hands touching, pointing upward.
- `open_palms` — Palms visible and facing outward toward audience.
- `referring_to_item` — Gesture indicating a physical or visual item/slide.

**CAUTION (Contextual Warning)**
- `pointing` — Index finger extended and pointing outward.
- `fist` — Hand closed into a tight fist.

**NEUTRAL (Baseline)**
- `neutral` — No specific pose, transitional/resting state.

---

## 2) Must-Match Data Format (Same as iOS Export)

### Coordinate conventions
To be merge-compatible with in-app exports, the web tool must output:
- normalized coords `x,y ∈ [0,1]`
- **SwiftUI-style** y-axis (top = 0, bottom = 1)
- `visibility ∈ {0,1}` for each joint
- **missing joints** encoded as `x=0,y=0,visibility=0`

### Joint order (body = upper body through waist)
This must match `PoseFeatureEncoder.bodyOrder`:
1. nose
2. neck
3. leftEye
4. rightEye
5. leftEar
6. rightEar
7. leftShoulder
8. rightShoulder
9. leftElbow
10. rightElbow
11. leftWrist
12. rightWrist
13. leftHip
14. rightHip
15. root

### Hand joint order (21 each)
This must match `PoseFeatureEncoder.handOrder`:
`wrist, thumbCMC, thumbMP, thumbIP, thumbTip, indexMCP, indexPIP, indexDIP, indexTip, middleMCP, middlePIP, middleDIP, middleTip, ringMCP, ringPIP, ringDIP, ringTip, littleMCP, littlePIP, littleDIP, littleTip`

### CSV header
The web tool’s export should match the iOS header exactly:
- `label` + (`body_*` 15 joints) + (`left_*` 21 joints) + (`right_*` 21 joints)
- each joint contributes: `x,y,v`

Example header shape:
```
label,
body_x0,body_y0,body_v0,...,body_x14,body_y14,body_v14,
left_x0,left_y0,left_v0,...,left_x20,left_y20,left_v20,
right_x0,right_y0,right_v0,...,right_x20,right_y20,right_v20
```

---

## 3) High-Precision Collection Strategy (Avoid Wasted Labeling)

### 3.1 “Expected pose” folders (verification-first)
Scrape/download into pose-named folders so “labeling” becomes *verify or skip*:
```
data/raw_images/
  arms_crossed/
  hands_in_pockets_lap/
  ...
```

The UI should default to:
- “Expected: arms_crossed”
- you press **Y** to confirm, **N** to skip
- optional “relabel” dropdown if it’s clearly a different pose

### 3.2 Per-pose query suggestions
Use multiple high-precision queries per pose. Examples:
- `arms_crossed`: “arms crossed body language”, “arms folded defensive posture”
- `hands_in_pockets_lap`: “hands in pockets standing”, “hands in lap sitting”
- `hands_behind_back`: “hands behind back standing”, “at ease stance”
- `self_touch_face`: “hand on chin thinking”, “touching face nervous”
- `self_touch_neck`: “hand on neck stress”, “neck rub body language”
- `arm_gripping`: “self hug pose”, “arm grab nervous”
- `slouching`: “slouching posture standing”, “hunched shoulders speaker”
- `head_down`: “looking down posture”, “head down shy”
- `open_posture`: “confident speaker open body language”, “TED talk speaker”
- `steeple`: “steeple hands gesture”
- `open_palms`: “open palms gesture speaking”, “palms out honesty gesture”
- `referring_to_item`: “presenter gesturing to slide”, “pointing at screen presenter” (expect overlap with `pointing`)
- `pointing`: “pointing finger speaker”, “index finger pointing”
- `fist`: “fist pump speaker”, “raised fist speech”
- `neutral`: “person standing relaxed”, “idle standing person”

### 3.3 Automated pre-filtering (before you see it)
After Vision processing, auto-filter out:
- no body detected OR no meaningful joints (e.g., < 6 visible body joints)
- extremely tiny person in frame (bounding box too small)
- confidence below threshold (configurable)

You can also add pose-specific “required joints” heuristics (optional):
- `arms_crossed` prefers wrists + elbows + shoulders (but don’t hard-reject; visibility mask is allowed)
- `self_touch_face` prefers at least nose/neck + one wrist

---

## 4) System Architecture (Recommended v1)

Build this as a **local tool** (runs on your Mac; not in the iOS app).

Recommended components:

1) **Backend API** (Python FastAPI)
- orchestrates scraping jobs
- stores image + processing + labeling state in SQLite
- serves images + pose overlays to browser
- exports the final CSV

2) **Vision Processor** (Swift CLI)
- runs VNDetectHumanBodyPoseRequest + VNDetectHumanHandPoseRequest
- outputs normalized points in the same coordinate conventions as the iOS app
- returns a *fixed-size* feature vector + visibility mask (or returns raw points + mask and Python builds the CSV)

3) **Labeling UI** (minimal web UI)
- can start as plain HTML/JS (fast to build)
- keyboard-driven verify/skip/relabel
- draws skeleton overlay on the image

You can add React later if you want richer UI; it’s not required for v1.

---

## 5) Minimal Milestones (Build Plan for Codex)

### Milestone 1 — Project skeleton + storage
- Create `training-tool/` directory (separate from iOS app build).
- Add backend skeleton, SQLite schema, and `data/` dirs.
- Store images on disk with stable IDs.

### Milestone 2 — Scraper (API-based)
- Implement Unsplash + Pexels API clients (requires API keys).
- Download into pose folders (`expected_pose` known at download time).
- Record source URL + license metadata in DB (to audit later).

### Milestone 3 — Vision CLI + processing pipeline
- Swift CLI: process single image -> JSON result:
  - confidence
  - body points (15 joints) + visibility
  - left + right hand points (21 each) + visibility
- Backend: batch process images, cache results in DB.

### Milestone 4 — Labeling UI (verification-first)
- `/label` page:
  - shows current image + skeleton overlay
  - big buttons: Confirm / Skip / Relabel
  - keyboard shortcuts: `Y` confirm, `N` skip, `U` undo, `1..` quick relabel
- Backend endpoints for “next”, “submit”, “undo”, “stats”.

### Milestone 5 — Export CSV (Create ML ready)
- Export only confirmed/relabelled samples.
- Output CSV schema exactly matching iOS `PoseFeatureEncoder.csvHeader()`.
- Provide filters: min_confidence, include_unlabeled=false.

---

## 5.1 Repository Layout (Recommended)

This tool should live outside the iOS app target (separate folder/repo). Example:

```
presentpro-training-tool/
├── backend/                 # FastAPI app
│   ├── app/
│   │   ├── main.py
│   │   ├── config.py
│   │   ├── database.py
│   │   ├── models.py
│   │   ├── services/
│   │   │   ├── scraper.py
│   │   │   ├── vision.py
│   │   │   └── export.py
│   │   └── routers/
│   │       ├── scrape.py
│   │       ├── process.py
│   │       ├── label.py
│   │       └── export.py
│   └── requirements.txt
├── vision-cli/              # SwiftPM CLI
│   ├── Package.swift
│   └── Sources/VisionCLI/main.swift
├── frontend/                # minimal UI (HTML/JS) OR React
│   └── ...
└── data/
    ├── raw_images/          # downloaded images by expected pose
    ├── db.sqlite
    └── exports/
```

---

## 5.2 Database Schema (SQLite)

You can start minimal and expand later.

```sql
CREATE TABLE images (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  filename TEXT NOT NULL,
  expected_pose TEXT NOT NULL,
  source TEXT NOT NULL,
  source_url TEXT,
  status TEXT NOT NULL DEFAULT 'pending', -- pending|processed|labeled|skipped|failed
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(filename)
);

CREATE TABLE pose_data (
  image_id INTEGER PRIMARY KEY,
  confidence REAL,
  features_json TEXT, -- JSON array[Float] length 171 (x,y,v triples)
  FOREIGN KEY(image_id) REFERENCES images(id)
);

CREATE TABLE labels (
  image_id INTEGER PRIMARY KEY,
  assigned_pose TEXT NOT NULL,
  is_verified INTEGER NOT NULL DEFAULT 0,
  labeled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(image_id) REFERENCES images(id)
);
```

Note: store `features_json` only; the UI can reconstruct joints from the fixed order.

---

## 5.3 Backend API (minimal)

### Scrape
- `POST /api/scrape/start`
  - input: `expected_pose`, `source`, `queries[]`, `images_per_query`
  - output: `job_id`
- `GET /api/scrape/status/{job_id}`

### Process (Vision extraction)
- `POST /api/process/start`
  - input: optional `expected_pose` (null = all pending)
  - output: `job_id`, `total`
- `GET /api/process/status/{job_id}`

### Label (verification-first)
- `GET /api/label/next?expected_pose={pose|all}`
  - returns next unlabeled image + pose_data
- `POST /api/label/submit`
  - `action=confirm|skip|relabel`
  - `assigned_pose` required for confirm/relabel
- `POST /api/label/undo`
- `GET /api/label/stats`

### Export
- `GET /api/export/preview`
- `POST /api/export/csv`
  - options: `filename`, `min_confidence`, `include_low_confidence`
- `GET /api/export/download/{filename}`

### Serve images
- `GET /images/{expected_pose}/{filename}`

---

## 5.4 Vision CLI (must match iOS feature encoding)

### Commands
- `vision-cli process --input <image> --output <json>`
- `vision-cli batch --input-dir <dir> --output-dir <dir>`

### JSON output (v1)

Store the final flat feature vector to reduce mismatch risk:

```json
{
  "success": true,
  "confidence": 0.82,
  "features": [0.51, 0.12, 1, 0.50, 0.18, 1, "... 171 floats total ..."],
  "error": null
}
```

Notes:
- `features` must match the `label + PoseFeatureEncoder` CSV feature order.
- The CLI should output `x,y` in SwiftUI coordinates (y flipped) and include visibility flags.

---

## 5.5 Labeling UI (keyboard-first)

Minimum UI:
- show image + overlay
- show “Expected: X”
- buttons: Confirm / Skip / Relabel
- hotkeys:
  - `Y`: confirm expected
  - `N`: skip
  - `U`: undo
  - `1..9,0,-,=`: quick relabel (map to the most common labels)

Suggested hotkey map (tweak as you like):
- `1` arms_crossed
- `2` hands_in_pockets_lap
- `3` hands_behind_back
- `4` self_touch_face
- `5` self_touch_neck
- `6` arm_gripping
- `7` slouching
- `8` head_down
- `9` open_posture
- `0` steeple
- `-` open_palms
- `=` referring_to_item
- `p` pointing
- `f` fist
- `x` neutral

---

## 6) Key Corrections vs `docs/datascraping.md`

1) **Joint set + CSV schema must match the app**
   - Old doc included knees/ankles and JSON points; current project exports a fixed-width CSV with visibility mask.

2) **Labels must match current list**
   - Remove old labels like `precision_grip`, `power_stance`, `fig_leaf`, etc.

3) **Orientation / coordinate convention must match iOS export**
   - Export must be “SwiftUI coords” (y flipped) with visibility mask.

4) **Complexity**
   - React + Tailwind can be deferred; a keyboard-driven HTML UI is enough for v1.

5) **Avoid scraping random data**
   - The tool should bias collection into pose folders and make labeling a verify/skip step.

---

## 7) Non-goals (for this tool)

- Training the model inside the tool (Create ML is still the training step).
- Merging with in-app CSVs (out of scope for now, but schema compatibility enables it).
- Shipping scraped images anywhere; this is a local-only dataset pipeline.
