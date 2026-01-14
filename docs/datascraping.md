# PresentPro Training Data Collection Tool

## Overview

A local web application that runs on macOS to collect, process, and label training data for a pose classification ML model. The tool scrapes images from stock photo sites, extracts pose coordinates using Apple Vision, and provides a fast labeling interface.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           SYSTEM ARCHITECTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐     │
│  │                 │    │                 │    │                 │     │
│  │  Web Scraper    │───►│  Vision CLI     │───►│  SQLite DB      │     │
│  │  (Python)       │    │  (Swift)        │    │                 │     │
│  │                 │    │                 │    │                 │     │
│  └─────────────────┘    └─────────────────┘    └────────┬────────┘     │
│                                                         │               │
│                                                         ▼               │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │  FastAPI Backend (localhost:8000)                                │  │
│  │  • Serves images                                                 │  │
│  │  • Manages labeling state                                        │  │
│  │  • Exports CSV                                                   │  │
│  │                                                                   │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │  React Frontend (localhost:3000)                                 │  │
│  │  • Scraping UI                                                   │  │
│  │  • Processing UI                                                 │  │
│  │  • Labeling UI with skeleton overlay                            │  │
│  │  • Export UI                                                     │  │
│  │                                                                   │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Pose Classes

The model will classify these 15 poses:

```
NEGATIVE (Alert User):
- arms_crossed: Arms folded across chest
- hands_in_pockets_lap: One or both hands in pockets or resting in lap
- hands_behind_back: Hands clasped behind body
- self_touch_face: Hand touching face, mouth, or chin (including chin resting on hand)
- self_touch_neck: Hand touching neck or throat
- arm_gripping: Hand gripping opposite upper arm
- slouching: Shoulders hunched forward, poor posture
- head_down: Head tilted down, not looking at audience

POSITIVE (Reinforce):
- open_posture: Arms relaxed at sides or open, shoulders back
- steeple: Fingertips of both hands touching, pointing upward
- open_palms: Palms visible and facing outward toward audience
- referring_to_item: Gesture indicating a physical or visual item/slide

CAUTION (Contextual Warning):
- pointing: Index finger extended and pointing outward
- fist: Hand closed into a tight fist

NEUTRAL (Baseline):
- neutral: No specific pose, transitional/resting state
```

---

## Tech Stack

| Component | Technology | Version |
|-----------|------------|---------|
| Backend | Python + FastAPI | Python 3.11+, FastAPI 0.100+ |
| Frontend | React + TypeScript | React 18+, Vite |
| Database | SQLite | 3.x |
| Image Processing | Swift CLI (Apple Vision) | Swift 5.9+ |
| HTTP Client | httpx (Python) | For async scraping |
| UI Components | Tailwind CSS | 3.x |
| State Management | React hooks + Context | Built-in |

---

## File Structure

```
presentpro-training/
├── backend/
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py                 # FastAPI app entry point
│   │   ├── config.py               # Configuration settings
│   │   ├── database.py             # SQLite connection and models
│   │   ├── routers/
│   │   │   ├── __init__.py
│   │   │   ├── scraping.py         # Scraping endpoints
│   │   │   ├── processing.py       # Vision processing endpoints
│   │   │   ├── labeling.py         # Labeling endpoints
│   │   │   └── export.py           # Export endpoints
│   │   ├── services/
│   │   │   ├── __init__.py
│   │   │   ├── scraper.py          # Image scraping logic
│   │   │   ├── vision_processor.py # Calls Swift CLI
│   │   │   └── exporter.py         # CSV export logic
│   │   └── models/
│   │       ├── __init__.py
│   │       └── schemas.py          # Pydantic models
│   ├── requirements.txt
│   └── run.py                      # Start script
│
├── vision-cli/
│   ├── Package.swift
│   └── Sources/
│       └── VisionCLI/
│           └── main.swift          # Swift CLI for pose extraction
│
├── frontend/
│   ├── src/
│   │   ├── App.tsx
│   │   ├── main.tsx
│   │   ├── index.css
│   │   ├── api/
│   │   │   └── client.ts           # API client
│   │   ├── components/
│   │   │   ├── Layout.tsx
│   │   │   ├── Sidebar.tsx
│   │   │   ├── SkeletonOverlay.tsx # Canvas overlay for pose
│   │   │   ├── ProgressBar.tsx
│   │   │   └── PoseSelector.tsx
│   │   ├── pages/
│   │   │   ├── ScrapePage.tsx
│   │   │   ├── ProcessPage.tsx
│   │   │   ├── LabelPage.tsx
│   │   │   └── ExportPage.tsx
│   │   ├── hooks/
│   │   │   ├── useKeyboard.ts      # Keyboard shortcut handling
│   │   │   └── useLabeling.ts      # Labeling state management
│   │   └── types/
│   │       └── index.ts            # TypeScript types
│   ├── package.json
│   ├── tsconfig.json
│   ├── vite.config.ts
│   └── tailwind.config.js
│
├── data/
│   ├── images/                     # Downloaded images organized by pose
│   │   ├── arms_crossed/
│   │   ├── hands_in_pockets_lap/
│   │   └── .../
│   ├── database.sqlite             # SQLite database
│   └── exports/                    # Exported CSV files
│
├── scripts/
│   ├── setup.sh                    # Initial setup script
│   └── start.sh                    # Start both backend and frontend
│
└── README.md
```

