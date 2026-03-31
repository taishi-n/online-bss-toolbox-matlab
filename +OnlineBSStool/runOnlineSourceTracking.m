function [y, info] = runOnlineSourceTracking(x, varargin)
%RUNONLINESOURCETRACKING Run online source tracking on a mixture.
%   [y, info] = OnlineBSStool.runOnlineSourceTracking(x, Name, Value, ...)
%   performs online separation first and then target-focused tracking.

    separator = OnlineBSStool.algorithms.OnlineSourceTrackingSeparator(varargin{:});
    [y, info] = separator.separate(x);
end
