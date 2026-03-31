# Examples

The repository ships runnable `.m` example scripts:

- `gettingStarted.m`
- `runOnlineAuxIvaExample.m`
- `runSampleOnlineAuxIvaEvaluation.m`

`runSampleOnlineAuxIvaEvaluation.m` uses the bundled multichannel audio in
`examples/sample/` to run online source separation and compute SI-SDR against
the reverberant per-source reference signals at the projection-back reference
microphone.

`run_oobss_online_auxiva_comparison.py` runs `oobss` on the same sample with
matching parameters and compares its SI-SDR with the MATLAB outputs saved by
`runSampleOnlineAuxIvaEvaluation.m`. Run it with `uv run python`, for example:

```bash
uv run --with numpy --with scipy --with matplotlib --with soundfile \
  --with /tmp/oobssinspect/oobss-0.2.2-py3-none-any.whl \
  python examples/run_oobss_online_auxiva_comparison.py
```

MATLAB Live Scripts (`.mlx`) are not generated automatically in this
environment because `.mlx` is a MATLAB-managed document format. Open either
script in MATLAB and use `Save As > Live Script` to create the corresponding
`gettingStarted.mlx` or `runOnlineAuxIvaExample.mlx` file for File Exchange
packaging.