---

## Database Schema

```sql
-- Images table
CREATE TABLE images (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    filename TEXT NOT NULL UNIQUE,
    source TEXT NOT NULL,              -- 'unsplash', 'pexels', 'manual'
    source_url TEXT,                   -- Original URL if scraped
    expected_pose TEXT NOT NULL,       -- Pose we searched for
    status TEXT DEFAULT 'pending',     -- 'pending', 'processed', 'labeled', 'skipped', 'failed'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Pose data extracted by Vision
CREATE TABLE pose_data (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    image_id INTEGER NOT NULL UNIQUE,
    confidence REAL,
    body_points TEXT,                  -- JSON: {"nose": [x, y], "neck": [x, y], ...}
    left_hand_points TEXT,             -- JSON or null if no hand detected
    right_hand_points TEXT,            -- JSON or null
    body_visibility TEXT,              -- JSON: {"nose": true, "neck": true, ...}
    FOREIGN KEY (image_id) REFERENCES images(id)
);

-- Labels assigned by user
CREATE TABLE labels (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    image_id INTEGER NOT NULL UNIQUE,
    assigned_pose TEXT NOT NULL,       -- The label user assigned
    is_verified BOOLEAN DEFAULT FALSE, -- True if user confirmed expected pose was correct
    labeled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (image_id) REFERENCES images(id)
);

-- Search queries used for scraping
CREATE TABLE search_queries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pose TEXT NOT NULL,
    query TEXT NOT NULL,
    source TEXT NOT NULL,
    images_found INTEGER DEFAULT 0,
    last_used TIMESTAMP
);
```

---

## Backend API Endpoints

### Scraping Endpoints

```
POST /api/scrape/start
    Request: {
        "pose": "arms_crossed",
        "queries": ["arms crossed body language", "defensive posture"],
        "source": "unsplash",
        "images_per_query": 30
    }
    Response: {
        "job_id": "uuid",
        "status": "started"
    }

GET /api/scrape/status/{job_id}
    Response: {
        "job_id": "uuid",
        "status": "running" | "completed" | "failed",
        "progress": 45,
        "total": 90,
        "images_saved": 42
    }

GET /api/scrape/suggestions/{pose}
    Response: {
        "pose": "arms_crossed",
        "suggested_queries": [
            "arms crossed body language",
            "defensive posture standing",
            "arms folded person"
        ]
    }
```

### Processing Endpoints

```
POST /api/process/start
    Request: {
        "pose": "arms_crossed" | null  // null = process all pending
    }
    Response: {
        "job_id": "uuid",
        "images_to_process": 156
    }

GET /api/process/status/{job_id}
    Response: {
        "job_id": "uuid",
        "status": "running" | "completed",
        "processed": 45,
        "total": 156,
        "successful": 40,
        "failed": 5
    }
```

### Labeling Endpoints

