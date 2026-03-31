function [x, info] = inverseStft(X, varargin)
%INVERSESTFT Reconstruct a multichannel time-domain signal from an STFT.
%   x = OnlineBSStool.transforms.inverseStft(X) reconstructs a time-domain
%   signal from a one-sided STFT.
%
%   Input
%       X : numFrequencyBins x numFrames x numChannels
%
%   Output
%       x : numSamples x numChannels
%
%   Name-Value Arguments
%       WindowLength  - Synthesis window length. Default: 1024
%       HopLength     - Hop length in samples. Default: 256
%       FftLength     - FFT length. Default inferred from X
%       Window        - Explicit synthesis window. Default: sqrt-Hann
%       OutputLength  - Trim output to this many samples. Default: full OLA
%       CenterPadding - Remove symmetric STFT padding. Default: true

    parser = inputParser;
    parser.FunctionName = "OnlineBSStool.transforms.inverseStft";
    addRequired(parser, "X", @(v) isnumeric(v) && ndims(v) == 3 && ~isempty(v));
    addParameter(parser, "WindowLength", 1024, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
    addParameter(parser, "HopLength", 256, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
    addParameter(parser, "FftLength", [], @(v) isempty(v) || ...
        (isscalar(v) && isnumeric(v) && v >= 1));
    addParameter(parser, "Window", [], @(v) isempty(v) || isnumeric(v));
    addParameter(parser, "OutputLength", [], @(v) isempty(v) || ...
        (isscalar(v) && isnumeric(v) && v >= 1));
    addParameter(parser, "CenterPadding", true, @(v) islogical(v) || isnumeric(v));
    parse(parser, X, varargin{:});

    windowLength = parser.Results.WindowLength;
    hopLength = parser.Results.HopLength;
    fftLength = parser.Results.FftLength;
    synthesisWindow = parser.Results.Window;
    outputLength = parser.Results.OutputLength;
    centerPadding = logical(parser.Results.CenterPadding);

    [numFrequencyBins, numFrames, numChannels] = size(X);

    if isempty(fftLength)
        fftLength = 2 * (numFrequencyBins - 1);
    end

    if isempty(synthesisWindow)
        synthesisWindow = OnlineBSStool.transforms.makeSynthesisWindow(windowLength);
    else
        synthesisWindow = synthesisWindow(:);
    end

    if numel(synthesisWindow) ~= windowLength
        error("OnlineBSStool:WindowLengthMismatch", ...
            "Window length must match WindowLength.");
    end

    if floor(fftLength / 2) + 1 ~= numFrequencyBins
        error("OnlineBSStool:InvalidStftShape", ...
            "The first dimension of X is inconsistent with FftLength.");
    end

    reconstructedLength = (numFrames - 1) * hopLength + windowLength;
    x = zeros(reconstructedLength, numChannels);
    windowEnergy = zeros(reconstructedLength, 1);
    frameIndices = (1:windowLength).' + (0:numFrames - 1) * hopLength;

    for channelIndex = 1:numChannels
        positiveSpectrum = X(:, :, channelIndex);
        negativeSpectrum = conj(positiveSpectrum(end - 1:-1:2, :));
        fullSpectrum = [positiveSpectrum; negativeSpectrum];
        frames = real(ifft(fullSpectrum, fftLength, 1));
        frames = frames(1:windowLength, :) .* synthesisWindow;

        for frameIndex = 1:numFrames
            x(frameIndices(:, frameIndex), channelIndex) = ...
                x(frameIndices(:, frameIndex), channelIndex) + frames(:, frameIndex);
        end
    end

    for frameIndex = 1:numFrames
        windowEnergy(frameIndices(:, frameIndex)) = ...
            windowEnergy(frameIndices(:, frameIndex)) + synthesisWindow .^ 2;
    end

    x = x ./ repmat(max(windowEnergy, eps), 1, numChannels);

    if ~isempty(outputLength)
        startIndex = 1;
        if centerPadding
            padLength = windowLength - hopLength;
            startIndex = padLength + 1;
        end
        endIndex = min(startIndex + outputLength - 1, size(x, 1));
        x = x(startIndex:endIndex, :);
    end

    info = struct( ...
        "WindowLength", windowLength, ...
        "HopLength", hopLength, ...
        "FftLength", fftLength, ...
        "NumFrames", numFrames, ...
        "OutputLength", size(x, 1), ...
        "SynthesisWindow", synthesisWindow, ...
        "CenterPadding", centerPadding);
end
