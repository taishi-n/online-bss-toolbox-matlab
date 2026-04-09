classdef OnlineAuxIvaSeparator < OnlineBSStool.algorithms.BaseSeparator
    %ONLINEAUXIVASEPARATOR Online AuxIVA separator.
    %   separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator(Name, Value, ...)
    %   constructs a minimal online AuxIVA implementation for determined
    %   mixtures where the number of channels equals the number of sources.
    %
    %   Reference
    %       T. Taniguchi, N. Ono, A. Kawamura, and S. Sagayama,
    %       "An auxiliary-function approach to online independent vector
    %       analysis for real-time blind source separation,"
    %       Proc. Hands-Free Speech Communication and Microphone Arrays,
    %       pp. 107-111, May 2014.

    properties
        ForgettingFactor (1, 1) double = 0.96
        Epsilon (1, 1) double = 1e-8
        NumPasses (1, 1) double = 1
        CovarianceScale (1, 1) double = 1.0e-6
        ApplyProjectionBack (1, 1) logical = true
        ReturnFrequencyDomain (1, 1) logical = false
    end

    properties (SetAccess = private)
        SourceModelStrategy
        SpatialUpdateStrategy
    end

    methods
        function obj = OnlineAuxIvaSeparator(varargin)
            obj@OnlineBSStool.algorithms.BaseSeparator();

            parser = inputParser;
            parser.KeepUnmatched = true;
            addParameter(parser, "ForgettingFactor", obj.ForgettingFactor, @(v) isnumeric(v) && isscalar(v) && v > 0 && v <= 1);
            addParameter(parser, "Epsilon", obj.Epsilon, @(v) isnumeric(v) && isscalar(v) && v > 0);
            addParameter(parser, "NumPasses", obj.NumPasses, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "CovarianceScale", obj.CovarianceScale, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0);
            addParameter(parser, "ApplyProjectionBack", obj.ApplyProjectionBack, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "ReturnFrequencyDomain", obj.ReturnFrequencyDomain, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "SourceModel", "gauss", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SourceModelBase"));
            addParameter(parser, "SpatialUpdate", "ip1", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SpatialUpdateBase"));
            parse(parser, varargin{:});

            obj.parseBaseParameters(varargin{:});
            obj.ForgettingFactor = parser.Results.ForgettingFactor;
            obj.Epsilon = parser.Results.Epsilon;
            obj.NumPasses = parser.Results.NumPasses;
            obj.CovarianceScale = parser.Results.CovarianceScale;
            obj.ApplyProjectionBack = logical(parser.Results.ApplyProjectionBack);
            obj.ReturnFrequencyDomain = logical(parser.Results.ReturnFrequencyDomain);
            obj.SourceModelStrategy = obj.createSourceModelStrategy(parser.Results.SourceModel);
            obj.SpatialUpdateStrategy = obj.createSpatialUpdateStrategy(parser.Results.SpatialUpdate);
        end

        function [y, info] = separate(obj, x)
            inputDomain = obj.resolveInputDomain(x);
            obj.validateInput(x, inputDomain);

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
                "Algorithm", "onlineAuxIva", ...
                "EffectiveInputDomain", inputDomain, ...
                "DemixingMatrix", demixingMatrix, ...
                "Convergence", convergence, ...
                "ForgettingFactor", obj.ForgettingFactor, ...
                "CovarianceScale", obj.CovarianceScale, ...
                "SourceModel", obj.SourceModelStrategy.getName(), ...
                "SpatialUpdate", obj.SpatialUpdateStrategy.getName(), ...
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

            for frameIndex = 1:numFrames
                frameSpectrum = Xworking(:, :, frameIndex);
                outerProducts = computeOuterProducts(frameSpectrum);

                for passIndex = 1:obj.NumPasses
                    currentY = applyDemixing(W, frameSpectrum);
                    sourceModel = obj.SourceModelStrategy.compute(currentY, obj.Epsilon);

                    for sourceIndex = 1:obj.NumSources
                        covarianceSlice = covarianceTensors(:, :, :, sourceIndex);
                        covarianceSlice = obj.ForgettingFactor * covarianceSlice + ...
                            (1 - obj.ForgettingFactor) * ...
                            (outerProducts / sourceModel(sourceIndex));
                        covarianceTensors(:, :, :, sourceIndex) = covarianceSlice;
                        W = obj.SpatialUpdateStrategy.update(W, covarianceTensors, sourceIndex, obj.Epsilon);
                    end
                end

                currentY = applyDemixing(W, frameSpectrum);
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
