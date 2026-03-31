#!/usr/bin/env python
"""Run oobss OnlineAuxIVA on the bundled sample and compare with MATLAB output."""

from __future__ import annotations

import itertools
import json
import sys
from pathlib import Path

TMP_OOBSS_PATH = Path("/tmp/oobssinspect/unpacked")
if TMP_OOBSS_PATH.exists():
    sys.path.insert(0, str(TMP_OOBSS_PATH))

try:
    import matplotlib.pyplot as plt
    import numpy as np
    import soundfile as sf
    from oobss import OnlineAuxIVA, StreamRequest
    from oobss.signal.stft import STFTPlan, build_stft
except ImportError as exc:  # pragma: no cover - runtime guard
    raise SystemExit(
        "Missing dependency. Install numpy, scipy, matplotlib, soundfile, and oobss "
        "before running this script."
    ) from exc


NUM_SOURCES = 3
SELECTED_CHANNELS = [0, 1, 2]
REFERENCE_MIC = 0
WINDOW_LENGTH = 2048
HOP_LENGTH = 1024
FFT_LENGTH = 2048
FORGET = 0.99
INNER_ITER = 5
COV_SCALE = 1.0e-6
EPS = 1.0e-8


def main() -> None:
    example_dir = Path(__file__).resolve().parent
    sample_dir = example_dir / "sample"
    output_dir = example_dir / "output" / "oobss_sample"
    matlab_output_dir = example_dir / "output" / "sample"
    output_dir.mkdir(parents=True, exist_ok=True)

    mixture, sample_rate = sf.read(sample_dir / "mixture.wav", always_2d=True)
    mixture = mixture[:, SELECTED_CHANNELS].astype(np.float64, copy=False)
    reference_signals, source_labels = load_reference_signals(
        sample_dir=sample_dir,
        num_sources=NUM_SOURCES,
        reference_mic=REFERENCE_MIC,
    )

    stft = build_stft(
        STFTPlan(
            fft_size=FFT_LENGTH,
            hop_size=HOP_LENGTH,
            window="hann",
        ),
        sample_rate=sample_rate,
    )
    mixture_tf = stft.stft(mixture.T).transpose(1, 0, 2)

    model = OnlineAuxIVA(
        n_mic=NUM_SOURCES,
        n_freq=mixture_tf.shape[0],
        ref_mic=REFERENCE_MIC,
        forget=FORGET,
        inner_iter=INNER_ITER,
        eps=EPS,
        cov_scale=COV_SCALE,
    )
    output = model.process_stream_tf(
        mixture_tf,
        request=StreamRequest(frame_axis=2, reference_mic=REFERENCE_MIC),
    )
    if output.estimate_tf is None:
        raise RuntimeError("oobss OnlineAuxIVA did not return TF estimates.")

    separated_tf = output.estimate_tf
    separated = np.real(stft.istft(separated_tf, f_axis=0, t_axis=2))
    if separated.ndim != 2:
        raise RuntimeError(f"Unexpected ISTFT output shape: {separated.shape}")
    if separated.shape[1] == NUM_SOURCES:
        pass
    elif separated.shape[0] == NUM_SOURCES:
        separated = separated.T
    else:
        raise RuntimeError(f"Unexpected separated signal shape: {separated.shape}")
    separated = separated[: mixture.shape[0], :]

    mix_assignment, mix_sisdr, mix_pairwise = find_best_sisdr_assignment(
        reference_signals,
        mixture,
    )
    sep_assignment, sep_sisdr, sep_pairwise = find_best_sisdr_assignment(
        reference_signals,
        separated,
    )
    separated = separated[:, sep_assignment]
    improvement = sep_sisdr - mix_sisdr

    save_outputs(
        output_dir=output_dir,
        sample_rate=sample_rate,
        mixture_tf=mixture_tf[:, 0, :],
        separated=separated,
        separated_tf=separated_tf[:, sep_assignment, :],
        source_labels=source_labels,
    )

    print("oobss comparison run")
    print(f"Sample directory: {sample_dir}")
    print(f"Selected channels (0-based): {SELECTED_CHANNELS}")
    print(
        "Parameters:"
        f" window={WINDOW_LENGTH}, hop={HOP_LENGTH}, fft={FFT_LENGTH},"
        f" forget={FORGET}, inner_iter={INNER_ITER}, cov_scale={COV_SCALE}, eps={EPS}"
    )
    print(f"Mixture best assignment:   {mix_assignment.tolist()}")
    print(f"Separated best assignment: {sep_assignment.tolist()}")
    print(f"Mixture SI-SDR:            {format_scores(mix_sisdr)} dB")
    print(f"oobss SI-SDR:              {format_scores(sep_sisdr)} dB")
    print(f"oobss improvement:         {format_scores(improvement)} dB")
    print(f"Saved oobss outputs to {output_dir}")
    print_pairwise_matrix("Mixture", mix_pairwise, source_labels, [f"mix{idx + 1:02d}" for idx in SELECTED_CHANNELS])
    print_pairwise_matrix("oobss", sep_pairwise, source_labels, [f"est{idx + 1:02d}" for idx in range(NUM_SOURCES)])

    matlab_audio_paths = [matlab_output_dir / f"sampleSeparated_{idx:02d}.wav" for idx in range(NUM_SOURCES)]
    if all(path.exists() for path in matlab_audio_paths):
        matlab_estimates = np.column_stack([sf.read(path, always_2d=False)[0] for path in matlab_audio_paths])
        matlab_assignment, matlab_sisdr, matlab_pairwise = find_best_sisdr_assignment(
            reference_signals,
            matlab_estimates,
        )
        matlab_improvement = matlab_sisdr - mix_sisdr
        print()
        print("MATLAB output comparison")
        print(f"MATLAB best assignment:    {matlab_assignment.tolist()}")
        print(f"MATLAB SI-SDR:             {format_scores(matlab_sisdr)} dB")
        print(f"MATLAB improvement:        {format_scores(matlab_improvement)} dB")
        print_pairwise_matrix("MATLAB", matlab_pairwise, source_labels, [f"mat{idx + 1:02d}" for idx in range(NUM_SOURCES)])
    else:
        print()
        print(f"MATLAB outputs not found under {matlab_output_dir}; skipping direct comparison.")


