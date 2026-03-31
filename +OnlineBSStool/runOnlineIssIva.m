function [y, info] = runOnlineIssIva(x, varargin)
%RUNONLINEISSIVA Run online ISS-IVA source separation.
%   [y, info] = OnlineBSStool.runOnlineIssIva(x, Name, Value, ...)
%   separates a mixture with OnlineIssIvaSeparator.

    separator = OnlineBSStool.algorithms.OnlineIssIvaSeparator(varargin{:});
    [y, info] = separator.separate(x);
end
