function window = makeAnalysisWindow(windowLength)
%MAKEANALYSISWINDOW Create the default analysis window.
%   window = OnlineBSStool.transforms.makeAnalysisWindow(windowLength)
%   returns a sqrt-Hann analysis window of length windowLength.

    n = (0:windowLength - 1).';
    window = sqrt(0.5 - 0.5 * cos((2 * pi * n) / windowLength));
end

