classdef IssSpatialUpdate < OnlineBSStool.updateRules.SpatialUpdateBase
    %ISSSPATIALUPDATE Iterative source steering update strategy.
    %   This strategy implements ISS1 updates from full weighted covariance
    %   tensors. One target source index updates all demixing rows.
    %
    %   Reference
    %       R. Scheibler, E. Bezzam, and I. Dokmanic,
    %       "Pyroomacoustics: A Python Package for Audio Room Simulation
    %       and Array Processing Algorithms,"
    %       Proc. IEEE International Conference on Acoustics, Speech and
    %       Signal Processing, pp. 351-355, Apr. 2018.
    %       doi: 10.1109/ICASSP.2018.8461310

    properties (Access = private)
        DenominatorState double = double.empty(0, 0)
    end

    methods
        function resetState(obj, varargin)
            %#ok<INUSD>
            obj.DenominatorState = double.empty(0, 0);
        end

        function demixingMatrix = update(~, demixingMatrix, covarianceState, sourceIndex, epsilon)
            covarianceTensors = localEnsureFullCovariance(covarianceState);
            [numSources, ~, numFrequencyBins] = size(demixingMatrix);

            for frequencyIndex = 1:numFrequencyBins
                targetRow = demixingMatrix(sourceIndex, :, frequencyIndex);

                for rowIndex = 1:numSources
                    covarianceSlice = covarianceTensors(:, :, frequencyIndex, rowIndex);
                    numerator = demixingMatrix(rowIndex, :, frequencyIndex) * covarianceSlice * targetRow';
                    denominator = targetRow * covarianceSlice * targetRow';
                    safeDenominator = max(real(denominator), epsilon);

                    if rowIndex == sourceIndex
                        coefficient = 1 - 1 / sqrt(safeDenominator);
                    else
                        coefficient = numerator / safeDenominator;
                    end

                    demixingMatrix(rowIndex, :, frequencyIndex) = ...
                        demixingMatrix(rowIndex, :, frequencyIndex) - coefficient * targetRow;
                end
            end
        end

        function [demixingMatrix, estimatedFrame] = updateTracking(obj, demixingMatrix, covarianceState, sourceIndex, epsilon, context)
            currentY = context.CurrentY;
            sourceModel = context.SourceModel;
            forgettingFactor = context.ForgettingFactor;

            [numSources, numFrequencyBins] = size(currentY);
            obj.ensureTrackingState(demixingMatrix, covarianceState, sourceIndex, epsilon);

            targetEstimate = currentY(sourceIndex, :);
            targetDenominator = max(obj.DenominatorState(sourceIndex, :), epsilon);
            denominator = forgettingFactor * (obj.DenominatorState ./ targetDenominator) + ...
                (1 - forgettingFactor) * (abs(targetEstimate) .^ 2 ./ sourceModel);
            denominator = max(real(denominator), epsilon);

            numerator = (1 - forgettingFactor) * (currentY .* conj(targetEstimate)) ./ sourceModel;
            v = -numerator ./ denominator;
            v(sourceIndex, :) = 1 ./ sqrt(denominator(sourceIndex, :)) - 1;

            for frequencyIndex = 1:numFrequencyBins
                targetRow = demixingMatrix(sourceIndex, :, frequencyIndex);
                demixingMatrix(:, :, frequencyIndex) = demixingMatrix(:, :, frequencyIndex) + ...
                    v(:, frequencyIndex) * targetRow;
            end

            estimatedFrame = currentY + v .* targetEstimate;
            obj.DenominatorState = denominator;
        end
    end

    methods (Access = private)
        function ensureTrackingState(obj, demixingMatrix, covarianceState, sourceIndex, epsilon)
            [numSources, ~, numFrequencyBins] = size(demixingMatrix);
            if isequal(size(obj.DenominatorState), [numSources, numFrequencyBins])
                return;
            end

            denominator = zeros(numSources, numFrequencyBins);
            for frequencyIndex = 1:numFrequencyBins
                targetRow = demixingMatrix(sourceIndex, :, frequencyIndex);
                for rowIndex = 1:numSources
                    covarianceSlice = covarianceState(:, :, frequencyIndex, rowIndex);
                    denominator(rowIndex, frequencyIndex) = real(targetRow * covarianceSlice * targetRow');
                end
            end
            obj.DenominatorState = max(denominator, epsilon);
        end
    end
end

function covarianceTensors = localEnsureFullCovariance(covarianceState)
    if ndims(covarianceState) ~= 4
        error("OnlineBSStool:InvalidCovarianceState", ...
            "IssSpatialUpdate requires a 4-D covariance tensor stack.");
    end
    covarianceTensors = covarianceState;
end
