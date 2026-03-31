% OnlineBSStool
% Online Blind Source Separation Toolbox for MATLAB.
%
% Overview
%   OnlineBSStool provides a modular research-oriented toolbox for online
%   blind source separation in the time-frequency domain.
%
% Public Functions
%   OnlineBSStool.runOnlineAuxIva - Run online AuxIVA on a mixture.
%   OnlineBSStool.runOnlineIssIva - Run online ISS-IVA on a mixture.
%   OnlineBSStool.runOnlineSourceTracking - Run online source tracking.
%   OnlineBSStool.runAuxIva       - Run batch AuxIVA on a mixture.
%   OnlineBSStool.separateSources - Dispatch to a named separator.
%   OnlineBSStool.version         - Return toolbox version information.
%
% Representative Classes
%   OnlineBSStool.algorithms.OnlineAuxIvaSeparator
%   OnlineBSStool.algorithms.OnlineIssIvaSeparator
%   OnlineBSStool.algorithms.OnlineSourceTrackingSeparator
%   OnlineBSStool.algorithms.AuxIvaSeparator
%   OnlineBSStool.algorithms.BaseSeparator
%   OnlineBSStool.updateRules.GaussSourceModel
%   OnlineBSStool.updateRules.IpSpatialUpdate
%
% Signal Shape Conventions
%   Time-domain signals:
%       numSamples x numChannels
%   Time-frequency signals:
%       numFrequencyBins x numFrames x numChannels
%
% Examples
%   See the scripts in the examples folder:
%       examples/gettingStarted.m
%       examples/runOnlineAuxIvaExample.m
%
% Copyright 2026
