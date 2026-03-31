classdef LaplaceSourceModel < OnlineBSStool.updateRules.SourceModelBase
    %LAPLACESOURCEMODEL Laplace source-model strategy for AuxIVA-style updates.
    %   The source model is twice the l2 norm across frequency bins.

    methods
        function sourceModel = compute(~, estimated, epsilon)
            narginchk(2, 3);
            if nargin < 3 || isempty(epsilon)
                epsilon = eps;
            end

            switch ndims(estimated)
                case 2
                    sourceModel = 2 * sqrt(sum(abs(estimated) .^ 2, 2));
                case 3
                    numSources = size(estimated, 1);
                    numFrames = size(estimated, 2);
                    sourceNorm = reshape(sum(abs(estimated) .^ 2, 3), numSources, numFrames).';
                    sourceModel = 2 * sqrt(sourceNorm);
                otherwise
                    error("OnlineBSStool:UnsupportedEstimateShape", ...
                        "Estimated spectra must be 2-D or 3-D.");
            end

            sourceModel = max(real(sourceModel), epsilon);
        end
    end
end
