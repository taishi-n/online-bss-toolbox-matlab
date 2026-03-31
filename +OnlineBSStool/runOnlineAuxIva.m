function [y, info] = runOnlineAuxIva(x, varargin)
%RUNONLINEAUXIVA Run online AuxIVA source separation.
%   [y, info] = OnlineBSStool.runOnlineAuxIva(x, Name, Value, ...)
%   separates a time-domain or time-frequency-domain mixture.
%
%   Input signal shape conventions
%       Time domain:           numSamples x numChannels
%       Time-frequency domain: numFrequencyBins x numFrames x numChannels
%
%   Output signal shape conventions
%       Time domain:           numSamples x numSources
%       Time-frequency domain: numFrequencyBins x numFrames x numSources
%
%   Example
%       [y, info] = OnlineBSStool.runOnlineAuxIva(x, ...
%           "NumSources", 2, ...
%           "WindowLength", 1024, ...
%           "HopLength", 256);

    separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator(varargin{:});
    [y, info] = separator.separate(x);
end

