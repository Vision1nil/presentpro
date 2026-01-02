# Data Collection + Create ML Training Steps

This is the step-by-step workflow for collecting gesture data and training the Core ML model.

---

## Part A: Collect Data on Device

1. Build and run the app on a real iPhone.
2. From Home, open **Data Collection**.
3. Tap **Start Session** and ensure the skeleton overlay is tracking.
4. Pick the gesture label you are performing.
5. Tap **Capture 10 Samples**.
   - Wait for the 3-second countdown.
   - Hold the gesture steady as 10 frames are captured.
6. If you make a mistake, tap **Undo Last Capture** to remove the last batch.
7. Repeat steps 4–6 until you hit your target count per label.
8. Tap **Export CSV** and share the file to your Mac (AirDrop / Files / iCloud).

Notes:
- You can mix angles, distances, and lighting for better robustness.
- Keep your full upper body visible when possible, but partial visibility is allowed.
- Current export uses upper body through the waist (hips + root included; knees/ankles excluded).

---

## Part B: Train in Create ML

1. Open **Create ML** on your Mac.
2. New Project → **Tabular Classifier**.
3. Import the exported CSV.
4. Set target column to `label`.
5. Train the model.
6. Check accuracy (target: 80%+).
7. Export the `.mlmodel` file.

---

## Part C: Integrate in Xcode

1. Add the `.mlmodel` file to `PresentPro/ML/`.
2. Build the app.
3. Test the model output on device.
