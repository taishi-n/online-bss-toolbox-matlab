classdef GaussSourceModel < OnlineBSStool.updateRules.SourceModelBase
    %GAUSSSOURCEMODEL Gauss source-model strategy for AuxIVA-style updates.
    %   The source model is the average power across frequency bins.

    methods
        function sourceModel = compute(~, estimated, epsilon)
            narginchk(2, 3);
            if nargin < 3 || isempty(epsilon)
                epsilon = eps;
            end

            switch ndims(estimated)
                case 2
                    numFrequencyBins = size(estimated, 2);
                    sourceModel = sum(abs(estimated) .^ 2, 2) / numFrequencyBins;
                case 3
                    numSources = size(estimated, 1);
                    numFrames = size(estimated, 2);
                    numFrequencyBins = size(estimated, 3);
                    sourcePower = reshape(sum(abs(estimated) .^ 2, 3), numSources, numFrames).';
                    sourceModel = sourcePower / numFrequencyBins;
                otherwise
                    error("OnlineBSStool:UnsupportedEstimateShape", ...
                        "Estimated spectra must be 2-D or 3-D.");
            end

            sourceModel = max(real(sourceModel), epsilon);
        end
    end
end
