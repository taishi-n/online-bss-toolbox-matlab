classdef TestOnlineIssIvaSeparator < matlab.unittest.TestCase
    methods (Test)
        function testSeparatorRunsWithIssStrategy(testCase)
            sampleRate = 8000;
            numSamples = sampleRate;
            timeAxis = (0:numSamples - 1).' / sampleRate;

            source1 = sin(2 * pi * 300 * timeAxis);
            source2 = sin(2 * pi * 510 * timeAxis + 0.1 * sin(2 * pi * 3 * timeAxis));
            mixture = [source1, source2] * [1.0, 0.25; 0.35, 1.0].';

            separator = OnlineBSStool.algorithms.OnlineIssIvaSeparator( ...
                "NumSources", 2, ...
                "WindowLength", 256, ...
                "HopLength", 128, ...
                "FftLength", 256, ...
                "SampleRate", sampleRate, ...
                "ForgettingFactor", 0.99, ...
                "NumPasses", 1);

            [y, info] = separator.separate(mixture);

            testCase.verifySize(y, size(mixture));
            testCase.verifyTrue(all(isfinite(y(:))));
            testCase.verifyEqual(info.SpatialUpdate, "IssSpatialUpdate");
        end
    end
end
