classdef TestOnlineAuxIvaSeparator < matlab.unittest.TestCase
    methods (Test)
        function testSeparatorRunsWithoutNaN(testCase)
            sampleRate = 16000;
            numSamples = sampleRate;
            timeAxis = (0:numSamples - 1).' / sampleRate;

            source1 = sin(2 * pi * 440 * timeAxis);
            source2 = sin(2 * pi * 660 * timeAxis + 0.2 * sin(2 * pi * 2 * timeAxis));
            sources = [source1, source2];
            mixture = sources * [1.0, 0.3; 0.4, 1.0].';

            separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
                "NumSources", 2, ...
                "WindowLength", 256, ...
                "HopLength", 128, ...
                "FftLength", 256, ...
                "SampleRate", sampleRate, ...
                "ForgettingFactor", 0.97);

            [y, info] = separator.separate(mixture);

            testCase.verifySize(y, [numSamples, 2]);
            testCase.verifyTrue(all(isfinite(y(:))));
            testCase.verifyEqual(any(isnan(y(:))), false);
            testCase.verifyGreaterThan(info.NumFrames, 0);
            testCase.verifyEqual(numel(info.Convergence), info.NumFrames);
        end

        function testStrategyInjectionAcceptsStringsAndObjects(testCase)
            sampleRate = 8000;
            timeAxis = (0:sampleRate - 1).' / sampleRate;
            mixture = [sin(2 * pi * 330 * timeAxis), sin(2 * pi * 550 * timeAxis)] * [1.0, 0.2; 0.3, 1.0].';

            separator = OnlineBSStool.algorithms.OnlineAuxIvaSeparator( ...
                "NumSources", 2, ...
                "WindowLength", 256, ...
                "HopLength", 128, ...
                "FftLength", 256, ...
                "SourceModel", OnlineBSStool.updateRules.LaplaceSourceModel(), ...
                "SpatialUpdate", "ip1");

            [y, info] = separator.separate(mixture);

            testCase.verifySize(y, size(mixture));
            testCase.verifyEqual(info.SourceModel, "LaplaceSourceModel");
            testCase.verifyEqual(info.SpatialUpdate, "IpSpatialUpdate");
        end
    end
end
