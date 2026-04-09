classdef OssSpatialUpdate < OnlineBSStool.updateRules.SpatialUpdateBase
    %OSSSPATIALUPDATE Online source steering update for one-source tracking.
    %   This strategy is intended for tracking-mode updates and maintains
    %   the recursive denominator state used by OSS1.
    %
    %   Reference
    %       T. Nakashima, R. Ikeshita, N. Ono, S. Araki, and T. Nakatani,
    %       "Fast Online Source Steering Algorithm for Tracking Single
    %       Moving Source Using Online Independent Vector Analysis,"
    %       Proc. IEEE International Conference on Acoustics, Speech and
    %       Signal Processing, Jun. 2023.
    %       doi: 10.1109/ICASSP49357.2023.10094962

    properties (Access = private)
        DenominatorState double = double.empty(0, 0)
    end

    methods
        function resetState(obj, varargin)
            %#ok<INUSD>
            obj.DenominatorState = double.empty(0, 0);
        end

        function demixingMatrix = update(~, demixingMatrix, ~, ~, ~)
            error("OnlineBSStool:TrackingOnlyStrategy", ...
                "OssSpatialUpdate is intended for OnlineSourceTrackingSeparator.");
        end

        function [demixingMatrix, estimatedFrame] = updateTracking(obj, demixingMatrix, covarianceState, sourceIndex, epsilon, context)
            currentY = context.CurrentY;
            sourceModel = context.SourceModel;
            forgettingFactor = context.ForgettingFactor;

            [numSources, numFrequencyBins] = size(currentY);
            obj.ensureInitialized(demixingMatrix, covarianceState, sourceIndex, epsilon);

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
        function ensureInitialized(obj, demixingMatrix, covarianceState, sourceIndex, epsilon)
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
