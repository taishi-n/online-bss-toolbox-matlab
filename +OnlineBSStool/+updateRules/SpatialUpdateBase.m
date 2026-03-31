classdef (Abstract) SpatialUpdateBase < handle
    %SPATIALUPDATEBASE Abstract strategy for demixing-matrix updates.
    %   Spatial update strategies update one demixing row or one demixing
    %   group from weighted covariance statistics.

    methods (Abstract)
        demixingMatrix = update(obj, demixingMatrix, covarianceState, sourceIndex, epsilon)
    end

    methods
        function resetState(~, varargin)
            %#ok<INUSD>
        end

        function [demixingMatrix, estimatedFrame] = updateTracking(obj, demixingMatrix, covarianceState, sourceIndex, epsilon, context)
            %#ok<INUSD>
            demixingMatrix = obj.update(demixingMatrix, covarianceState, sourceIndex, epsilon);
            estimatedFrame = [];
        end

        function name = getName(obj)
            classParts = split(string(class(obj)), ".");
            name = classParts(end);
        end
    end
end
