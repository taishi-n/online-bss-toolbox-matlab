classdef OnlineSourceTrackingSeparator < OnlineBSStool.algorithms.BaseSeparator
    %ONLINESOURCETRACKINGSEPARATOR Online source tracking with switchable strategies.
    %   This separator first performs standard online separation, then
    %   switches to a target-focused tracking update after TrackingStartFrame.
    %
    %   Reference
    %       T. Taniguchi, N. Ono, A. Kawamura, and S. Sagayama,
    %       "An auxiliary-function approach to online independent vector
    %       analysis for real-time blind source separation,"
    %       Proc. Hands-Free Speech Communication and Microphone Arrays,
    %       pp. 107-111, May 2014.
    %
    %       T. Nakashima, R. Ikeshita, N. Ono, S. Araki, and T. Nakatani,
    %       "Fast Online Source Steering Algorithm for Tracking Single
    %       Moving Source Using Online Independent Vector Analysis,"
    %       Proc. IEEE International Conference on Acoustics, Speech and
    %       Signal Processing, Jun. 2023.
    %       doi: 10.1109/ICASSP49357.2023.10094962

    properties
        ForgettingFactor (1, 1) double = 0.99
        Epsilon (1, 1) double = 1e-8
        NumPasses (1, 1) double = 1
        CovarianceScale (1, 1) double = 1.0e-6
        ApplyProjectionBack (1, 1) logical = true
        ReturnFrequencyDomain (1, 1) logical = false
        TrackingStartFrame (1, 1) double = 2
        TargetSourceIndex (1, 1) double = 1
    end

    properties (SetAccess = private)
        SourceModelStrategy
        SeparationSpatialUpdateStrategy
        TrackingSpatialUpdateStrategy
    end

    methods
        function obj = OnlineSourceTrackingSeparator(varargin)
            obj@OnlineBSStool.algorithms.BaseSeparator();

            parser = inputParser;
            parser.KeepUnmatched = true;
            addParameter(parser, "ForgettingFactor", obj.ForgettingFactor, @(v) isnumeric(v) && isscalar(v) && v > 0 && v <= 1);
            addParameter(parser, "Epsilon", obj.Epsilon, @(v) isnumeric(v) && isscalar(v) && v > 0);
            addParameter(parser, "NumPasses", obj.NumPasses, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "CovarianceScale", obj.CovarianceScale, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0);
            addParameter(parser, "ApplyProjectionBack", obj.ApplyProjectionBack, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "ReturnFrequencyDomain", obj.ReturnFrequencyDomain, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "TrackingStartFrame", obj.TrackingStartFrame, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v >= 1 && floor(v) == v);
            addParameter(parser, "TargetSourceIndex", obj.TargetSourceIndex, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v >= 1 && floor(v) == v);
            addParameter(parser, "SourceModel", "gauss", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SourceModelBase"));
            addParameter(parser, "SeparationSpatialUpdate", "ip1", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SpatialUpdateBase"));
            addParameter(parser, "TrackingSpatialUpdate", "iss1", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SpatialUpdateBase"));
            parse(parser, varargin{:});

            obj.parseBaseParameters(varargin{:});
            obj.ForgettingFactor = parser.Results.ForgettingFactor;
            obj.Epsilon = parser.Results.Epsilon;
            obj.NumPasses = parser.Results.NumPasses;
            obj.CovarianceScale = parser.Results.CovarianceScale;
            obj.ApplyProjectionBack = logical(parser.Results.ApplyProjectionBack);
            obj.ReturnFrequencyDomain = logical(parser.Results.ReturnFrequencyDomain);
            obj.TrackingStartFrame = parser.Results.TrackingStartFrame;
            obj.TargetSourceIndex = parser.Results.TargetSourceIndex;
            obj.SourceModelStrategy = obj.createSourceModelStrategy(parser.Results.SourceModel);
            obj.SeparationSpatialUpdateStrategy = obj.createSpatialUpdateStrategy(parser.Results.SeparationSpatialUpdate);
            obj.TrackingSpatialUpdateStrategy = obj.createSpatialUpdateStrategy(parser.Results.TrackingSpatialUpdate);
        end

        function [y, info] = separate(obj, x)
            inputDomain = obj.resolveInputDomain(x);
            obj.validateInput(x, inputDomain);

            if obj.TargetSourceIndex > obj.NumSources
                error("OnlineBSStool:InvalidTargetSourceIndex", ...
                    "TargetSourceIndex exceeds NumSources.");
            end

            if inputDomain == "time"
                [X, stftInfo] = OnlineBSStool.transforms.forwardStft(x, ...
                    "WindowLength", obj.WindowLength, ...
                    "HopLength", obj.HopLength, ...
                    "FftLength", obj.FftLength, ...
                    "Window", obj.AnalysisWindow);
                outputLength = size(x, 1);
            else
                X = x;
                stftInfo = struct();
                outputLength = [];
            end

            [Y, demixingMatrix, convergence] = obj.separateFrequencyDomain(X);

            if inputDomain == "time" && ~obj.ReturnFrequencyDomain
                y = OnlineBSStool.transforms.inverseStft(Y, ...
                    "WindowLength", obj.WindowLength, ...
                    "HopLength", obj.HopLength, ...
                    "FftLength", obj.FftLength, ...
                    "Window", obj.SynthesisWindow, ...
                    "OutputLength", outputLength);
            else
                y = Y;
            end

            info = obj.buildInfoStruct( ...
                "Algorithm", "onlineSourceTracking", ...
                "EffectiveInputDomain", inputDomain, ...
                "DemixingMatrix", demixingMatrix, ...
                "Convergence", convergence, ...
                "ForgettingFactor", obj.ForgettingFactor, ...
                "CovarianceScale", obj.CovarianceScale, ...
                "TrackingStartFrame", obj.TrackingStartFrame, ...
                "TargetSourceIndex", obj.TargetSourceIndex, ...
                "SourceModel", obj.SourceModelStrategy.getName(), ...
                "SeparationSpatialUpdate", obj.SeparationSpatialUpdateStrategy.getName(), ...
                "TrackingSpatialUpdate", obj.TrackingSpatialUpdateStrategy.getName(), ...
                "NumFrames", size(X, 2), ...
                "NumFrequencyBins", size(X, 1), ...
                "StftInfo", stftInfo);
        end
    end

    methods (Access = private)
        function [Y, W, convergence] = separateFrequencyDomain(obj, X)
            [numFrequencyBins, numFrames, numChannels] = size(X);
            Xworking = permute(X, [3, 1, 2]);
            W = repmat(eye(numChannels), 1, 1, numFrequencyBins);
            covarianceTensors = repmat(eye(numChannels) * obj.CovarianceScale, ...
                1, 1, numFrequencyBins, obj.NumSources);
            Yworking = zeros(obj.NumSources, numFrequencyBins, numFrames, "like", Xworking);
            convergence = zeros(numFrames, 1);
            obj.SeparationSpatialUpdateStrategy.resetState();
            obj.TrackingSpatialUpdateStrategy.resetState();

            for frameIndex = 1:numFrames
                frameSpectrum = Xworking(:, :, frameIndex);
                outerProducts = computeOuterProducts(frameSpectrum);

                for passIndex = 1:obj.NumPasses
                    currentY = applyDemixing(W, frameSpectrum);
                    sourceModel = obj.SourceModelStrategy.compute(currentY, obj.Epsilon);

                    for sourceIndex = 1:obj.NumSources
                        covarianceSlice = covarianceTensors(:, :, :, sourceIndex);
                        covarianceSlice = obj.ForgettingFactor * covarianceSlice + ...
                            (1 - obj.ForgettingFactor) * (outerProducts / sourceModel(sourceIndex));
                        covarianceTensors(:, :, :, sourceIndex) = covarianceSlice;
                    end

                    if frameIndex < obj.TrackingStartFrame
                        for sourceIndex = 1:obj.NumSources
                            W = obj.SeparationSpatialUpdateStrategy.update(W, covarianceTensors, sourceIndex, obj.Epsilon);
                        end
                        trackedY = [];
                    else
                        context = struct( ...
                            "CurrentY", currentY, ...
                            "SourceModel", sourceModel, ...
                            "ForgettingFactor", obj.ForgettingFactor);
                        [W, trackedY] = obj.TrackingSpatialUpdateStrategy.updateTracking( ...
                            W, covarianceTensors, obj.TargetSourceIndex, obj.Epsilon, context);
                    end
                end

                if frameIndex >= obj.TrackingStartFrame && ~isempty(trackedY)
                    currentY = trackedY;
                else
                    currentY = applyDemixing(W, frameSpectrum);
                end
                if obj.ApplyProjectionBack
                    currentY = applyFramewiseProjectionBack(currentY, W, obj.ReferenceChannel);
                end
                Yworking(:, :, frameIndex) = currentY;
                sourceNorms = sqrt(sum(abs(currentY) .^ 2, 2) + obj.Epsilon);
                convergence(frameIndex) = mean(sourceNorms);
            end

            Y = permute(Yworking, [2, 3, 1]);

            function yFrame = applyDemixing(Wlocal, xFrame)
                xPages = reshape(xFrame, numChannels, 1, numFrequencyBins);
                yPages = pagemtimes(Wlocal, xPages);
                yFrame = reshape(yPages, obj.NumSources, numFrequencyBins);
            end

            function yFrameScaled = applyFramewiseProjectionBack(yFrame, Wlocal, referenceChannel)
                identityPages = repmat(eye(numChannels), 1, 1, numFrequencyBins);
                mixingPages = pagemldivide(Wlocal, identityPages);
                scale = reshape(mixingPages(referenceChannel, :, :), obj.NumSources, numFrequencyBins);
                yFrameScaled = yFrame .* scale;
            end

            function outerPages = computeOuterProducts(xFrame)
                xPages = reshape(xFrame, numChannels, 1, numFrequencyBins);
                outerPages = pagemtimes(xPages, "none", xPages, "ctranspose");
            end
        end
    end
end
