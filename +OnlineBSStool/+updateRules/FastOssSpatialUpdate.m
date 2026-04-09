classdef FastOssSpatialUpdate < OnlineBSStool.updateRules.SpatialUpdateBase
    %FASTOSSSPATIALUPDATE FastOSS1 tracking strategy with explicit Q updates.
    %   This strategy keeps the target-column transform Q and reconstructs
    %   the equivalent demixing matrix from the tracking-start demix.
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
        QState double = double.empty(0, 0)
        BaseDemixingMatrix double = double.empty(0, 0, 0)
    end

    methods
        function resetState(obj, varargin)
            %#ok<INUSD>
            obj.DenominatorState = double.empty(0, 0);
            obj.QState = double.empty(0, 0);
            obj.BaseDemixingMatrix = double.empty(0, 0, 0);
        end

        function demixingMatrix = update(~, demixingMatrix, ~, ~, ~)
            error("OnlineBSStool:TrackingOnlyStrategy", ...
                "FastOssSpatialUpdate is intended for OnlineSourceTrackingSeparator.");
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

            obj.QState = obj.QState + v .* obj.QState(sourceIndex, :);
            estimatedFrame = currentY + v .* targetEstimate;
            obj.DenominatorState = denominator;

            for frequencyIndex = 1:numFrequencyBins
                baseDemix = obj.BaseDemixingMatrix(:, :, frequencyIndex);
                targetRow = baseDemix(sourceIndex, :);
                demixFrequency = baseDemix;
                demixFrequency(sourceIndex, :) = obj.QState(sourceIndex, frequencyIndex) * targetRow;

                for rowIndex = 1:numSources
                    if rowIndex == sourceIndex
                        continue;
                    end
                    demixFrequency(rowIndex, :) = baseDemix(rowIndex, :) + ...
                        obj.QState(rowIndex, frequencyIndex) * targetRow;
                end

                demixingMatrix(:, :, frequencyIndex) = demixFrequency;
            end
        end
    end

    methods (Access = private)
        function ensureInitialized(obj, demixingMatrix, covarianceState, sourceIndex, epsilon)
            [numSources, ~, numFrequencyBins] = size(demixingMatrix);
            if isequal(size(obj.DenominatorState), [numSources, numFrequencyBins]) && ...
                    isequal(size(obj.QState), [numSources, numFrequencyBins]) && ...
                    isequal(size(obj.BaseDemixingMatrix), size(demixingMatrix))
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
            obj.QState = zeros(numSources, numFrequencyBins);
            obj.QState(sourceIndex, :) = 1;
            obj.BaseDemixingMatrix = demixingMatrix;
        end
    end
end
