function [y, info] = runAuxIva(x, varargin)
%RUNAUXIVA Run batch AuxIVA source separation.
%   [y, info] = OnlineBSStool.runAuxIva(x, Name, Value, ...)
%   separates a time-domain or time-frequency-domain mixture.

    separator = OnlineBSStool.algorithms.AuxIvaSeparator(varargin{:});
    [y, info] = separator.separate(x);
end

