# Field Service Job Navigation App

## Project overview
A Flutter prototype for a simulated field-service workflow. It loads 24 synthetic job records, displays each job's five required fields, and supports a guarded completion flow.

## Requirements covered
- Job List, Job Detail, and Job Completion screens.
- Five fields: `job_id`, `service`, `slot`, `status`, `technician`.
- Safe route argument validation and missing/unknown-job error states.
- Missing or blank values are displayed as `⚠ Missing`, not silently replaced.
- Only `open` and `pending` jobs can be completed. Completion changes the status to `closed`.
- A completion result is returned to the detail screen and shared app state is updated.
- Test Tools provides fixtures for empty list, missing fields, missing/bad arguments, unknown IDs, and reset.

## Run
1. Open https://dartpad.dev/ on a device/browser.
2. Start a Flutter snippet.
3. Paste the complete contents of `main.dart`.
4. Tap **Run**.
5. The app should start on the Job List screen.

No external packages are required. The code uses Dart 3 language features.

## Navigation
See [`navigation-map.md`](navigation-map.md).

## Data and reproducibility
- The source dataset is `mock-input.json`, containing 24 synthetic records (`JOB-0001` through `JOB-0024`).
- Starting status counts: 8 open, 9 pending, 7 closed.
- `data-dictionary.csv`, `practice-data.csv`, and `validation-template.csv` were received empty in the supplied workspace. Their contents were not reconstructed or invented.
- Since DartPad does not conveniently bundle project assets, the supplied JSON records are embedded in `main.dart` as a JSON string. The embedded records are intended to preserve the supplied values.
- `TEST-MISSING` is a temporary test fixture created by Test Tools; it is not one of the original 24 dataset records.
- State changes are in-memory only. Restarting the app reloads the original synthetic dataset.

## Validation status
See [`validation-log.csv`](validation-log.csv). The normal completion flow and closed-job safeguard have been reported as tested in DartPad. Other negative/edge cases remain marked **Not run** until directly observed. Do not change these statuses without executing the tests.

## Known limitations
- No database or persistent storage is connected.
- The app is a navigation and state-management prototype, not a production field-service platform.
- Validation screenshots should be added to the submission separately if the evaluator requires visual evidence.
