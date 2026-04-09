classdef AuxIvaSeparator < OnlineBSStool.algorithms.BaseSeparator
    %AUXIVASEPARATOR Batch AuxIVA separator.
    %   separator = OnlineBSStool.algorithms.AuxIvaSeparator(Name, Value, ...)
    %   constructs a minimal batch AuxIVA implementation for determined
    %   mixtures where the number of channels equals the number of sources.
    %
    %   Reference
    %       N. Ono, "Stable and fast update rules for independent vector
    %       analysis based on auxiliary function technique,"
    %       Proc. IEEE Workshop on Applications of Signal Processing to
    %       Audio and Acoustics, pp. 189-192, Oct. 2011.
    %       doi: 10.1109/ASPAA.2011.6082320

    properties
        NumIterations (1, 1) double = 20
        Epsilon (1, 1) double = 1e-8
        ApplyProjectionBack (1, 1) logical = true
        ReturnFrequencyDomain (1, 1) logical = false
    end

    properties (SetAccess = private)
        SourceModelStrategy
        SpatialUpdateStrategy
    end

    methods
        function obj = AuxIvaSeparator(varargin)
            obj@OnlineBSStool.algorithms.BaseSeparator();

            parser = inputParser;
            parser.KeepUnmatched = true;
            addParameter(parser, "NumIterations", obj.NumIterations, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "Epsilon", obj.Epsilon, @(v) isnumeric(v) && isscalar(v) && v > 0);
            addParameter(parser, "ApplyProjectionBack", obj.ApplyProjectionBack, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "ReturnFrequencyDomain", obj.ReturnFrequencyDomain, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "SourceModel", "gauss", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SourceModelBase"));
            addParameter(parser, "SpatialUpdate", "ip1", @(v) ischar(v) || isstring(v) || isa(v, "OnlineBSStool.updateRules.SpatialUpdateBase"));
            parse(parser, varargin{:});

            obj.parseBaseParameters(varargin{:});
            obj.NumIterations = parser.Results.NumIterations;
            obj.Epsilon = parser.Results.Epsilon;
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

            if obj.ApplyProjectionBack
                Y = OnlineBSStool.postprocessing.applyProjectionBack(Y, X, ...
                    "ReferenceChannel", obj.ReferenceChannel);
            end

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
                "Algorithm", "auxIva", ...
                "EffectiveInputDomain", inputDomain, ...
                "DemixingMatrix", demixingMatrix, ...
                "Convergence", convergence, ...
                "NumIterations", obj.NumIterations, ...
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
            Xworking = permute(X, [3, 2, 1]);
            W = repmat(eye(numChannels), 1, 1, numFrequencyBins);
            convergence = zeros(obj.NumIterations, 1);
            covarianceTensors = zeros(numChannels, numChannels, numFrequencyBins, obj.NumSources, "like", Xworking);

            for iterationIndex = 1:obj.NumIterations
                Yworking = applyDemixing(W, Xworking);
                sourceModel = obj.SourceModelStrategy.compute(Yworking, obj.Epsilon);
                sourceNorms = sqrt(sum(abs(Yworking) .^ 2, 3) + obj.Epsilon).';

                for sourceIndex = 1:obj.NumSources
                    weights = 1 ./ sourceModel(:, sourceIndex);
                    weightedX = Xworking .* reshape(weights.', 1, numFrames, 1);
                    covarianceTensors(:, :, :, sourceIndex) = ...
                        pagemtimes(weightedX, "none", Xworking, "ctranspose") / numFrames;
                end

                for sourceIndex = 1:obj.NumSources
                    W = obj.SpatialUpdateStrategy.update(W, covarianceTensors, sourceIndex, obj.Epsilon);
                end

                convergence(iterationIndex) = mean(sourceNorms(:));
            end

            Yworking = applyDemixing(W, Xworking);
            Y = permute(Yworking, [3, 2, 1]);

            function Ylocal = applyDemixing(Wlocal, Xlocal)
                Ylocal = pagemtimes(Wlocal, Xlocal);
            end
        end
    end
end