```
GET /api/label/next?pose={pose}
    Response: {
        "image": {
            "id": 123,
            "filename": "arms_crossed_001.jpg",
            "url": "/images/arms_crossed/arms_crossed_001.jpg",
            "expected_pose": "arms_crossed",
            "pose_data": {
                "confidence": 0.87,
                "body_points": {...},
                "left_hand_points": {...},
                "right_hand_points": null
            }
        },
        "progress": {
            "labeled": 45,
            "total": 156,
            "pose_counts": {...}
        }
    }

POST /api/label/submit
    Request: {
        "image_id": 123,
        "action": "confirm" | "skip" | "relabel",
        "assigned_pose": "arms_crossed"  // Required if action is "confirm" or "relabel"
    }
    Response: {
        "success": true,
        "next_image_id": 124
    }

POST /api/label/undo
    Response: {
        "success": true,
        "reverted_image_id": 123
    }

GET /api/label/stats
    Response: {
        "total_images": 1500,
        "by_status": {
            "pending": 200,
            "processed": 1100,
            "labeled": 800,
            "skipped": 50,
            "failed": 150
        },
        "by_pose": {
            "arms_crossed": {"total": 100, "labeled": 85},
            "hands_in_pockets_lap": {"total": 90, "labeled": 72},
            ...
        }
    }
```

### Export Endpoints

```
GET /api/export/preview
    Response: {
        "total_samples": 1847,
        "by_pose": {
            "arms_crossed": 156,
            "hands_in_pockets_lap": 112,
            ...
        },
        "warnings": [
            {"pose": "hands_behind_back", "count": 45, "message": "Below recommended 80 samples"}
        ]
    }

POST /api/export/csv
    Request: {
        "filename": "training_data_v1.csv",
        "include_low_confidence": false,
        "min_confidence": 0.5
    }
    Response: {
        "success": true,
        "filepath": "/exports/training_data_v1.csv",
        "samples": 1847
    }

GET /api/export/download/{filename}
    Response: CSV file download
```

### Image Serving

```
GET /images/{pose}/{filename}
    Response: Image file (JPEG/PNG)
```

---

## Swift Vision CLI

### Build and Usage

```bash
# Build
cd vision-cli
swift build -c release

# Usage
.build/release/VisionCLI process --input /path/to/image.jpg --output /path/to/output.json
.build/release/VisionCLI batch --input-dir /path/to/images --output-dir /path/to/json
```

### Output Format

```json
{
    "success": true,
    "confidence": 0.87,
    "body_points": {
        "nose": [0.52, 0.12],
        "neck": [0.51, 0.18],
        "left_shoulder": [0.42, 0.22],
        "right_shoulder": [0.60, 0.22],
        "left_elbow": [0.35, 0.38],
        "right_elbow": [0.67, 0.38],
        "left_wrist": [0.58, 0.35],
        "right_wrist": [0.44, 0.35],
        "left_hip": [0.45, 0.52],
        "right_hip": [0.57, 0.52],
        "left_knee": [0.44, 0.72],
        "right_knee": [0.58, 0.72],
        "left_ankle": [0.43, 0.92],
        "right_ankle": [0.59, 0.92],
        "left_eye": [0.48, 0.08],
        "right_eye": [0.54, 0.08],
        "left_ear": [0.42, 0.10],
        "right_ear": [0.60, 0.10],
        "root": [0.51, 0.52]
    },
    "body_visibility": {
        "nose": true,
        "neck": true,
        "left_shoulder": true,
        "right_shoulder": true,
        "left_elbow": true,
        "right_elbow": true,
        "left_wrist": true,
        "right_wrist": true,
        "left_hip": true,
        "right_hip": true,
        "left_knee": true,
        "right_knee": true,
        "left_ankle": false,
        "right_ankle": false,
        "left_eye": true,
        "right_eye": true,
        "left_ear": true,
        "right_ear": true,
        "root": true
    },
    "left_hand_points": {
        "wrist": [0.58, 0.35],
        "thumb_cmc": [0.59, 0.36],
        "thumb_mp": [0.60, 0.37],
        "thumb_ip": [0.61, 0.38],
        "thumb_tip": [0.62, 0.39],
        "index_mcp": [0.58, 0.38],
        "index_pip": [0.58, 0.40],
        "index_dip": [0.58, 0.42],
        "index_tip": [0.58, 0.44],
        "middle_mcp": [0.57, 0.38],
        "middle_pip": [0.57, 0.40],
        "middle_dip": [0.57, 0.42],
        "middle_tip": [0.57, 0.44],
        "ring_mcp": [0.56, 0.38],
        "ring_pip": [0.56, 0.40],
        "ring_dip": [0.56, 0.42],
        "ring_tip": [0.56, 0.44],
        "little_mcp": [0.55, 0.38],
        "little_pip": [0.55, 0.40],
        "little_dip": [0.55, 0.42],
        "little_tip": [0.55, 0.44]
    },
    "right_hand_points": null
}
```

