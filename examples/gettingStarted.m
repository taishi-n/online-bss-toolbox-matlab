%% Getting Started with OnlineBSStool
% This script is intentionally kept as a plain MATLAB script so it remains
% runnable in any editor. In MATLAB, use "Save As > Live Script" if you
% want an .mlx version for distribution.

clear
close all

sampleRate = 16000;
durationSeconds = 2.0;
timeAxis = (0:round(sampleRate * durationSeconds) - 1).' / sampleRate;

source1 = sin(2 * pi * 440 * timeAxis) .* (0.8 + 0.2 * sin(2 * pi * 1.5 * timeAxis));
source2 = sin(2 * pi * 660 * timeAxis + 0.4 * sin(2 * pi * 2.0 * timeAxis));
referenceSources = [source1, source2];

mixingMatrix = [1.0, 0.35; 0.45, 1.0];
mixture = referenceSources * mixingMatrix.';

[mixtureStft, stftInfo] = OnlineBSStool.transforms.forwardStft(mixture, ...
    "WindowLength", 512, ...
    "HopLength", 128, ...
    "FftLength", 512);

[separatedSignals, info] = OnlineBSStool.runOnlineAuxIva(mixture, ...
    "NumSources", 2, ...
    "SampleRate", sampleRate, ...
    "WindowLength", 512, ...
    "HopLength", 128, ...
    "FftLength", 512, ...
    "ForgettingFactor", 0.97);

separatedStft = OnlineBSStool.transforms.forwardStft(separatedSignals, ...
    "WindowLength", 512, ...
    "HopLength", 128, ...
    "FftLength", 512);

siSdrBefore = OnlineBSStool.metrics.computeSisdr(referenceSources, mixture(:, 1:2));
siSdrAfter = OnlineBSStool.metrics.computeSisdr(referenceSources, separatedSignals);

fprintf("Mixture SI-SDR (channels as estimates):  [%6.2f %6.2f] dB\n", siSdrBefore);
fprintf("Separated SI-SDR:                      [%6.2f %6.2f] dB\n", siSdrAfter);
fprintf("Processed %d STFT frames.\n", info.NumFrames);

figure("Name", "OnlineBSStool Getting Started");
tiledlayout(2, 2);

nexttile
plot(timeAxis, mixture(:, 1));
title("Mixture Channel 1")
xlabel("Time (s)")
ylabel("Amplitude")

nexttile
plot(timeAxis, separatedSignals(:, 1));
title("Separated Signal 1")
xlabel("Time (s)")
ylabel("Amplitude")

nexttile
imagesc(20 * log10(abs(mixtureStft(:, :, 1)) + eps));
axis xy
title("Mixture Spectrogram")
xlabel("Frame")
ylabel("Frequency Bin")
colorbar

nexttile
imagesc(20 * log10(abs(separatedStft(:, :, 1)) + eps));
axis xy
title("Separated Spectrogram")
xlabel("Frame")
ylabel("Frequency Bin")
colorbar

outputFile = fullfile(tempdir, "onlineAuxIvaSeparated1.wav");
audiowrite(outputFile, separatedSignals(:, 1), sampleRate);
fprintf("Saved example output to %s\n", outputFile);

