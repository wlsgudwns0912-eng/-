# Project Context

## Product

`auto_ergonomics_assessment.html` is a browser-based ergonomics assessment tool for work posture photos. It combines:

- Pose estimation overlays for joint points and angle labels.
- OWAS posture code and Action Category output.
- Snook Table style recommended load comparison.
- Manual correction when automatic pose estimation is uncertain.

The target user is likely a student, instructor, or evaluator working from Korean ergonomics training material. The interface should stay direct and task-focused.

## Current App Shape

- Single HTML file with embedded CSS and JavaScript.
- Runtime dependencies are loaded from CDNs:
  - TensorFlow.js
  - `@tensorflow-models/pose-detection`
  - Lucide icons
- Local demo images are in `input_images/`.
- Reference/sample pages are in `samples/`.
- The app should continue to work by opening the HTML file directly.

## Domain Notes

OWAS output should remain explainable as:

- Back posture
- Arm posture
- Leg posture
- Load category
- Action Category / AC

Snook output should remain explainable as:

- Task type
- Gender/population setting if present
- Frequency/distance/height settings if present
- Recommended weight
- Actual load comparison ratio
- Risk/result label

REBA and RULA output should remain explainable as:

- REBA A group / B group / final score / risk level
- RULA A group / B group / grand score / action level
- Which posture or load controls were auto-recommended from image angles and which remain manual defaults

2026-05-17 update: OWAS auto-recommendation now maps each posture code closer to the PDF definitions: back code separates 20-degree bending from side/twist cues, arm code uses elbow/wrist height relative to the shoulder, leg code considers ankle/knee asymmetry for one-leg support and stepping, and load code follows the actual load input. Snook lift/lower baseline values were adjusted to the PDF table's 34 cm body distance, 51 cm vertical distance, 50% population rows, with remaining table variables applied as explicit input factors.

2026-06-01 update: repeated analysis stability is handled in-browser rather than by retraining MoveNet. The app fingerprints each uploaded image, averages three pose-estimation passes on first analysis, then stores normalized keypoints, calculated angles, manual angle corrections, and assessment input overrides in localStorage. Re-uploading the same image reuses the saved analysis so displayed angles remain identical for that image unless the user clears browser storage or changes the manual correction.

2026-06-23 update: REBA and RULA were added to the primary HTML app alongside OWAS and Snook Table. The implementation follows the worksheet structure from the local ergonomics teaching material: REBA combines trunk/neck/leg A group with upper-arm/lower-arm/wrist B group plus load, coupling, and activity modifiers; RULA combines upper-limb A group with neck/trunk/leg B group plus muscle-use and force modifiers. Pose-derived angles auto-fill trunk, neck, upper arm, lower arm, knee/leg support, and load-related defaults; wrist, coupling, and activity/muscle-use remain editable defaults because the current single-photo pose model does not reliably infer them.

2026-06-24 update: REBA and RULA now display final Level/Action Level decision tables in the app and exported report, using the standard score ranges shown in the scanned worksheet style: REBA 1, 2-3, 4-7, 8-10, 11-15 mapped to Level 0-4; RULA 1-2, 3-4, 5-6, 7 mapped to Action Level 1-4. Manual edits now clear previously displayed automatic angle values, dragged joint-point edits are treated as manual measurements, and joint points can be locked after review. OWAS leg-code recommendation was broadened to consider bilateral foot height, knee-height asymmetry, stride width, support imbalance, kneeling, squatting, and walking cues rather than knee flexion alone. The app also includes a Korean 11-item musculoskeletal burden work checklist for reporting context.

If a future agent changes domain thresholds, table values, or formulas, it must add a short note here describing the source and reason.

## Known Constraints

- Terminal output may show Korean paths or older Korean notes as mojibake. Browser rendering may still be correct.
- There is no package manager or build system in the repo.
- `git` is not currently available on PATH in this environment.
- Browser automation may require extra tooling that is not installed.

## Good Next Improvements

- Add Playwright or another browser smoke test only if a package manager is introduced deliberately.
- Split the HTML only when the app becomes too large to safely maintain as one file.
- Add a small JSON fixture for expected OWAS/Snook scenarios if formulas are expanded.
- Add keyboard-accessible manual point editing if the current canvas workflow becomes central.
