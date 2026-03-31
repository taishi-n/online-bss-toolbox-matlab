classdef TestProjectionBack < matlab.unittest.TestCase
    methods (Test)
        function testProjectionBackPreservesShape(testCase)
            rng(1);
            Y = complex(randn(16, 10, 2), randn(16, 10, 2));
            reference = complex(randn(16, 10, 2), randn(16, 10, 2));

            Yscaled = OnlineBSStool.postprocessing.applyProjectionBack(Y, reference, ...
                "ReferenceChannel", 1);

            testCase.verifySize(Yscaled, size(Y));
            testCase.verifyTrue(all(isfinite(real(Yscaled(:)))));
            testCase.verifyTrue(all(isfinite(imag(Yscaled(:)))));
        end
    end
end

