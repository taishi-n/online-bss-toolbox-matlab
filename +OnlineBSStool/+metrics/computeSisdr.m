function siSdr = computeSisdr(referenceSignal, estimatedSignal, varargin)
%COMPUTESISDR Compute the scale-invariant SDR.
%   siSdr = OnlineBSStool.metrics.computeSisdr(referenceSignal, estimatedSignal)
%   computes the SI-SDR in dB for each column pair of the input signals.
%
%   Inputs
%       referenceSignal : numSamples x numSignals
%       estimatedSignal : numSamples x numSignals
%
%   Output
%       siSdr : 1 x numSignals
%
%   Name-Value Arguments
%       RemoveMean - Remove the per-signal mean before evaluation.

    parser = inputParser;
    parser.FunctionName = "OnlineBSStool.metrics.computeSisdr";
    addRequired(parser, "referenceSignal", @(v) isnumeric(v) && ismatrix(v) && ~isempty(v));
    addRequired(parser, "estimatedSignal", @(v) isnumeric(v) && ismatrix(v) && ~isempty(v));
    addParameter(parser, "RemoveMean", true, @(v) islogical(v) || isnumeric(v));
    parse(parser, referenceSignal, estimatedSignal, varargin{:});

    removeMean = logical(parser.Results.RemoveMean);

    if ~isequal(size(referenceSignal), size(estimatedSignal))
        error("OnlineBSStool:SignalSizeMismatch", ...
            "referenceSignal and estimatedSignal must have the same size.");
    end

    referenceSignal = double(referenceSignal);
    estimatedSignal = double(estimatedSignal);

    if removeMean
        referenceSignal = referenceSignal - mean(referenceSignal, 1);
        estimatedSignal = estimatedSignal - mean(estimatedSignal, 1);
    end

    numSignals = size(referenceSignal, 2);
    siSdr = zeros(1, numSignals);

    for signalIndex = 1:numSignals
        referenceVector = referenceSignal(:, signalIndex);
        estimateVector = estimatedSignal(:, signalIndex);
        targetScale = (referenceVector' * estimateVector) / ...
            (referenceVector' * referenceVector + eps);
        targetComponent = targetScale * referenceVector;
        residualComponent = estimateVector - targetComponent;
        siSdr(signalIndex) = 10 * log10( ...
            (sum(targetComponent .^ 2) + eps) / ...
            (sum(residualComponent .^ 2) + eps));
    end
end

