classdef OnlineIssIvaSeparator < OnlineBSStool.algorithms.OnlineAuxIvaSeparator
    %ONLINEISSIVASEPARATOR Online AuxIVA with ISS1 spatial updates by default.
    %   separator = OnlineBSStool.algorithms.OnlineIssIvaSeparator(Name, Value, ...)
    %   constructs an online AuxIVA separator that defaults to ISS1.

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
