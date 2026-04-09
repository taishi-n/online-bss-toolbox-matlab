# Packaging

Create `OnlineBSStool.prj` from MATLAB's Toolbox Packaging UI and point it at
this repository root.

For scripted packaging in MATLAB R2024b or later, you can also run:

```matlab
addpath(fullfile(pwd, "packaging"));
buildToolboxRelease()
```

This generates `dist/OnlineBlindSourceSeparationToolbox.mltbx`.

## Recommended Toolbox Settings

- Repository name: `online-bss-toolbox-matlab`
- GitHub display name: `Online BSS Toolbox for MATLAB`
- Toolbox display name: `Online Blind Source Separation Toolbox`
- Namespace root: `+OnlineBSStool`
- Version: keep this aligned with the Git tag and GitHub Release version
- Summary: `Online blind source separation and source tracking toolbox for MATLAB`
- Author: repository maintainer information
- Toolbox image: add a square icon before the first public release
- Getting Started guide: `examples/gettingStarted.m`
- Suggested `.mltbx` filename: `OnlineBlindSourceSeparationToolbox.mltbx`

## Suggested Included Files

- `+OnlineBSStool`
- `examples`
- `tests`
- `docs`
- `README.md`
- `LICENSE`
- `CHANGELOG.md`

If you later add a `resources/` folder with icons or screenshots, include it
in the package as well.

## Apache 2.0 Distribution Note

If you publish the toolbox on MathWorks File Exchange and want to keep the
Apache 2.0 license, use the GitHub Releases integration route. Package the
toolbox as `.mltbx`, create a GitHub Release with the matching version, and
attach the `.mltbx` artifact to that release.

## Related Packaging Files

- `packaging/fileExchangeListingTemplate.md`
- `packaging/fileExchangeReleaseChecklist.md`

The actual `.prj` file is a MATLAB-managed project artifact and is best
generated from MATLAB to avoid schema mismatches across releases.