### Swift CLI Source Code

```swift
// vision-cli/Sources/VisionCLI/main.swift

import Foundation
import Vision
import AppKit
import ArgumentParser

@main
struct VisionCLI: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "VisionCLI",
        abstract: "Extract pose data from images using Apple Vision",
        subcommands: [Process.self, Batch.self]
    )
}

struct Process: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Process a single image"
    )
    
    @Option(name: .long, help: "Input image path")
    var input: String
    
    @Option(name: .long, help: "Output JSON path")
    var output: String
    
    func run() throws {
        let result = try processImage(at: URL(fileURLWithPath: input))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(result)
        try data.write(to: URL(fileURLWithPath: output))
        print("Processed: \(input)")
    }
}

struct Batch: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Process all images in a directory"
    )
    
    @Option(name: .long, help: "Input directory")
    var inputDir: String
    
    @Option(name: .long, help: "Output directory for JSON files")
    var outputDir: String
    
    func run() throws {
        let inputURL = URL(fileURLWithPath: inputDir)
        let outputURL = URL(fileURLWithPath: outputDir)
        
        try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)
        
        let files = try FileManager.default.contentsOfDirectory(at: inputURL, includingPropertiesForKeys: nil)
        let imageFiles = files.filter { ["jpg", "jpeg", "png"].contains($0.pathExtension.lowercased()) }
        
        var processed = 0
        var failed = 0
        
        for imageURL in imageFiles {
            do {
                let result = try processImage(at: imageURL)
                let outputFile = outputURL.appendingPathComponent(imageURL.deletingPathExtension().lastPathComponent + ".json")
                
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                let data = try encoder.encode(result)
                try data.write(to: outputFile)
                processed += 1
            } catch {
                print("Failed: \(imageURL.lastPathComponent) - \(error)")
                failed += 1
            }
        }
        
        print("Completed: \(processed) processed, \(failed) failed")
    }
}

// MARK: - Pose Extraction

struct PoseResult: Codable {
    let success: Bool
    let confidence: Double?
    let bodyPoints: [String: [Double]]?
    let bodyVisibility: [String: Bool]?
    let leftHandPoints: [String: [Double]]?
    let rightHandPoints: [String: [Double]]?
    let error: String?
}

func processImage(at url: URL) throws -> PoseResult {
    guard let image = NSImage(contentsOf: url),
          let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        return PoseResult(success: false, confidence: nil, bodyPoints: nil, bodyVisibility: nil,
                         leftHandPoints: nil, rightHandPoints: nil, error: "Failed to load image")
    }
    
    let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    
    // Body pose request
    let bodyRequest = VNDetectHumanBodyPoseRequest()
    
    // Hand pose request
    let handRequest = VNDetectHumanHandPoseRequest()
    handRequest.maximumHandCount = 2
    
    try handler.perform([bodyRequest, handRequest])
    
    // Extract body pose
    guard let bodyObservation = bodyRequest.results?.first else {
        return PoseResult(success: false, confidence: nil, bodyPoints: nil, bodyVisibility: nil,
                         leftHandPoints: nil, rightHandPoints: nil, error: "No body detected")
    }
    
    var bodyPoints: [String: [Double]] = [:]
    var bodyVisibility: [String: Bool] = [:]
    
    let jointNames: [(VNHumanBodyPoseObservation.JointName, String)] = [
        (.nose, "nose"), (.neck, "neck"),
        (.leftShoulder, "left_shoulder"), (.rightShoulder, "right_shoulder"),
        (.leftElbow, "left_elbow"), (.rightElbow, "right_elbow"),
        (.leftWrist, "left_wrist"), (.rightWrist, "right_wrist"),
        (.leftHip, "left_hip"), (.rightHip, "right_hip"),
        (.leftKnee, "left_knee"), (.rightKnee, "right_knee"),
        (.leftAnkle, "left_ankle"), (.rightAnkle, "right_ankle"),
        (.leftEye, "left_eye"), (.rightEye, "right_eye"),
        (.leftEar, "left_ear"), (.rightEar, "right_ear"),
        (.root, "root")
    ]
    
    for (jointName, key) in jointNames {
        if let point = try? bodyObservation.recognizedPoint(jointName) {
            let isVisible = point.confidence > 0.3
            bodyVisibility[key] = isVisible
            if isVisible {
                bodyPoints[key] = [Double(point.location.x), Double(point.location.y)]
            }
        } else {
            bodyVisibility[key] = false
        }
    }
    
    // Extract hand poses
    var leftHandPoints: [String: [Double]]? = nil
    var rightHandPoints: [String: [Double]]? = nil
    
    for handObservation in handRequest.results ?? [] {
        let handPoints = try extractHandPoints(from: handObservation)
        if handObservation.chirality == .left {
            leftHandPoints = handPoints
        } else {
            rightHandPoints = handPoints
        }
    }
    
    return PoseResult(
        success: true,
        confidence: Double(bodyObservation.confidence),
        bodyPoints: bodyPoints,
        bodyVisibility: bodyVisibility,
        leftHandPoints: leftHandPoints,
        rightHandPoints: rightHandPoints,
        error: nil
    )
}

func extractHandPoints(from observation: VNHumanHandPoseObservation) throws -> [String: [Double]] {
    var points: [String: [Double]] = [:]
    
    let jointNames: [(VNHumanHandPoseObservation.JointName, String)] = [
        (.wrist, "wrist"),
        (.thumbCMC, "thumb_cmc"), (.thumbMP, "thumb_mp"), (.thumbIP, "thumb_ip"), (.thumbTip, "thumb_tip"),
        (.indexMCP, "index_mcp"), (.indexPIP, "index_pip"), (.indexDIP, "index_dip"), (.indexTip, "index_tip"),
        (.middleMCP, "middle_mcp"), (.middlePIP, "middle_pip"), (.middleDIP, "middle_dip"), (.middleTip, "middle_tip"),
        (.ringMCP, "ring_mcp"), (.ringPIP, "ring_pip"), (.ringDIP, "ring_dip"), (.ringTip, "ring_tip"),
        (.littleMCP, "little_mcp"), (.littlePIP, "little_pip"), (.littleDIP, "little_dip"), (.littleTip, "little_tip")
    ]
    
    for (jointName, key) in jointNames {
        if let point = try? observation.recognizedPoint(jointName), point.confidence > 0.3 {
            points[key] = [Double(point.location.x), Double(point.location.y)]
        }
    }
    
    return points
}
```

