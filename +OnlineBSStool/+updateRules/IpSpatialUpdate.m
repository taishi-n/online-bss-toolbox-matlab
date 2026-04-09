classdef IpSpatialUpdate < OnlineBSStool.updateRules.SpatialUpdateBase
    %IPSPATIALUPDATE Iterative projection update strategy for AuxIVA.
    %   This strategy implements one-row IP1 updates.
    %
    %   Reference
    %       N. Ono, "Stable and fast update rules for independent vector
    %       analysis based on auxiliary function technique,"
    %       Proc. IEEE Workshop on Applications of Signal Processing to
    %       Audio and Acoustics, pp. 189-192, Oct. 2011.
    %       doi: 10.1109/ASPAA.2011.6082320

    methods
        function demixingMatrix = update(~, demixingMatrix, covarianceState, sourceIndex, epsilon)
            [numChannels, ~, numFrequencyBins] = size(demixingMatrix);
            covarianceSlice = localExtractSlice(covarianceState, sourceIndex);

            unitVector = zeros(numChannels, 1);
            unitVector(sourceIndex) = 1;
            rightHandSide = repmat(unitVector, 1, 1, numFrequencyBins);
            updatePages = pagemldivide(pagemtimes(demixingMatrix, covarianceSlice), rightHandSide);
            demixingVectorPages = conj(updatePages);
            normalizationPages = pagemtimes( ...
                permute(updatePages, [2, 1, 3]), ...
                pagemtimes(covarianceSlice, demixingVectorPages));
            normalizers = sqrt(max(real(reshape(normalizationPages, 1, numFrequencyBins)), epsilon));
            validMask = isfinite(normalizers);
            normalizedUpdates = demixingVectorPages ./ reshape(normalizers, 1, 1, numFrequencyBins);

            for frequencyIndex = 1:numFrequencyBins
                if validMask(frequencyIndex)
                    demixingMatrix(sourceIndex, :, frequencyIndex) = ...
                        transpose(normalizedUpdates(:, 1, frequencyIndex));
                end
            end
        end
    end
end

function covarianceSlice = localExtractSlice(covarianceState, sourceIndex)
    if ndims(covarianceState) == 3
        covarianceSlice = covarianceState;
    elseif ndims(covarianceState) == 4
        covarianceSlice = covarianceState(:, :, :, sourceIndex);
    else
        error("OnlineBSStool:InvalidCovarianceState", ...
            "Covariance state must be 3-D or 4-D for IpSpatialUpdate.");
    end
end
