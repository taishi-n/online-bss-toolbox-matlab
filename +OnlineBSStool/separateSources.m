function [y, info] = separateSources(x, algorithmName, varargin)
%SEPARATESOURCES Separate sources using a named algorithm.
%   [y, info] = OnlineBSStool.separateSources(x, algorithmName, Name, Value, ...)
%   dispatches to one of the toolbox separators.
%
%   Supported algorithm names
%       "onlineAuxIva"
%       "onlineIssIva"
%       "onlineSourceTracking"
%       "auxIva"
%
%   Example
%       [y, info] = OnlineBSStool.separateSources(x, "onlineAuxIva", ...
%           "WindowLength", 1024, ...
%           "HopLength", 256);

    algorithmKey = lower(erase(string(algorithmName), ["-", "_", " "]));

    switch algorithmKey
        case "onlineauxiva"
            [y, info] = OnlineBSStool.runOnlineAuxIva(x, varargin{:});
        case "onlineissiva"
            [y, info] = OnlineBSStool.runOnlineIssIva(x, varargin{:});
        case "onlinesourcetracking"
            [y, info] = OnlineBSStool.runOnlineSourceTracking(x, varargin{:});
        case "auxiva"
            [y, info] = OnlineBSStool.runAuxIva(x, varargin{:});
        otherwise
            error("OnlineBSStool:UnknownAlgorithm", ...
                "Unsupported algorithm name: %s", string(algorithmName));
    end
end
