function [y, info] = runOnlineIssIva(x, varargin)
%RUNONLINEISSIVA Run online ISS-IVA source separation.
%   [y, info] = OnlineBSStool.runOnlineIssIva(x, Name, Value, ...)
%   separates a mixture with OnlineIssIvaSeparator.
    %
    %   Reference
    %       T. Taniguchi, N. Ono, A. Kawamura, and S. Sagayama,
    %       "An auxiliary-function approach to online independent vector
    %       analysis for real-time blind source separation,"
    %       Proc. Hands-Free Speech Communication and Microphone Arrays,
    %       pp. 107-111, May 2014.
    %
    %       R. Scheibler, E. Bezzam, and I. Dokmanic,
    %       "Pyroomacoustics: A Python Package for Audio Room Simulation
    %       and Array Processing Algorithms,"
    %       Proc. IEEE International Conference on Acoustics, Speech and
    %       Signal Processing, pp. 351-355, Apr. 2018.
    %       doi: 10.1109/ICASSP.2018.8461310

    separator = OnlineBSStool.algorithms.OnlineIssIvaSeparator(varargin{:});
    [y, info] = separator.separate(x);
end
