# Phase 1 - Camera + Pose Detection

## Goals

- Show a live front-camera feed in the Practice view.
- Run Vision body/hand pose detection on a subset of frames.
- Render a real-time skeleton overlay on top of the camera feed.
- Keep performance stable and UX responsive on device.

---

## Prerequisites / Setup

- Xcode project created with SwiftUI + SwiftData.
- iOS deployment target set to 17.0+.
- Privacy keys in `Info.plist`:
  - `Privacy - Camera Usage Description`
  - `Privacy - Microphone Usage Description`
  - `Privacy - Speech Recognition Usage Description`
- Real device connected (simulator is not sufficient for camera).

---

## Tasks (Phase 1)

1) [x] **Camera permission flow**
   - Ask for camera access before starting a session.
   - Show clear UI states for allowed/denied/restricted.
   - Surface "Open Settings" action when denied.
   - Persist permission state so the UI can reflect it immediately.
   - Use `AVCaptureDevice.authorizationStatus(for: .video)` for the initial state.
   - UI sketch:
     - NotDetermined: short explainer + "Enable Camera" CTA.
     - Authorized: live preview and "Start Session" button.
     - Denied/Restricted: blocking card + "Open Settings" CTA.
   - State transitions:
     - NotDetermined -> request access -> Authorized or Denied.
     - Denied -> Open Settings -> user returns -> re-check status.
   - Implementation notes:
     - Call `AVCaptureDevice.requestAccess(for: .video)` on user action.
     - Use `UIApplication.openSettingsURLString` for the Settings button.
   - One-line intent: Ensure the app only starts capture when the user has granted camera access.

2) [x] **CameraService (AVFoundation)**
   - Configure `AVCaptureSession` with front camera input.
   - Add `AVCaptureVideoDataOutput` with a dedicated queue.
   - Set `alwaysDiscardsLateVideoFrames = true` to prevent backlog.
   - Set output video settings for a consistent pixel format (e.g., 32BGRA).
   - Handle `AVCaptureSession` start/stop on a non-main queue.
   - Emit frames via a single callback (or Combine publisher).
   - Expose `start()`/`stop()` and a frame callback.
   - Implementation notes:
     - Use `beginConfiguration()` / `commitConfiguration()` to set inputs/outputs.
     - Choose `.high` preset or lower if performance is tight.
     - Update `AVCaptureConnection.videoOrientation` to `.portrait`.
     - Emit frames from `AVCaptureVideoDataOutputSampleBufferDelegate`.
   - Failure handling:
     - Surface missing camera or session setup errors to the UI.
     - Ensure `stop()` releases resources and stops the capture queue cleanly.
   - One-line intent: Provide a stable video frame stream for downstream processing.

3) [x] **SwiftUI camera preview**
   - Build a `UIViewRepresentable` wrapper for `AVCaptureVideoPreviewLayer`.
   - Ensure aspect fill and device rotation handling.
   - Keep the preview layer in sync with the session state.
   - Avoid extra layout work by updating the layer frame in `layoutSubviews`.
   - Implementation notes:
     - Create a `PreviewView: UIView` that returns `AVCaptureVideoPreviewLayer` as its layer.
     - Set `videoGravity = .resizeAspectFill`.
     - Bind session updates in `updateUIView`.
   - One-line intent: Display the live camera feed inside SwiftUI.

4) [x] **PoseDetectionService (Vision)**
   - Initialize `VNDetectHumanBodyPoseRequest` and `VNDetectHumanHandPoseRequest`.
   - Run requests on a background queue and publish results on main.
   - Add frame throttling (e.g., process every 2nd or 3rd frame).
   - Use a serial queue to keep pose results ordered.
   - Guard against nil or invalid pixel buffers.
   - Track confidence thresholds to filter noisy points.
   - Implementation notes:
     - Use `VNImageRequestHandler` with correct orientation (`.upMirrored` for front camera).
     - Consider alternating body/hand requests per frame to reduce CPU.
     - Track last processed timestamp for throttling.
   - One-line intent: Convert camera frames into body/hand pose data efficiently.

5) [x] **Body pose extraction**
   - Map `VNHumanBodyPoseObservation` joints to app `BodyPose` model.
   - Normalize points into a consistent coordinate space.
   - Flip Y coordinates to match SwiftUI coordinate system.
   - Drop low-confidence joints (e.g., < 0.3).
   - Maintain a stable joint ordering for overlay drawing.
   - Implementation notes:
     - Vision points are normalized in a 0..1 space (origin bottom-left).
     - For front camera, also apply horizontal mirroring if needed.
     - Keep a per-joint confidence map for debugging or filtering.
   - One-line intent: Convert Vision joint data into reusable app models.

6) [x] **Hand pose extraction**
   - Map `VNHumanHandPoseObservation` joints to app `HandPose` model.
   - Track left/right hand separately (chirality).
   - Handle single-hand frames gracefully without clearing the other hand.
   - Apply confidence thresholds to each joint.
   - Implementation notes:
     - Use `observation.chirality` to route points to left/right.
     - Keep last-known pose for a short window to avoid flicker.
   - One-line intent: Capture hand joint data for gesture analysis.

7) [x] **Skeleton overlay rendering**
   - Implement a `SkeletonOverlay` SwiftUI view.
   - Draw joints and bones using normalized coordinates.
   - Define a joint graph (bone pairs) for consistent rendering.
   - Render body and hands in different colors or line weights.
   - Ensure overlay scales with camera preview size.
   - Rendering notes:
     - Use `Canvas` or `Path` to draw lines and circles.
     - Convert normalized points to view coordinates via size.
     - Optional: hide joints with low confidence.
   - One-line intent: Visualize detected poses over the camera feed.

8) [x] **PracticeView wiring**
   - Connect CameraService -> PoseDetectionService -> SkeletonOverlay.
   - Toggle overlay on/off for debugging.
   - Show permission gating UI before the live camera starts.
   - Provide a simple "Start Session" / "Stop Session" control.
   - State flow:
     - On appear, read permission state and render appropriate UI.
     - On start, start camera and pose services.
     - On stop or disappear, stop services and clear overlays.
   - One-line intent: Compose all Phase 1 components into a working UI.

9) [x] **Basic performance safeguards**
   - Drop late video frames and keep processing serial.
   - Pause capture when the app is backgrounded.
   - Throttle Vision requests when device thermal state is elevated.
   - Avoid heavy SwiftUI updates per frame (e.g., only update if pose changed).
   - Implementation notes:
     - Observe `UIApplication.willResignActiveNotification` to stop capture.
     - Use `ProcessInfo.processInfo.thermalState` to scale down processing.
     - Limit UI updates to 30 fps or less.
   - One-line intent: Prevent lag, battery drain, and UI stalls.

10) [x] **Zoom controls**
    - Add a zoom slider to the Practice controls.
    - Clamp to device-supported zoom range.
    - Apply zoom through `AVCaptureDevice.videoZoomFactor`.
    - One-line intent: Let users frame themselves without leaving Phase 1.

11) [x] **Pose smoothing**
    - Smooth joints with a short moving-average buffer.
    - Persist missing hands for a few frames to reduce flicker.
    - One-line intent: Reduce jitter and make overlays feel stable.

---

## Exit Criteria

- Live camera feed displays on device.
- Skeleton overlay tracks body/hand joints in real time.
- No crashes when permissions are denied.
- Frame processing remains responsive (no stutter on A12+ device).
