classdef TestAuxIvaSeparator < matlab.unittest.TestCase
    methods (Test)
        function testOutputSizeMatchesInput(testCase)
            sampleRate = 8000;
            timeAxis = (0:sampleRate - 1).' / sampleRate;

            source1 = sin(2 * pi * 220 * timeAxis);
            source2 = sin(2 * pi * 392 * timeAxis);
            mixture = [source1, source2] * [1.0, 0.25; 0.3, 1.0].';

            separator = OnlineBSStool.algorithms.AuxIvaSeparator( ...
                "NumSources", 2, ...
                "WindowLength", 256, ...
                "HopLength", 128, ...
                "FftLength", 256, ...
                "NumIterations", 3);

            [y, info] = separator.separate(mixture);

            testCase.verifySize(y, size(mixture));
            testCase.verifyEqual(numel(info.Convergence), 3);
        end

        function testBatchStrategiesAreConfigurable(testCase)
            sampleRate = 8000;
            timeAxis = (0:sampleRate - 1).' / sampleRate;
            mixture = [sin(2 * pi * 260 * timeAxis), sin(2 * pi * 410 * timeAxis)] * [1.0, 0.1; 0.25, 1.0].';

            separator = OnlineBSStool.algorithms.AuxIvaSeparator( ...
                "NumSources", 2, ...
                "WindowLength", 256, ...
                "HopLength", 128, ...
                "FftLength", 256, ...
                "NumIterations", 2, ...
                "SourceModel", "laplace", ...
                "SpatialUpdate", OnlineBSStool.updateRules.IpSpatialUpdate());

            [y, info] = separator.separate(mixture);

            testCase.verifySize(y, size(mixture));
            testCase.verifyEqual(info.SourceModel, "LaplaceSourceModel");
            testCase.verifyEqual(info.SpatialUpdate, "IpSpatialUpdate");
        end
    end
end
