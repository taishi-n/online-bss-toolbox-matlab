# Online Blind Source Separation Toolbox

## Overview

`OnlineBSStool` is a MATLAB toolbox for online blind source separation in the
time-frequency domain. It is designed for research, prototyping, and
reproducible experiments with online AuxIVA-family methods.

The toolbox provides:

- online AuxIVA
- online ISS-IVA
- online source tracking
- batch AuxIVA
- modular STFT and ISTFT utilities
- projection-back postprocessing
- SI-SDR evaluation
- runnable examples and unit tests

## Who This Toolbox Is For

This toolbox is intended for users who want to:

- run online BSS experiments in MATLAB
- compare source models and spatial update rules
- prototype new online separation algorithms
- evaluate separated signals with consistent data conventions

## Input And Output Conventions

All public APIs use the same array shapes.

- time-domain input: `numSamples x numChannels`
- time-frequency input: `numFrequencyBins x numFrames x numChannels`
- time-domain output: `numSamples x numSources`
- time-frequency output: `numFrequencyBins x numFrames x numSources`

The current implementation targets the determined case:

- `NumSources == numChannels`

## Main Entry Points

### Online AuxIVA

```matlab
[y, info] = OnlineBSStool.runOnlineAuxIva(x, ...
    "NumSources", 2, ...
    "WindowLength", 1024, ...
    "HopLength", 256, ...
    "FftLength", 1024);
```

### Online ISS-IVA

```matlab
[y, info] = OnlineBSStool.runOnlineIssIva(x, ...
    "NumSources", 2, ...
    "WindowLength", 1024, ...
    "HopLength", 256, ...
    "FftLength", 1024);
```

### Online Source Tracking

```matlab
[y, info] = OnlineBSStool.runOnlineSourceTracking(x, ...
    "NumSources", 2, ...
    "TrackingStartFrame", 10, ...
    "TargetSourceIndex", 1, ...
    "TrackingSpatialUpdate", "fastoss1");
```

### Generic Dispatcher

```matlab
[y, info] = OnlineBSStool.separateSources(x, "onlineAuxIva", ...
    "NumSources", 2, ...
    "WindowLength", 1024, ...
    "HopLength", 256);
```

## Strategy-Based Configuration

AuxIVA-family separators support strategy switching by name or by object.

Supported source models:

- `"gauss"`
- `"laplace"`

Supported spatial updates:

- `"ip1"`
- `"iss1"`
- `"oss1"`
- `"fastoss1"`

Example:

```matlab
separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
    "NumSources", 2, ...
    "SourceModel", "laplace", ...
    "SpatialUpdate", "ip1");
```

## Example Scripts

The repository includes runnable example scripts under `examples/`.

- `gettingStarted.m`
- `runOnlineAuxIvaExample.m`
- `runSampleOnlineAuxIvaEvaluation.m`

`runSampleOnlineAuxIvaEvaluation.m` uses the bundled multichannel sample audio
and computes SI-SDR for the separated output.

## Returned Metadata

Separators return an `info` structure that may contain:

- algorithm name
- number of frames
- number of frequency bins
- convergence history
- demixing matrices
- selected source-model and spatial-update strategies

## Current Scope And Limitations

- determined mixtures only
- no real-time audio I/O integration
- no advanced permutation solver
- no GUI
- tracking support currently focuses on one-source tracking updates

## Validation

The toolbox includes `matlab.unittest` tests under `tests/`. These cover:

- STFT and ISTFT consistency
- finite-valued separator outputs
- output size checks
- projection-back shape consistency
- SI-SDR sanity checks

## Additional Documentation

See also:

- `README.md`
- `docs/apiOverview.md`
- `docs/releaseNotes.md`