---

## Frontend Pages

### 1. Scrape Page

```tsx
// frontend/src/pages/ScrapePage.tsx

interface ScrapePageState {
    selectedPose: string;
    queries: string[];
    source: 'unsplash' | 'pexels';
    imagesPerQuery: number;
    isRunning: boolean;
    progress: number;
    total: number;
    imagesSaved: number;
}

// UI Elements:
// - Dropdown to select pose (from POSE_CLASSES constant)
// - Textarea for search queries (one per line, pre-populated with suggestions)
// - Source selector (Unsplash / Pexels)
// - Number input for images per query (default: 30)
// - Start Scraping button
// - Progress bar with stats while running
// - Log output showing scraped images
```

**Suggested Queries** (pre-populate based on pose):

```typescript
const SUGGESTED_QUERIES: Record<string, string[]> = {
    arms_crossed: [
        "arms crossed body language",
        "defensive posture standing",
        "arms folded person",
        "crossed arms confident"
    ],
    hands_in_pockets_lap: [
        "hands in pockets standing",
        "hands in pockets casual",
        "sitting hands in lap",
        "relaxed hands lap sitting"
    ],
    hands_behind_back: [
        "hands behind back standing",
        "at ease military pose",
        "hands clasped behind back",
        "formal standing pose"
    ],
    self_touch_face: [
        "hand on chin thinking",
        "touching face nervous",
        "chin rest hand",
        "hand on cheek thinking"
    ],
    self_touch_neck: [
        "touching neck stress",
        "hand on neck body language",
        "neck rub nervous",
        "hand throat gesture"
    ],
    arm_gripping: [
        "self hug pose",
        "holding arm nervous",
        "arm grab body language",
        "gripping upper arm"
    ],
    slouching: [
        "bad posture standing",
        "slouching person",
        "hunched shoulders posture",
        "poor posture standing"
    ],
    head_down: [
        "looking down shy",
        "head down posture",
        "avoiding eye contact",
        "head bowed standing"
    ],
    open_posture: [
        "confident speaker TED talk",
        "open body language presenter",
        "confident standing pose",
        "welcoming gesture speaker"
    ],
    steeple: [
        "steeple hands gesture",
        "fingertips together confident",
        "hand steeple business",
        "steepling fingers"
    ],
    open_palms: [
        "open palms speaking",
        "palms out gesture honest",
        "showing palms gesture",
        "open hands presenter"
    ],
    referring_to_item: [
        "pointing at screen presenter",
        "gesturing to slide presentation",
        "showing chart speaker",
        "indicating whiteboard"
    ],
    pointing: [
        "pointing finger speaker",
        "index finger pointing",
        "pointing gesture presentation",
        "finger point direction"
    ],
    fist: [
        "raised fist speech",
        "fist pump speaker",
        "clenched fist gesture",
        "fist emphasis speaker"
    ],
    neutral: [
        "person standing relaxed",
        "waiting in line people",
        "idle standing person",
        "casual standing pose"
    ]
};
```

