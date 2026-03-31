function window = makeSynthesisWindow(windowLength)
%MAKESYNTHESISWINDOW Create the default synthesis window.
%   window = OnlineBSStool.transforms.makeSynthesisWindow(windowLength)
%   returns the default synthesis window paired with forwardStft.

    window = OnlineBSStool.transforms.makeAnalysisWindow(windowLength);
end

