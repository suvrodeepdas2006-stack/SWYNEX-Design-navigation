# Navigation Map

```mermaid
flowchart TD
    A["/jobs — Job List"] -->|"Tap job; pushNamed(job ID)"| B["/job-detail — Job Detail"]
    B -->|"Open job completion; pushNamed(job ID)"| C["/job-complete — Job Completion"]
    C -->|"Eligible: pop(updated Job)"| B
    C -->|"Cancel: pop()"| B
    B -->|"Back"| A
    B -.->|"Missing / unknown ID"| E["Error screen"]
    C -.->|"Missing / unknown ID"| E
    E -->|"Back to job list"| A
```

## Route and state contract
1. The Job List sends the selected `job_id` as a string route argument.
2. Route generation accepts the argument only when it is a `String`; invalid argument types are rejected.
3. Detail and Completion resolve the job from the shared `JobStore`.
4. Completion checks `Job.canComplete`. Only `open` and `pending` statuses are eligible.
5. A valid completion returns a new `Job` with status `closed` using `Navigator.pop(context, updatedJob)`.
6. The Detail screen checks that the returned value is a `Job`, updates the shared list, and the list reflects the new status.
7. Unknown IDs and missing route arguments show an error screen rather than crashing.
