function [y, info] = runOnlineSourceTracking(x, varargin)
%RUNONLINESOURCETRACKING Run online source tracking on a mixture.
%   [y, info] = OnlineBSStool.runOnlineSourceTracking(x, Name, Value, ...)
%   performs online separation first and then target-focused tracking.
    %
    %   Reference
    %       T. Nakashima, R. Ikeshita, N. Ono, S. Araki, and T. Nakatani,
    %       "Fast Online Source Steering Algorithm for Tracking Single
    %       Moving Source Using Online Independent Vector Analysis,"
    %       Proc. IEEE International Conference on Acoustics, Speech and
    %       Signal Processing, Jun. 2023.
    %       doi: 10.1109/ICASSP49357.2023.10094962

    separator = OnlineBSStool.algorithms.OnlineSourceTrackingSeparator(varargin{:});
    [y, info] = separator.separate(x);
end
