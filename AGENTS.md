# Repository Guidelines

## General Guidelines
- All responses must be written in Japanese.
- At the start of every Codex session, confirm the MATLAB binary path with the user before beginning the first substantive task.
- Even if the MATLAB path was provided in a previous turn or past session, confirm it again in each new session.
- Before running any MATLAB command, test, or packaging check, use the MATLAB path confirmed in the current session.

## Project Structure & Module Organization
- Place the public MATLAB package under `+OnlineBSStool/`.
- Put algorithm implementations in `+OnlineBSStool/+algorithms/`, transforms in `+OnlineBSStool/+transforms/`, postprocessing in `+OnlineBSStool/+postprocessing/`, and metrics in `+OnlineBSStool/+metrics/`.
- Put examples in `examples/`, tests in `tests/`, supporting documentation in `docs/`, and packaging-related notes in `packaging/`.

## Build, Test, and Development Commands
- When using MATLAB, always use the binary path confirmed with the user in the current session.
- Standard test command:
  - `<MATLAB_BIN> -batch "addpath(genpath(pwd)); results = runtests('tests'); disp(table(results));"`
- Example sanity check:
  - `<MATLAB_BIN> -batch "addpath(genpath(pwd)); help OnlineBSStool"`

## Coding Style & Naming Conventions
- Use standard MATLAB 4-space indentation.
- Use `lowerCamelCase` for function and variable names, and `UpperCamelCase` for class names.
- Add help comments to public APIs and clearly document signal shape conventions.
- Use `numSamples x numChannels` for time-domain signals and `numFrequencyBins x numFrames x numChannels` for time-frequency-domain signals consistently.

## Testing Guidelines
- After making changes, run `tests/` in MATLAB whenever possible to verify them.
- Before any validation that requires MATLAB, make sure the MATLAB binary path has already been confirmed in the current session.
- When adding tests, use `matlab.unittest.TestCase` and name files as `Test<Feature>.m`.

## Commit & Change Safety
- Do not revert the user's existing changes without permission.
- Ask for confirmation before taking destructive actions or overwriting user changes.