### 2. Process Page

```tsx
// frontend/src/pages/ProcessPage.tsx

interface ProcessPageState {
    pendingCount: number;
    isRunning: boolean;
    progress: number;
    total: number;
    successful: number;
    failed: number;
}

// UI Elements:
// - Stats showing pending images by pose
// - "Process All" button
// - Per-pose process buttons
// - Progress bar while running
// - Results summary (successful / failed counts)
```

### 3. Label Page (Main Focus)

```tsx
// frontend/src/pages/LabelPage.tsx

interface LabelPageState {
    currentImage: Image | null;
    expectedPose: string;
    poseData: PoseData | null;
    filterPose: string | null;  // Filter to specific pose or show all
    progress: {
        labeled: number;
        total: number;
    };
    history: number[];  // Image IDs for undo
}

// UI Layout:
// ┌─────────────────────────────────────────────────────────────────────────┐
// │  [Sidebar: Pose Filter]  │  [Main Content]                              │
// │                          │                                              │
// │  ○ All poses             │  ┌─────────────────────────────────────┐    │
// │  ● arms_crossed (45)     │  │                                     │    │
// │  ○ hands_in_pockets (32) │  │     [Image with Skeleton Overlay]   │    │
// │  ○ steeple (28)          │  │                                     │    │
// │  ...                     │  └─────────────────────────────────────┘    │
// │                          │                                              │
// │                          │  Expected: arms_crossed                      │
// │                          │                                              │
// │                          │  [✓ Correct (Y)]  [✗ Skip (N)]              │
// │                          │                                              │
// │                          │  Or select correct label:                   │
// │                          │  [arms_crossed] [hands_in_pockets] [...]    │
// │                          │                                              │
// │                          │  ────────────────────────────────────────   │
// │                          │  Progress: 45/156  ████████░░░░░░░░         │
// │                          │                                              │
// │                          │  Keyboard: Y=Confirm N=Skip U=Undo 1-9=Pick │
// └─────────────────────────────────────────────────────────────────────────┘
```

**Keyboard Shortcuts:**

```typescript
const KEYBOARD_SHORTCUTS = {
    'y': 'confirm',           // Confirm expected pose is correct
    'n': 'skip',              // Skip this image
    'u': 'undo',              // Undo last action
    '1': 'arms_crossed',
    '2': 'hands_in_pockets_lap',
    '3': 'hands_behind_back',
    '4': 'self_touch_face',
    '5': 'self_touch_neck',
    '6': 'arm_gripping',
    '7': 'slouching',
    '8': 'head_down',
    '9': 'open_posture',
    '0': 'steeple',
    '-': 'open_palms',
    '=': 'referring_to_item',
    'p': 'pointing',
    'f': 'fist',
    'x': 'neutral'
};
```

### 4. Export Page

```tsx
// frontend/src/pages/ExportPage.tsx

interface ExportPageState {
    stats: {
        totalSamples: number;
        byPose: Record<string, number>;
    };
    warnings: Warning[];
    exportOptions: {
        filename: string;
        minConfidence: number;
        includeHandPoints: boolean;
    };
    isExporting: boolean;
}

// UI Elements:
// - Summary table showing samples per pose
// - Warnings for poses with too few samples (< 80)
// - Export options (filename, confidence threshold)
// - Export button
// - Download link after export
```

---

## Skeleton Overlay Component