def load_reference_signals(sample_dir: Path, num_sources: int, reference_mic: int) -> tuple[np.ndarray, list[str]]:
    metadata_path = sample_dir / "metadata" / "source_info.json"
    if metadata_path.exists():
        metadata = json.loads(metadata_path.read_text())
        source_labels = [str(item["speaker"]) for item in metadata[:num_sources]]
    else:
        source_labels = [f"source_{idx:02d}" for idx in range(num_sources)]

    references = []
    for source_index in range(num_sources):
        source_signal, _ = sf.read(sample_dir / f"source_{source_index:02d}.wav", always_2d=True)
        references.append(source_signal[:, reference_mic].astype(np.float64, copy=False))

    return np.column_stack(references), source_labels


def compute_sisdr(reference_signal: np.ndarray, estimated_signal: np.ndarray, remove_mean: bool = True) -> float:
    ref = reference_signal.astype(np.float64, copy=False)
    est = estimated_signal.astype(np.float64, copy=False)
    if remove_mean:
        ref = ref - ref.mean()
        est = est - est.mean()
    scale = np.dot(ref, est) / (np.dot(ref, ref) + np.finfo(np.float64).eps)
    target = scale * ref
    residual = est - target
    return float(
        10.0
        * np.log10(
            (np.sum(target**2) + np.finfo(np.float64).eps)
            / (np.sum(residual**2) + np.finfo(np.float64).eps)
        )
    )


def find_best_sisdr_assignment(reference_signals: np.ndarray, estimated_signals: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    num_sources = reference_signals.shape[1]
    pairwise = np.zeros((num_sources, num_sources), dtype=np.float64)
    for ref_idx in range(num_sources):
        for est_idx in range(num_sources):
            pairwise[ref_idx, est_idx] = compute_sisdr(reference_signals[:, ref_idx], estimated_signals[:, est_idx])

    assignments = np.array(list(itertools.permutations(range(num_sources))), dtype=np.int64)
    scores = np.array([pairwise[np.arange(num_sources), assignment].sum() for assignment in assignments])
    best_assignment = assignments[np.argmax(scores)]
    best_scores = pairwise[np.arange(num_sources), best_assignment]
    return best_assignment, best_scores, pairwise


def save_outputs(
    output_dir: Path,
    sample_rate: int,
    mixture_tf: np.ndarray,
    separated: np.ndarray,
    separated_tf: np.ndarray,
    source_labels: list[str],
) -> None:
    mixture_spec_path = output_dir / "oobss_mixture_spectrogram.png"
    save_spectrogram(mixture_tf, "oobss mixture spectrogram", mixture_spec_path)

    for source_index in range(separated.shape[1]):
        audio_path = output_dir / f"oobssSeparated_{source_index:02d}.wav"
        sf.write(audio_path, separated[:, source_index], sample_rate)

        spec_path = output_dir / f"oobssSeparated_{source_index:02d}_spectrogram.png"
        save_spectrogram(
            separated_tf[:, source_index, :],
            f"oobss separated spectrogram {source_index + 1} ({source_labels[source_index]})",
            spec_path,
        )


def save_spectrogram(spectrogram: np.ndarray, title: str, path: Path) -> None:
    figure, axis = plt.subplots(figsize=(8, 4))
    axis.imshow(20.0 * np.log10(np.abs(spectrogram) + np.finfo(np.float64).eps), aspect="auto", origin="lower")
    axis.set_title(title)
    axis.set_xlabel("Frame")
    axis.set_ylabel("Frequency bin")
    figure.tight_layout()
    figure.savefig(path, dpi=150)
    plt.close(figure)


def format_scores(scores: np.ndarray) -> str:
    return "[" + ", ".join(f"{score:6.2f}" for score in scores) + "]"


def print_pairwise_matrix(name: str, matrix: np.ndarray, row_labels: list[str], column_labels: list[str]) -> None:
    print(f"{name} pairwise SI-SDR matrix")
    header = "          " + " ".join(f"{label:>9s}" for label in column_labels)
    print(header)
    for row_label, row in zip(row_labels, matrix, strict=True):
        print(f"{row_label:>8s} " + " ".join(f"{value:9.2f}" for value in row))


if __name__ == "__main__":
    main()
