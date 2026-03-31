# Online Blind Source Separation Toolbox

`OnlineBSStool` is a MATLAB toolbox for research and experimentation with
online blind source separation in the time-frequency domain. The initial
implementation focuses on a working online AuxIVA pipeline with modular
transforms, postprocessing, metrics, examples, and unit tests.

## Overview

The toolbox is designed around a package namespace, class-based separators,
and a thin functional API. The core data shape conventions are:

- Time-domain signals: `numSamples x numChannels`
- Time-frequency signals: `numFrequencyBins x numFrames x numChannels`
- Separated time-domain signals: `numSamples x numSources`

The current implementation targets the determined case where the number of
sources equals the number of channels.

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

## Installation

1. Clone or unpack this repository.
2. Add the repository root to the MATLAB path.
3. Confirm the package is visible:

```matlab
addpath(genpath("/path/to/OnlineBSStool"));
help OnlineBSStool
```

For toolbox packaging, create the final `.mltbx` project in MATLAB and point
the toolbox root to this repository.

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

Live Script artifacts are not generated automatically in this environment.
To create `gettingStarted.mlx` or `runOnlineAuxIvaExample.mlx`, open the
corresponding `.m` file in MATLAB and save it as a Live Script.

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

This repository currently includes the MIT License. Replace it if you need a
different license policy before publishing to File Exchange.
