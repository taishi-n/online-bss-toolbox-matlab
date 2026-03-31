function [X, info] = forwardStft(x, varargin)
%FORWARDSTFT Compute the STFT of a multichannel time-domain signal.
%   X = OnlineBSStool.transforms.forwardStft(x) computes a short-time
%   Fourier transform for the time-domain input x.
%
%   Input
%       x : numSamples x numChannels
%
%   Output
%       X : numFrequencyBins x numFrames x numChannels
%
%   Name-Value Arguments
%       WindowLength - Analysis window length. Default: 1024
%       HopLength    - Hop length in samples. Default: 256
%       FftLength    - FFT length. Default: WindowLength
%       Window       - Explicit analysis window. Default: sqrt-Hann
%       CenterPadding - Pad both ends before framing. Default: true
%
%   Example
%       X = OnlineBSStool.transforms.forwardStft(x, ...
%           "WindowLength", 1024, ...
%           "HopLength", 256);

    parser = inputParser;
    parser.FunctionName = "OnlineBSStool.transforms.forwardStft";
    addRequired(parser, "x", @(v) isnumeric(v) && ismatrix(v) && ~isempty(v));
    addParameter(parser, "WindowLength", 1024, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
    addParameter(parser, "HopLength", 256, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
    addParameter(parser, "FftLength", [], @(v) isempty(v) || ...
        (isscalar(v) && isnumeric(v) && v >= 1));
    addParameter(parser, "Window", [], @(v) isempty(v) || isnumeric(v));
    addParameter(parser, "CenterPadding", true, @(v) islogical(v) || isnumeric(v));
    parse(parser, x, varargin{:});

    windowLength = parser.Results.WindowLength;
    hopLength = parser.Results.HopLength;
    fftLength = parser.Results.FftLength;
    analysisWindow = parser.Results.Window;
    centerPadding = logical(parser.Results.CenterPadding);

    if isempty(fftLength)
        fftLength = windowLength;
    end

    if isempty(analysisWindow)
        analysisWindow = OnlineBSStool.transforms.makeAnalysisWindow(windowLength);
    else
        analysisWindow = analysisWindow(:);
    end

    if numel(analysisWindow) ~= windowLength
        error("OnlineBSStool:WindowLengthMismatch", ...
            "Window length must match WindowLength.");
    end

    if fftLength < windowLength
        error("OnlineBSStool:InvalidFftLength", ...
            "FftLength must be greater than or equal to WindowLength.");
    end

    [numSamples, numChannels] = size(x);
    padLength = 0;
    if centerPadding
        padLength = windowLength - hopLength;
    end

    xWorking = x;
    if padLength > 0
        xWorking = [zeros(padLength, numChannels, "like", x); xWorking; zeros(padLength, numChannels, "like", x)];
    end

    [workingLength, ~] = size(xWorking);
    if workingLength <= windowLength
        numFrames = 1;
    else
        numFrames = 1 + ceil((workingLength - windowLength) / hopLength);
    end

    paddedLength = (numFrames - 1) * hopLength + windowLength;
    xPadded = zeros(paddedLength, numChannels, "like", x);
    xPadded(1:workingLength, :) = xWorking;
    frameIndices = (1:windowLength).' + (0:numFrames - 1) * hopLength;

    numFrequencyBins = floor(fftLength / 2) + 1;
    X = zeros(numFrequencyBins, numFrames, numChannels, "like", complex(xPadded));

    for channelIndex = 1:numChannels
        channelSignal = xPadded(:, channelIndex);
        framedSignal = channelSignal(frameIndices);
        framedSignal = framedSignal .* analysisWindow;
        spectrum = fft(framedSignal, fftLength, 1);
        X(:, :, channelIndex) = spectrum(1:numFrequencyBins, :);
    end

    info = struct( ...
        "WindowLength", windowLength, ...
        "HopLength", hopLength, ...
        "FftLength", fftLength, ...
        "NumFrames", numFrames, ...
        "NumFrequencyBins", numFrequencyBins, ...
        "OriginalLength", numSamples, ...
        "AnalysisWindow", analysisWindow, ...
        "CenterPadding", centerPadding, ...
        "PadLength", padLength);
end
