# API Overview

## Purpose

`OnlineBSStool` provides MATLAB-friendly entry points for online blind source
separation experiments in the time-frequency domain. The API is split into a
small functional layer and a class-based layer.

## Functional API

Use the functional API when you want compact scripts or examples.

- `OnlineBSStool.runOnlineAuxIva(x, Name, Value, ...)`
  - Run online AuxIVA.
- `OnlineBSStool.runOnlineIssIva(x, Name, Value, ...)`
  - Run online ISS-IVA.
- `OnlineBSStool.runOnlineSourceTracking(x, Name, Value, ...)`
  - Run online source tracking with a separation phase followed by a
    target-focused tracking phase.
- `OnlineBSStool.runAuxIva(x, Name, Value, ...)`
  - Run batch AuxIVA.
- `OnlineBSStool.separateSources(x, algorithmName, Name, Value, ...)`
  - Dispatch to one of the supported algorithms.

## Class-Based API

Use the class-based API when you want to reuse separator configuration or
inspect separator-specific metadata.

- `OnlineBSStool.algorithms.OnlineAuxIvaSeparator`
- `OnlineBSStool.algorithms.OnlineIssIvaSeparator`
- `OnlineBSStool.algorithms.OnlineSourceTrackingSeparator`
- `OnlineBSStool.algorithms.AuxIvaSeparator`

Each separator exposes a `separate` method:

```matlab
separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
    "NumSources", 2, ...
    "WindowLength", 1024, ...
    "HopLength", 256);

[y, info] = separator.separate(x);
```

## Strategy Injection

AuxIVA-family separators accept source-model and spatial-update strategies as
either strings or strategy objects.

Supported source-model strings:

- `"gauss"`
- `"laplace"`

Supported spatial-update strings:

- `"ip1"`
- `"iss1"`
- `"oss1"`
- `"fastoss1"`

Object-based injection example:

```matlab
separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
    "SourceModel", OnlineBSStool.updateRules.LaplaceSourceModel(), ...
    "SpatialUpdate", OnlineBSStool.updateRules.IpSpatialUpdate());
```

## Common Name-Value Parameters

The following parameters are shared by most separators:

- `NumSources`
- `WindowLength`
- `HopLength`
- `FftLength`
- `SampleRate`
- `ReferenceChannel`
- `AnalysisWindow`
- `SynthesisWindow`

Online separators additionally expose parameters such as:

- `ForgettingFactor`
- `NumPasses`
- `CovarianceScale`
- `ApplyProjectionBack`
- `ReturnFrequencyDomain`

Tracking-specific parameters:

- `TrackingStartFrame`
- `TargetSourceIndex`
- `SeparationSpatialUpdate`
- `TrackingSpatialUpdate`

## Data Shapes

- time-domain input: `numSamples x numChannels`
- time-frequency input: `numFrequencyBins x numFrames x numChannels`
- time-domain output: `numSamples x numSources`
- time-frequency output: `numFrequencyBins x numFrames x numSources`

The current implementation assumes the determined case:

- `NumSources == numChannels`

## Runtime Metadata

Separators return an `info` structure containing items such as:

- algorithm name
- number of frames
- number of frequency bins
- convergence history
- selected strategy names
- demixing matrices

## Related Folders

- `examples/`
- `tests/`
- `docs/`
- `packaging/`
