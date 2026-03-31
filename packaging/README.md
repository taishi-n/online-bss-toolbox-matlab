# Packaging

Create `OnlineBSStool.prj` from MATLAB's Toolbox Packaging UI and point it at
this repository root.

Recommended project settings:

- Toolbox display name: `Online Blind Source Separation Toolbox`
- Namespace root: `+OnlineBSStool`
- Version: `0.1.0`
- Summary: online blind source separation algorithms for MATLAB
- Included folders:
  - `+OnlineBSStool`
  - `examples`
  - `tests`
  - `docs`
  - `resources`

The actual `.prj` file is a MATLAB-managed project artifact and is best
generated from MATLAB to avoid schema mismatches across releases.

