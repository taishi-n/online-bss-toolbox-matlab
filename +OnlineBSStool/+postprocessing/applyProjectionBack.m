function Yscaled = applyProjectionBack(Y, reference, varargin)
%APPLYPROJECTIONBACK Apply projection back to separated STFT signals.
%   Yscaled = OnlineBSStool.postprocessing.applyProjectionBack(Y, reference)
%   rescales the separated complex STFT-domain signals Y by matching a
%   reference channel.
%
%   Inputs
%       Y         : numFrequencyBins x numFrames x numSources
%       reference : Either
%                   numFrequencyBins x numFrames
%                   or
%                   numFrequencyBins x numFrames x numChannels
%
%   Output
%       Yscaled   : numFrequencyBins x numFrames x numSources
%
%   Name-Value Arguments
%       ReferenceChannel - Channel index used when reference is 3-D.

    parser = inputParser;
    parser.FunctionName = "OnlineBSStool.postprocessing.applyProjectionBack";
    addRequired(parser, "Y", @(v) isnumeric(v) && ndims(v) == 3 && ~isempty(v));
    addRequired(parser, "reference", @(v) isnumeric(v) && (ismatrix(v) || ndims(v) == 3));
    addParameter(parser, "ReferenceChannel", 1, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
    parse(parser, Y, reference, varargin{:});

    referenceChannel = parser.Results.ReferenceChannel;

    if ndims(reference) == 3
        if referenceChannel > size(reference, 3)
            error("OnlineBSStool:InvalidReferenceChannel", ...
                "ReferenceChannel exceeds the number of channels.");
        end
        referenceSignal = reference(:, :, referenceChannel);
    else
        referenceSignal = reference;
    end

    [numFrequencyBins, numFrames, numSources] = size(Y);
    if ~isequal(size(referenceSignal), [numFrequencyBins, numFrames])
        error("OnlineBSStool:ReferenceShapeMismatch", ...
            "Reference shape must match the frequency and frame dimensions of Y.");
    end

    referenceSignal = reshape(referenceSignal, numFrequencyBins, numFrames, 1);
    numerator = sum(conj(Y) .* referenceSignal, 2);
    denominator = sum(abs(Y) .^ 2, 2) + eps;
    scaling = numerator ./ denominator;
    Yscaled = Y .* scaling;
end
