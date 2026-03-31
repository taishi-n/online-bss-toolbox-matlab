classdef TestStftTransforms < matlab.unittest.TestCase
    methods (Test)
        function testForwardInverseConsistency(testCase)
            rng(0);
            x = randn(4096, 2);

            [X, stftInfo] = OnlineBSStool.transforms.forwardStft(x, ...
                "WindowLength", 512, ...
                "HopLength", 128, ...
                "FftLength", 512);

            y = OnlineBSStool.transforms.inverseStft(X, ...
                "WindowLength", 512, ...
                "HopLength", 128, ...
                "FftLength", 512, ...
                "OutputLength", size(x, 1));

            reconstructionError = norm(y - x, "fro") / norm(x, "fro");

            testCase.verifySize(X, [257, stftInfo.NumFrames, 2]);
            testCase.verifyLessThan(reconstructionError, 1e-8);
        end
    end
end

