classdef GaussSourceModel < OnlineBSStool.updateRules.SourceModelBase
    %GAUSSSOURCEMODEL Gauss source-model strategy for AuxIVA-style updates.
    %   The source model is the average power across frequency bins.
    %
    %   Reference
    %       T. Taniguchi, N. Ono, A. Kawamura, and S. Sagayama,
    %       "An auxiliary-function approach to online independent vector
    %       analysis for real-time blind source separation,"
    %       Proc. Hands-Free Speech Communication and Microphone Arrays,
    %       pp. 107-111, May 2014.
    %
    %       N. Ono, "Stable and fast update rules for independent vector
    %       analysis based on auxiliary function technique,"
    %       Proc. IEEE Workshop on Applications of Signal Processing to
    %       Audio and Acoustics, pp. 189-192, Oct. 2011.
    %       doi: 10.1109/ASPAA.2011.6082320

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