```tsx
// frontend/src/components/SkeletonOverlay.tsx

interface SkeletonOverlayProps {
    imageUrl: string;
    bodyPoints: Record<string, [number, number]>;
    leftHandPoints?: Record<string, [number, number]>;
    rightHandPoints?: Record<string, [number, number]>;
    width: number;
    height: number;
}

// Draw on canvas:
// 1. Body skeleton (lines connecting joints)
// 2. Joint points (circles)
// 3. Hand skeletons if present

const BODY_CONNECTIONS = [
    ['nose', 'neck'],
    ['neck', 'left_shoulder'], ['neck', 'right_shoulder'],
    ['left_shoulder', 'left_elbow'], ['left_elbow', 'left_wrist'],
    ['right_shoulder', 'right_elbow'], ['right_elbow', 'right_wrist'],
    ['neck', 'root'],
    ['root', 'left_hip'], ['root', 'right_hip'],
    ['left_hip', 'left_knee'], ['left_knee', 'left_ankle'],
    ['right_hip', 'right_knee'], ['right_knee', 'right_ankle']
];

const HAND_CONNECTIONS = [
    ['wrist', 'thumb_cmc'], ['thumb_cmc', 'thumb_mp'], ['thumb_mp', 'thumb_ip'], ['thumb_ip', 'thumb_tip'],
    ['wrist', 'index_mcp'], ['index_mcp', 'index_pip'], ['index_pip', 'index_dip'], ['index_dip', 'index_tip'],
    ['wrist', 'middle_mcp'], ['middle_mcp', 'middle_pip'], ['middle_pip', 'middle_dip'], ['middle_dip', 'middle_tip'],
    ['wrist', 'ring_mcp'], ['ring_mcp', 'ring_pip'], ['ring_pip', 'ring_dip'], ['ring_dip', 'ring_tip'],
    ['wrist', 'little_mcp'], ['little_mcp', 'little_pip'], ['little_pip', 'little_dip'], ['little_dip', 'little_tip']
];

// Colors:
// - Body lines: #00FF00 (green)
// - Body joints: #00FF00 (green circles)
// - Left hand: #FF6B6B (red)
// - Right hand: #4ECDC4 (teal)
```

---

## Scraping Implementation

### Unsplash Scraper

```python
# backend/app/services/scraper.py

import httpx
import asyncio
from pathlib import Path
from urllib.parse import urljoin
import re

class UnsplashScraper:
    BASE_URL = "https://unsplash.com"
    
    async def search(self, query: str, max_images: int = 30) -> list[str]:
        """Search Unsplash and return image URLs."""
        
        search_url = f"{self.BASE_URL}/s/photos/{query.replace(' ', '-')}"
        
        async with httpx.AsyncClient() as client:
            response = await client.get(search_url, headers={
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"
            })
            
            # Parse image URLs from response
            # Unsplash uses data attributes with image URLs
            pattern = r'https://images\.unsplash\.com/photo-[^"?]+\?[^"]*w=\d+'
            matches = re.findall(pattern, response.text)
            
            # Get unique URLs, limit size for reasonable download
            unique_urls = list(set(matches))[:max_images]
            
            # Modify URLs to get consistent size (640px width)
            return [self._resize_url(url, width=640) for url in unique_urls]
    
    def _resize_url(self, url: str, width: int) -> str:
        """Modify Unsplash URL to get specific size."""
        base = url.split('?')[0]
        return f"{base}?w={width}&q=80"
    
    async def download(self, url: str, save_path: Path) -> bool:
        """Download image from URL."""
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(url)
                if response.status_code == 200:
                    save_path.write_bytes(response.content)
                    return True
        except Exception as e:
            print(f"Download failed: {e}")
        return False


class PexelsScraper:
    BASE_URL = "https://www.pexels.com"
    
    async def search(self, query: str, max_images: int = 30) -> list[str]:
        """Search Pexels and return image URLs."""
        
        search_url = f"{self.BASE_URL}/search/{query.replace(' ', '%20')}/"
        
        async with httpx.AsyncClient() as client:
            response = await client.get(search_url, headers={
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"
            })
            
            # Parse image URLs from response
            pattern = r'https://images\.pexels\.com/photos/\d+/[^"?]+\?[^"]*'
            matches = re.findall(pattern, response.text)
            
            unique_urls = list(set(matches))[:max_images]
            
            # Get medium size versions
            return [self._resize_url(url) for url in unique_urls]
    
    def _resize_url(self, url: str) -> str:
        """Get medium size from Pexels."""
        base = url.split('?')[0]
        return f"{base}?auto=compress&cs=tinysrgb&w=640"
    
    async def download(self, url: str, save_path: Path) -> bool:
        """Download image from URL."""
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(url)
                if response.status_code == 200:
                    save_path.write_bytes(response.content)
                    return True
        except Exception as e:
            print(f"Download failed: {e}")
        return False
```

