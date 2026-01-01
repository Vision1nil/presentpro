# PresentPro - Open Questions

1) Should the Practice view auto-start the camera once permission is granted, or require an explicit "Start Session" tap?
   - Answer: Explicit start session.
2) Should the skeleton overlay be enabled by default, or off until toggled?
   - Answer: Enabled by default.
3) Do you want to keep the default SwiftData `Item` model for now, or remove it?
   - Answer: Keep it for now.
4) Should the app open directly into Practice view, or include a simple Home view first?
   - Answer: Simple Home view first.
5) Do you want to lock orientation to portrait in Phase 1, or support rotation?
   - Answer: Portrait only for Phase 1.
6) Is the current permission UI copy OK, or do you want specific wording?
   - Answer: No specific copy needed for now.
7) Are you testing on a physical device (required for camera/Vision), or on simulator?
8) For zoom control, do you want a slider in the Practice controls or pinch-to-zoom on the preview?
9) For smoothing, do you prefer a simple moving average (stable) or a One Euro filter (more responsive)?
10) Does the crash happen when tapping "Start Practice" on the Home screen, or when tapping "Start Session" inside Practice?
11) Can you share the Xcode console crash log line(s) or termination reason?
12) Zoom range preference?
   - Answer: Fixed 0.5 - 3.0 range on all phones, start at middle.
13) Smoothing preference?
   - Answer: Use moving average for now.
