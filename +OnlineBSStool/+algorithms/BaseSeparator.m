classdef (Abstract) BaseSeparator < handle
    %BASESEPARATOR Abstract base class for toolbox separators.
    %   This class centralizes name-value parameter handling, input shape
    %   validation, and info structure construction for derived separators.

    properties
        NumSources (1, 1) double = 2
        WindowLength (1, 1) double = 1024
        HopLength (1, 1) double = 256
        FftLength (1, 1) double = 1024
        SampleRate (1, 1) double = 16000
        Verbose (1, 1) logical = false
        InputDomain (1, 1) string = "auto"
        ReferenceChannel (1, 1) double = 1
    end

    properties (SetAccess = protected)
        AnalysisWindow (:, 1) double
        SynthesisWindow (:, 1) double
    end

    methods
        function obj = BaseSeparator(varargin)
            obj.AnalysisWindow = OnlineBSStool.transforms.makeAnalysisWindow(obj.WindowLength);
            obj.SynthesisWindow = OnlineBSStool.transforms.makeSynthesisWindow(obj.WindowLength);

            if nargin > 0
                obj.parseBaseParameters(varargin{:});
            end
        end

        function inputDomain = resolveInputDomain(obj, x)
            if obj.InputDomain == "time" || obj.InputDomain == "frequency"
                inputDomain = obj.InputDomain;
                return;
            end

            if ndims(x) == 2
                inputDomain = "time";
            elseif ndims(x) == 3
                inputDomain = "frequency";
            else
                error("OnlineBSStool:UnsupportedInputShape", ...
                    "Input must be 2-D or 3-D.");
            end
        end

        function validateInput(obj, x, inputDomain)
            if ~(isnumeric(x) && ~isempty(x))
                error("OnlineBSStool:InvalidInput", ...
                    "Input must be a nonempty numeric array.");
            end

            switch string(inputDomain)
                case "time"
                    if ~ismatrix(x)
                        error("OnlineBSStool:InvalidTimeInput", ...
                            "Time-domain input must have shape numSamples x numChannels.");
                    end
                    [numSamples, numChannels] = size(x);
                    if numSamples < obj.WindowLength
                        error("OnlineBSStool:TooFewSamples", ...
                            "Input must contain at least WindowLength samples.");
                    end
                case "frequency"
                    if ndims(x) ~= 3
                        error("OnlineBSStool:InvalidFrequencyInput", ...
                            "Frequency-domain input must have shape numFrequencyBins x numFrames x numChannels.");
                    end
                    numChannels = size(x, 3);
                otherwise
                    error("OnlineBSStool:UnknownInputDomain", ...
                        "Unknown input domain: %s", string(inputDomain));
            end

            if numChannels ~= obj.NumSources
                error("OnlineBSStool:UnsupportedChannelConfiguration", ...
                    "The initial implementation requires NumSources to equal the number of channels.");
            end

            if obj.ReferenceChannel > numChannels
                error("OnlineBSStool:InvalidReferenceChannel", ...
                    "ReferenceChannel exceeds the number of channels.");
            end
        end

        function info = buildInfoStruct(obj, varargin)
            info = struct( ...
                "NumSources", obj.NumSources, ...
                "WindowLength", obj.WindowLength, ...
                "HopLength", obj.HopLength, ...
                "FftLength", obj.FftLength, ...
                "SampleRate", obj.SampleRate, ...
                "Verbose", obj.Verbose, ...
                "InputDomain", obj.InputDomain, ...
                "ReferenceChannel", obj.ReferenceChannel);

            if mod(numel(varargin), 2) ~= 0
                error("OnlineBSStool:InvalidInfoPairs", ...
                    "Additional info must be provided as name-value pairs.");
            end

            for index = 1:2:numel(varargin)
                info.(char(varargin{index})) = varargin{index + 1};
            end
        end
    end

    methods (Access = protected)
        function parseBaseParameters(obj, varargin)
            parser = inputParser;
            parser.FunctionName = class(obj);
            parser.KeepUnmatched = true;
            addParameter(parser, "NumSources", obj.NumSources, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "WindowLength", obj.WindowLength, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "HopLength", obj.HopLength, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "FftLength", obj.FftLength, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "SampleRate", obj.SampleRate, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0);
            addParameter(parser, "Verbose", obj.Verbose, @(v) islogical(v) || isnumeric(v));
            addParameter(parser, "InputDomain", obj.InputDomain, @(v) any(strcmpi(string(v), ["auto", "time", "frequency"])));
            addParameter(parser, "ReferenceChannel", obj.ReferenceChannel, @(v) isnumeric(v) && isscalar(v) && isfinite(v) && v > 0 && floor(v) == v);
            addParameter(parser, "AnalysisWindow", [], @(v) isempty(v) || isnumeric(v));
            addParameter(parser, "SynthesisWindow", [], @(v) isempty(v) || isnumeric(v));
            parse(parser, varargin{:});

            obj.NumSources = parser.Results.NumSources;
            obj.WindowLength = parser.Results.WindowLength;
            obj.HopLength = parser.Results.HopLength;
            obj.FftLength = parser.Results.FftLength;
            obj.SampleRate = parser.Results.SampleRate;
            obj.Verbose = logical(parser.Results.Verbose);
            obj.InputDomain = string(parser.Results.InputDomain);
            obj.ReferenceChannel = parser.Results.ReferenceChannel;

            if obj.FftLength < obj.WindowLength
                error("OnlineBSStool:InvalidFftLength", ...
                    "FftLength must be greater than or equal to WindowLength.");
            end

            if isempty(parser.Results.AnalysisWindow)
                obj.AnalysisWindow = OnlineBSStool.transforms.makeAnalysisWindow(obj.WindowLength);
            else
                obj.AnalysisWindow = parser.Results.AnalysisWindow(:);
            end

            if isempty(parser.Results.SynthesisWindow)
                obj.SynthesisWindow = OnlineBSStool.transforms.makeSynthesisWindow(obj.WindowLength);
            else
                obj.SynthesisWindow = parser.Results.SynthesisWindow(:);
            end

            if numel(obj.AnalysisWindow) ~= obj.WindowLength
                error("OnlineBSStool:WindowLengthMismatch", ...
                    "AnalysisWindow length must match WindowLength.");
            end

            if numel(obj.SynthesisWindow) ~= obj.WindowLength
                error("OnlineBSStool:WindowLengthMismatch", ...
                    "SynthesisWindow length must match WindowLength.");
            end
        end
    end

    methods (Static, Access = protected)
        function strategy = createSourceModelStrategy(value)
            if isa(value, "OnlineBSStool.updateRules.SourceModelBase")
                strategy = value;
                return;
            end

            switch lower(string(value))
                case {"gauss", "gaussian", "gausssourcemodel"}
                    strategy = OnlineBSStool.updateRules.GaussSourceModel();
                case {"laplace", "laplacian", "laplacesourcemodel"}
                    strategy = OnlineBSStool.updateRules.LaplaceSourceModel();
                otherwise
                    error("OnlineBSStool:UnsupportedSourceModel", ...
                        "Unsupported SourceModel strategy: %s", string(value));
            end
        end

        function strategy = createSpatialUpdateStrategy(value)
            if isa(value, "OnlineBSStool.updateRules.SpatialUpdateBase")
                strategy = value;
                return;
            end

            switch lower(string(value))
                case {"ip", "ip1", "ipspatialupdate"}
                    strategy = OnlineBSStool.updateRules.IpSpatialUpdate();
                case {"iss", "iss1", "issspatialupdate"}
                    strategy = OnlineBSStool.updateRules.IssSpatialUpdate();
                case {"oss", "oss1", "ossspatialupdate"}
                    strategy = OnlineBSStool.updateRules.OssSpatialUpdate();
                case {"fastoss", "fastoss1", "fastossspatialupdate"}
                    strategy = OnlineBSStool.updateRules.FastOssSpatialUpdate();
                otherwise
                    error("OnlineBSStool:UnsupportedSpatialUpdate", ...
                        "Unsupported SpatialUpdate strategy: %s", string(value));
            end
        end
    end

    methods (Abstract)
        [y, info] = separate(obj, x)
    end
end
