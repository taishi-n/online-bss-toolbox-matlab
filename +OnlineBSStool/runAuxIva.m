function [y, info] = runAuxIva(x, varargin)
%RUNAUXIVA Run batch AuxIVA source separation.
%   [y, info] = OnlineBSStool.runAuxIva(x, Name, Value, ...)
%   separates a time-domain or time-frequency-domain mixture.
    %
    %   Reference
    %       N. Ono, "Stable and fast update rules for independent vector
    %       analysis based on auxiliary function technique,"
    %       Proc. IEEE Workshop on Applications of Signal Processing to
    %       Audio and Acoustics, pp. 189-192, Oct. 2011.
    %       doi: 10.1109/ASPAA.2011.6082320

    separator = OnlineBSStool.algorithms.AuxIvaSeparator(varargin{:});
    [y, info] = separator.separate(x);
end
