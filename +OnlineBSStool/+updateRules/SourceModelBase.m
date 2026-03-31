classdef (Abstract) SourceModelBase < handle
    %SOURCEMODELBASE Abstract strategy for AuxIVA source-model updates.
    %   Source-model strategies map separated spectra to positive source
    %   model values used in weighted covariance calculations.

    methods (Abstract)
        sourceModel = compute(obj, estimated, epsilon)
    end

    methods
        function name = getName(obj)
            classParts = split(string(class(obj)), ".");
            name = classParts(end);
        end
    end
end
