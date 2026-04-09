# File Exchange Listing Template

## Title

`Online Blind Source Separation Toolbox`

## Summary

Online blind source separation and source tracking toolbox for MATLAB with
online AuxIVA, ISS-IVA, and strategy-based update rules.

## Description

`OnlineBSStool` is a MATLAB toolbox for research and experimentation with
online blind source separation in the time-frequency domain. The toolbox
provides online AuxIVA, online ISS-IVA, online source tracking, batch AuxIVA,
modular STFT/ISTFT utilities, projection-back postprocessing, SI-SDR
evaluation, sample data, and automated tests.

The package is designed around a public MATLAB namespace, reusable separator
classes, and thin high-level entry points such as
`OnlineBSStool.runOnlineAuxIva`, `OnlineBSStool.runOnlineIssIva`, and
`OnlineBSStool.runOnlineSourceTracking`.

The current implementation targets determined mixtures and is intended for
algorithm prototyping, reproducible experiments, and comparative evaluation of
source models and spatial update rules.

## Suggested Tags

- blind source separation
- online bss
- iva
- auxiva
- source tracking
- stft
- audio
- microphone array

## Citation Instructions

If you use this toolbox in research, cite the toolbox and the relevant
algorithm papers:

- Taniguchi et al., HSCMA 2014 for online AuxIVA
- Ono, WASPAA 2011 for batch AuxIVA and IP1
- Scheibler et al., ICASSP 2018 for ISS-related usage
- Nakashima et al., ICASSP 2023 for online source steering and tracking

## Useful Repository Links

- `README.md`
- `docs/fileExchangeDocumentation.md`
- `docs/apiOverview.md`
