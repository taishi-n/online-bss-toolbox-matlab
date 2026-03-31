%% Online AuxIVA on the bundled sample and evaluate separation quality
% This example uses the multichannel sample under examples/sample.
% The current OnlineAuxIvaSeparator implementation handles the determined
% case only, so this script selects three microphones from the six-channel
% mixture to separate the three sources.

clear
close all

exampleDir = fileparts(mfilename("fullpath"));
sampleDir = fullfile(exampleDir, "sample");
metadataPath = fullfile(sampleDir, "metadata", "source_info.json");

numSources = 3;
selectedChannels = 1:numSources;
referenceChannel = 1;
windowLength = 2048;
hopLength = 1024;
fftLength = 2048;
forgettingFactor = 0.99;
analysisWindow = hann(windowLength, "periodic");
synthesisWindow = hann(windowLength, "periodic");

[mixture, sampleRate] = audioread(fullfile(sampleDir, "mixture.wav"));
mixture = double(mixture(:, selectedChannels));

[referenceSignals, sourceLabels] = loadReferenceSignals(sampleDir, numSources, referenceChannel, metadataPath);

[separatedSignals, info] = OnlineBSStool.runOnlineAuxIva(mixture, ...
    "NumSources", numSources, ...
    "SampleRate", sampleRate, ...
    "WindowLength", windowLength, ...
    "HopLength", hopLength, ...
    "FftLength", fftLength, ...
    "AnalysisWindow", analysisWindow, ...
    "SynthesisWindow", synthesisWindow, ...
    "ReferenceChannel", referenceChannel, ...
    "ForgettingFactor", forgettingFactor, ...
    "NumPasses", 5);

[mixtureAssignment, mixtureSisdr, mixturePairwise] = findBestSisdrAssignment(referenceSignals, mixture);
[separatedAssignment, separatedSisdr, separatedPairwise] = findBestSisdrAssignment(referenceSignals, separatedSignals);
separatedSignals = separatedSignals(:, separatedAssignment);

improvement = separatedSisdr - mixtureSisdr;

fprintf("Sample directory: %s\n", sampleDir);
fprintf("Selected mixture channels: [%s]\n", num2str(selectedChannels));
fprintf("Reference channel: %d\n", referenceChannel);
fprintf("Source labels: %s\n", strjoin(sourceLabels, ", "));
fprintf("Mixture best assignment:   [%s]\n", num2str(mixtureAssignment));
fprintf("Separated best assignment: [%s]\n", num2str(separatedAssignment));
fprintf("Mixture SI-SDR:            [%6.2f %6.2f %6.2f] dB\n", mixtureSisdr);
fprintf("Separated SI-SDR:          [%6.2f %6.2f %6.2f] dB\n", separatedSisdr);
fprintf("SI-SDR improvement:        [%6.2f %6.2f %6.2f] dB\n", improvement);
fprintf("Processed %d frames across %d frequency bins.\n", info.NumFrames, info.NumFrequencyBins);

[mixtureStft, ~] = OnlineBSStool.transforms.forwardStft(mixture, ...
    "WindowLength", windowLength, ...
    "HopLength", hopLength, ...
    "FftLength", fftLength, ...
    "Window", analysisWindow);
[separatedStft, ~] = OnlineBSStool.transforms.forwardStft(separatedSignals, ...
    "WindowLength", windowLength, ...
    "HopLength", hopLength, ...
    "FftLength", fftLength, ...
    "Window", analysisWindow);

timeAxis = (0:size(mixture, 1) - 1).' / sampleRate;

figure("Name", "Sample Online AuxIVA Evaluation");
tiledlayout(3, 2);

nexttile
plot(timeAxis, mixture(:, 1));
title(sprintf("Mixture ch %d", selectedChannels(1)))
xlabel("Time (s)")
ylabel("Amplitude")

nexttile
plot(timeAxis, separatedSignals(:, 1));
title(sprintf("Separated source 1 (%s)", sourceLabels{1}))
xlabel("Time (s)")
ylabel("Amplitude")

nexttile
imagesc(20 * log10(abs(mixtureStft(:, :, 1)) + eps));
axis xy
title("Mixture spectrogram")
xlabel("Frame")
ylabel("Frequency bin")
colorbar

nexttile
imagesc(20 * log10(abs(separatedStft(:, :, 1)) + eps));
axis xy
title("Separated spectrogram")
xlabel("Frame")
ylabel("Frequency bin")
colorbar

nexttile
bar(categorical(sourceLabels), [mixtureSisdr(:), separatedSisdr(:), improvement(:)]);
title("SI-SDR summary")
ylabel("dB")
legend(["Mixture", "Separated", "Improvement"], "Location", "best")

