# Online BSS Toolbox for MATLAB

`OnlineBSStool` is the MATLAB package namespace for Online BSS Toolbox for
MATLAB. The toolbox targets research and experimentation with online blind
source separation in the time-frequency domain. The initial implementation
focuses on a working online AuxIVA pipeline with modular transforms,
postprocessing, metrics, examples, and unit tests.

## Naming

- GitHub repository name: `online-bss-toolbox-matlab`
- GitHub / README display name: `Online BSS Toolbox for MATLAB`
- File Exchange title: `Online Blind Source Separation Toolbox`
- MATLAB toolbox display name: `Online Blind Source Separation Toolbox`
- MATLAB package namespace: `OnlineBSStool`

## Overview

The toolbox is designed around a package namespace, class-based separators,
and a thin functional API. The core data shape conventions are:

- Time-domain signals: `numSamples x numChannels`
- Time-frequency signals: `numFrequencyBins x numFrames x numChannels`
- Separated time-domain signals: `numSamples x numSources`

The current implementation targets the determined case where the number of
sources equals the number of channels.

The toolbox is intended for the following workflow:

1. Load or generate a multichannel mixture.
2. Convert it to the time-frequency domain with the built-in STFT or let a
   separator do it internally.
3. Run an online or batch separator.
4. Apply projection-back scaling and reconstruct time-domain signals.
5. Evaluate the output with metrics such as SI-SDR and inspect the result
   with example scripts.

## Features

- Online AuxIVA separator with recursive covariance updates
- Online ISS-IVA separator with ISS1 spatial updates
- Online source tracking separator with strategy-based separation/tracking updates
- Batch AuxIVA baseline with the same STFT front-end
- Strategy-based source-model and spatial-update injection
- High-level entry points:
  - `OnlineBSStool.runOnlineAuxIva`
  - `OnlineBSStool.runAuxIva`
  - `OnlineBSStool.separateSources`
- Modular STFT/ISTFT transforms
- Projection back postprocessing
- SI-SDR metric
- `matlab.unittest`-based tests

## Supported Workflows

- High-level functional API for users who want one-line separation calls
- Class-based API for users who want to reuse separator instances
- Strategy injection for source model and spatial update rules
- Online tracking mode for target-focused adaptation after an initial
  separation phase

## Installation

1. Clone or unpack this repository.
2. Add the repository root to the MATLAB path.
3. Confirm the package is visible:

```matlab
addpath(genpath("/path/to/OnlineBSStool"));
help OnlineBSStool
```

For toolbox packaging, create the final `.mltbx` project in MATLAB and point
the toolbox root to this repository. If you plan to publish the toolbox on
MathWorks File Exchange while keeping the Apache 2.0 license, use the
GitHub Releases integration route rather than direct file upload.

## Quick Start

```matlab
sampleRate = 16000;
timeAxis = (0:sampleRate * 2 - 1).' / sampleRate;

source1 = sin(2 * pi * 440 * timeAxis);
source2 = sin(2 * pi * 660 * timeAxis);
mixture = [source1, source2] * [1.0, 0.35; 0.45, 1.0].';

[y, info] = OnlineBSStool.runOnlineAuxIva(mixture, ...
    "NumSources", 2, ...
    "WindowLength", 512, ...
    "HopLength", 128, ...
    "FftLength", 512, ...
    "SourceModel", "gauss", ...
    "SpatialUpdate", "ip1", ...
    "SampleRate", sampleRate);
```

The returned `info` structure contains runtime metadata such as:

- selected algorithm
- number of frames and frequency bins
- convergence history
- active source-model and spatial-update strategies

## Typical Usage

Use the functional API when you want a short script:

```matlab
[y, info] = OnlineBSStool.separateSources(mixture, "onlineAuxIva", ...
    "NumSources", 2, ...
    "WindowLength", 1024, ...
    "HopLength", 256, ...
    "FftLength", 1024);
```

Use the class API when you want to reuse configuration:

```matlab
separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
    "NumSources", 2, ...
    "WindowLength", 1024, ...
    "HopLength", 256, ...
    "FftLength", 1024);

[y, info] = separator.separate(mixture);
```

You can also inject strategy objects directly:

```matlab
separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
    "NumSources", 2, ...
    "SourceModel", OnlineBSStool.updateRules.LaplaceSourceModel(), ...
    "SpatialUpdate", OnlineBSStool.updateRules.IpSpatialUpdate());
```

ISS-based online separation is available via:

```matlab
[yIss, infoIss] = OnlineBSStool.runOnlineIssIva(mixture, ...
    "NumSources", 2, ...
    "WindowLength", 512, ...
    "HopLength", 128, ...
    "FftLength", 512);
```

Target-focused tracking is available via:

```matlab
[yTrack, infoTrack] = OnlineBSStool.runOnlineSourceTracking(mixture, ...
    "NumSources", 2, ...
    "TrackingStartFrame", 10, ...
    "TargetSourceIndex", 1, ...
    "TrackingSpatialUpdate", "iss1");
```

Tracking spatial updates currently support `"iss1"`, `"oss1"`, and `"fastoss1"`.

## Public API Summary

- `OnlineBSStool.runOnlineAuxIva`
  - online AuxIVA with configurable source model and spatial update
- `OnlineBSStool.runOnlineIssIva`
  - online ISS-IVA convenience entry point
- `OnlineBSStool.runOnlineSourceTracking`
  - target-focused online tracking with configurable separation and tracking
    updates
- `OnlineBSStool.runAuxIva`
  - batch AuxIVA baseline
- `OnlineBSStool.separateSources`
  - dispatcher for named algorithms

## Data Format Conventions

- time-domain mixture: `numSamples x numChannels`
- time-frequency mixture: `numFrequencyBins x numFrames x numChannels`
- time-domain separated signal: `numSamples x numSources`
- time-frequency separated signal: `numFrequencyBins x numFrames x numSources`

These conventions are used consistently across the public API, examples, and
tests.

## Package Structure

- `+OnlineBSStool/`: public API and package namespace
- `+OnlineBSStool/+algorithms/`: separator classes
- `+OnlineBSStool/+transforms/`: STFT and ISTFT
- `+OnlineBSStool/+postprocessing/`: projection back
- `+OnlineBSStool/+metrics/`: evaluation metrics
- `examples/`: runnable demonstration scripts
- `tests/`: `matlab.unittest` test cases
- `docs/`: supporting documentation and release notes

## Examples

Run:

```matlab
run(fullfile("examples", "gettingStarted.m"))
```

Additional examples:

- `examples/runOnlineAuxIvaExample.m`
- `examples/runSampleOnlineAuxIvaEvaluation.m`
- `examples/run_oobss_online_auxiva_comparison.py`

Live Script artifacts are not generated automatically in this environment.
To create `gettingStarted.mlx` or `runOnlineAuxIvaExample.mlx`, open the
corresponding `.m` file in MATLAB and save it as a Live Script.

## Documentation

Additional documentation is available under `docs/`:

- `docs/apiOverview.md`
- `docs/fileExchangeDocumentation.md`
- `docs/releaseNotes.md`

Maintainer-facing packaging material is available under `packaging/`:

- `packaging/README.md`
- `packaging/buildToolboxRelease.m`
- `packaging/fileExchangeListingTemplate.md`
- `packaging/fileExchangeReleaseChecklist.md`

## Testing

From MATLAB, run:

```matlab
results = runtests("tests");
table(results)
```

The initial test suite covers:

- STFT/ISTFT round-trip consistency
- Online AuxIVA execution and finite outputs
- Batch AuxIVA output shape
- Projection back output consistency
- SI-SDR sanity checks

## License

This repository is licensed under the Apache License, Version 2.0. See
[`LICENSE`](LICENSE) for the full license text.
# online-bss-toolbox-matlab
