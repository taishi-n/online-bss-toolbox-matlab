classdef TestMetrics < matlab.unittest.TestCase
    methods (Test)
        function testSisdrImprovesForCleanerEstimate(testCase)
            rng(2);
            referenceSignal = randn(2048, 2);
            cleanerEstimate = referenceSignal + 0.01 * randn(2048, 2);
            noisierEstimate = referenceSignal + 0.5 * randn(2048, 2);

            cleanerSisdr = OnlineBSStool.metrics.computeSisdr(referenceSignal, cleanerEstimate);
            noisierSisdr = OnlineBSStool.metrics.computeSisdr(referenceSignal, noisierEstimate);

            testCase.verifyGreaterThan(cleanerSisdr(1), noisierSisdr(1));
            testCase.verifyGreaterThan(cleanerSisdr(2), noisierSisdr(2));
        end
    end
end