nexttile
plot(info.Convergence, "LineWidth", 1.2);
title("Online AuxIVA convergence")
xlabel("Frame")
ylabel("Mean source norm")
grid on

outputDir = fullfile(exampleDir, "output", "sample");
if ~exist(outputDir, "dir")
    mkdir(outputDir);
end

for sourceIndex = 1:numSources
    outputPath = fullfile(outputDir, sprintf("sampleSeparated_%02d.wav", sourceIndex - 1));
    audiowrite(outputPath, separatedSignals(:, sourceIndex), sampleRate);

    sourceFigure = figure("Visible", "off", ...
        "Name", sprintf("Separated source %d spectrogram", sourceIndex));
    imagesc(20 * log10(abs(separatedStft(:, :, sourceIndex)) + eps));
    axis xy
    title(sprintf("Separated spectrogram %d (%s)", sourceIndex, sourceLabels{sourceIndex}))
    xlabel("Frame")
    ylabel("Frequency bin")
    colorbar

    spectrogramPath = fullfile(outputDir, ...
        sprintf("sampleSeparated_%02d_spectrogram.png", sourceIndex - 1));
    exportgraphics(sourceFigure, spectrogramPath, "Resolution", 150);
    close(sourceFigure)
end

mixtureFigure = figure("Visible", "off", "Name", "Mixture spectrogram");
imagesc(20 * log10(abs(mixtureStft(:, :, 1)) + eps));
axis xy
title(sprintf("Mixture spectrogram (channel %d)", selectedChannels(1)))
xlabel("Frame")
ylabel("Frequency bin")
colorbar

mixtureSpectrogramPath = fullfile(outputDir, "sampleMixture_spectrogram.png");
exportgraphics(mixtureFigure, mixtureSpectrogramPath, "Resolution", 150);
close(mixtureFigure)

fprintf("Saved separated waveforms and spectrogram images to %s\n", outputDir);
disp("Pairwise mixture SI-SDR matrix (rows=reference, cols=mixture channels):")
disp(array2table(mixturePairwise, "VariableNames", compose("mix%02d", selectedChannels), "RowNames", sourceLabels))
disp("Pairwise separated SI-SDR matrix (rows=reference, cols=estimated sources before reordering):")
disp(array2table(separatedPairwise, "VariableNames", compose("est%02d", 1:numSources), "RowNames", sourceLabels))

function [referenceSignals, sourceLabels] = loadReferenceSignals(sampleDir, numSources, referenceChannel, metadataPath)
    if exist(metadataPath, "file")
        metadata = jsondecode(fileread(metadataPath));
        sourceLabels = cell(numSources, 1);
        for sourceIndex = 1:numSources
            sourceLabels{sourceIndex} = string(metadata(sourceIndex).speaker);
        end
        sourceLabels = cellstr(sourceLabels);
    else
        sourceLabels = cellstr(compose("source_%02d", 0:numSources - 1));
    end

    referenceSignals = [];
    for sourceIndex = 1:numSources
        sourcePath = fullfile(sampleDir, sprintf("source_%02d.wav", sourceIndex - 1));
        [sourceSignal, currentSampleRate] = audioread(sourcePath);

        if sourceIndex == 1
            referenceSignals = zeros(size(sourceSignal, 1), numSources);
            sampleRate = currentSampleRate; %#ok<NASGU>
        end

        if referenceChannel > size(sourceSignal, 2)
            error("OnlineBSStool:InvalidReferenceChannel", ...
                "Reference channel %d is not available in %s.", referenceChannel, sourcePath);
        end

        referenceSignals(:, sourceIndex) = double(sourceSignal(:, referenceChannel));
    end
end

function [bestAssignment, bestScores, pairwiseScores] = findBestSisdrAssignment(referenceSignals, estimatedSignals)
    numSources = size(referenceSignals, 2);
    pairwiseScores = zeros(numSources, numSources);

    for referenceIndex = 1:numSources
        for estimateIndex = 1:numSources
            pairwiseScores(referenceIndex, estimateIndex) = ...
                OnlineBSStool.metrics.computeSisdr( ...
                referenceSignals(:, referenceIndex), ...
                estimatedSignals(:, estimateIndex));
        end
    end

    assignments = perms(1:numSources);
    assignmentScores = zeros(size(assignments, 1), 1);

    for assignmentIndex = 1:size(assignments, 1)
        assignment = assignments(assignmentIndex, :);
        linearIndices = sub2ind(size(pairwiseScores), 1:numSources, assignment);
        assignmentScores(assignmentIndex) = sum(pairwiseScores(linearIndices));
    end

    [~, bestIndex] = max(assignmentScores);
    bestAssignment = assignments(bestIndex, :);
    bestScores = pairwiseScores(sub2ind(size(pairwiseScores), 1:numSources, bestAssignment));
end
