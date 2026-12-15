# Lecture Break Scheduler

Split a teaching session into balanced study blocks and fixed breaks.

![Sample run from Lecture Break Scheduler](docs/demo.webp)

## Run

Install PowerShell 7 or newer. Run these commands from the repository root.

```sh
pwsh -NoProfile -File app.ps1 sample.json
```

Replace `sample.json` with a JSON file following the same structure. The app prints a JSON report to standard output.

Use whole minutes and at least one block. Breaks occur between blocks. Extra study minutes are assigned to earlier blocks. The session must leave at least one minute per study block.

The report lists start and end minutes for each study block and each break. Zero-minute breaks are omitted.

## Verify

Run `python check.py` with Python 3.11 or newer after the build step when applicable. The check verifies the bundled scenario and confirms that an invalid input returns an error.
