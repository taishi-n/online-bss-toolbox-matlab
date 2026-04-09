classdef OnlineIssIvaSeparator < OnlineBSStool.algorithms.OnlineAuxIvaSeparator
    %ONLINEISSIVASEPARATOR Online AuxIVA with ISS1 spatial updates by default.
    %   separator = OnlineBSStool.algorithms.OnlineIssIvaSeparator(Name, Value, ...)
    %   constructs an online AuxIVA separator that defaults to ISS1.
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

    methods
        function obj = OnlineIssIvaSeparator(varargin)
            if ~localHasName(varargin, "SpatialUpdate")
                varargin = [varargin, {"SpatialUpdate", "iss1"}];
            end
            obj@OnlineBSStool.algorithms.OnlineAuxIvaSeparator(varargin{:});
        end
    end
end

function tf = localHasName(nameValueArguments, targetName)
    tf = false;
    for index = 1:2:numel(nameValueArguments)
        currentName = nameValueArguments{index};
        if (ischar(currentName) || isstring(currentName)) && strcmpi(string(currentName), string(targetName))
            tf = true;
            return;
        end
    end
end
