# NEXUS-OS | Hospital Patient Scheduling Edition

Educational operating-systems simulation, not a clinical decision system. No server, database, API key or internet is required. Based on the supplied v0.3 engines.

## Windows quick start
1. Extract the entire archive, keeping `nexus-os/` intact.
2. Double-click `dashboard/index.html`. Choose **LIVE DEMO / JS** for editable simulation; a bundled Bash snapshot is available as LOCAL mode.
3. For fresh local results, double-click `run.bat` with Git Bash installed, or open Git Bash in the project folder and run `bash nexus.sh --all --export`. Open/reload the dashboard. WSL may also run the shell from the project directory.

```bash
bash nexus.sh --algo rr --quantum 4 --csv data/patients.csv --export
bash nexus.sh --all --doctors 5 --export
bash nexus.sh --resources
bash nexus.sh --monitor
bash nexus.sh --compare
```

Configure `config/nexus.conf`; patient CSV is a simple eight-column format, without quoted commas, double quotes or backslashes. All simulated times are integer minutes. Local snapshots are read-only in the browser; editing switches to Demo. Export the edited CSV and rerun Bash to persist it. Browser edits are in memory until exported.

## GitHub Pages / Netlify
Upload the **contents** of `nexus-os` to a repository. Enable GitHub Pages from the main branch/root. Open `https://YOUR-USERNAME.github.io/YOUR-REPOSITORY/dashboard/`. For Netlify, deploy the whole directory as static files (no build command), then visit `/dashboard/`. Do not publish real patient data. To make Demo the default online, omit `output/data.js` from the published copy.

## Verification
`bash -n` for shell files; `bash tests/compare.sh` with optional Node.js on a developer machine (not required for normal usage). See `docs/TEST_RESULTS.txt` and `docs/IMPLEMENTATION_STATUS.md` for tested coverage and gaps.

## Screenshots
`docs/dashboard-preview.png` shows the dashboard rendered in headless Chromium with local assets inlined for the test environment. Actual deployment uses separate local scripts.