---

## CSV Export Format

```csv
label,confidence,body_nose_x,body_nose_y,body_neck_x,body_neck_y,body_left_shoulder_x,body_left_shoulder_y,body_right_shoulder_x,body_right_shoulder_y,body_left_elbow_x,body_left_elbow_y,body_right_elbow_x,body_right_elbow_y,body_left_wrist_x,body_left_wrist_y,body_right_wrist_x,body_right_wrist_y,body_left_hip_x,body_left_hip_y,body_right_hip_x,body_right_hip_y,body_left_knee_x,body_left_knee_y,body_right_knee_x,body_right_knee_y,body_left_ankle_x,body_left_ankle_y,body_right_ankle_x,body_right_ankle_y,body_left_eye_x,body_left_eye_y,body_right_eye_x,body_right_eye_y,body_left_ear_x,body_left_ear_y,body_right_ear_x,body_right_ear_y,body_root_x,body_root_y,left_hand_wrist_x,left_hand_wrist_y,left_hand_thumb_cmc_x,left_hand_thumb_cmc_y,...,right_hand_little_tip_x,right_hand_little_tip_y
arms_crossed,0.87,0.52,0.12,0.51,0.18,0.42,0.22,0.60,0.22,0.35,0.38,0.67,0.38,0.58,0.35,0.44,0.35,...
```

**Column order:**
1. `label` - Pose class name
2. `confidence` - Vision confidence score
3. Body points (19 joints × 2 coordinates = 38 columns)
4. Left hand points (21 joints × 2 coordinates = 42 columns, or empty if not detected)
5. Right hand points (21 joints × 2 coordinates = 42 columns, or empty if not detected)

**Total: 1 + 1 + 38 + 42 + 42 = 124 columns**

---

## Setup and Running

### Initial Setup

```bash
#!/bin/bash
# scripts/setup.sh

# Create directories
mkdir -p data/images data/exports

# Backend setup
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Build Swift CLI
cd ../vision-cli
swift build -c release

# Frontend setup
cd ../frontend
npm install

echo "Setup complete!"
```

### Start Script

```bash
#!/bin/bash
# scripts/start.sh

# Start backend (in background)
cd backend
source venv/bin/activate
uvicorn app.main:app --reload --port 8000 &
BACKEND_PID=$!

# Start frontend
cd ../frontend
npm run dev &
FRONTEND_PID=$!

echo "Backend running on http://localhost:8000"
echo "Frontend running on http://localhost:3000"
echo ""
echo "Press Ctrl+C to stop"

# Wait for Ctrl+C
trap "kill $BACKEND_PID $FRONTEND_PID" EXIT
wait
```

### Requirements

```
# backend/requirements.txt
fastapi>=0.100.0
uvicorn>=0.23.0
httpx>=0.24.0
aiosqlite>=0.19.0
python-multipart>=0.0.6
pydantic>=2.0.0
```

```json
// frontend/package.json (partial)
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.14.0",
    "axios": "^1.4.0"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@vitejs/plugin-react": "^4.0.0",
    "tailwindcss": "^3.3.0",
    "typescript": "^5.1.0",
    "vite": "^4.4.0"
  }
}
```

---

## Summary

| Component | Purpose |
|-----------|---------|
| **Backend (FastAPI)** | API for scraping, processing, labeling, export |
| **Vision CLI (Swift)** | Extract pose coordinates from images using Apple Vision |
| **Frontend (React)** | Web UI for all workflows |
| **SQLite Database** | Store images, pose data, labels |

**User Workflow:**
1. Open `localhost:3000`
2. Go to Scrape page → Select pose, enter queries, scrape images
3. Go to Process page → Run Vision CLI on all images
4. Go to Label page → Quickly verify/label each image (Y/N/relabel)
5. Go to Export page → Export CSV for Create ML training

**Time Estimate:**
- Scraping 1,500 images: ~30 minutes (automated)
- Processing through Vision: ~20 minutes (automated)
- Labeling: ~30-45 minutes (manual, but fast with keyboard shortcuts)
- Training model: ~5 minutes (in Create ML)