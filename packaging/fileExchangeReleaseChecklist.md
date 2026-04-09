# File Exchange GitHub Release Checklist

Use this checklist when preparing a public File Exchange release of the
toolbox.

## Before Packaging

- Confirm the repository name is `online-bss-toolbox-matlab`
- Update `+OnlineBSStool/version.m`
- Update `CHANGELOG.md`
- Confirm `README.md` and `docs/fileExchangeDocumentation.md` reflect the
  current feature set
- Confirm the repository license is Apache 2.0
- Choose or generate a toolbox icon

## MATLAB Packaging

- Open MATLAB R2024b or later
- Create or update `OnlineBSStool.prj`
- Set the toolbox display name to `Online Blind Source Separation Toolbox`
- Set the toolbox version to match the intended release tag
- Set the Getting Started guide to `examples/gettingStarted.m`
- Reanalyze toolbox dependencies in the packaging UI
- Or run `addpath(fullfile(pwd, "packaging")); buildToolboxRelease()`
- Package the toolbox as `.mltbx`

## Validation

- Run `runtests("tests")`
- Run `help OnlineBSStool`
- Run `examples/gettingStarted.m`
- Run `examples/runSampleOnlineAuxIvaEvaluation.m`
- Confirm bundled sample data is present in the package

## GitHub Release

- Create a Git tag that matches the toolbox version
- Create a GitHub Release from that tag
- Use a release title such as `Online BSS Toolbox for MATLAB vX.Y.Z`
- Attach the generated `.mltbx` file to the release
- Prefer the artifact name `OnlineBlindSourceSeparationToolbox.mltbx`
- Use the summary and description from
  `packaging/fileExchangeListingTemplate.md`

## File Exchange Page

- Connect the File Exchange entry to the GitHub repository or GitHub Release
  workflow
- Confirm the title is `Online Blind Source Separation Toolbox`
- Add tags relevant to online BSS, IVA, and source tracking
- Add at least one screenshot or representative image
- Add citation instructions
- Verify the displayed version matches the GitHub Release and toolbox version
