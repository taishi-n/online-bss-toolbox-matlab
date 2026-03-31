function out = version(outputFormat)
%VERSION Return version information for OnlineBSStool.
%   v = OnlineBSStool.version() returns the version string.
%
%   s = OnlineBSStool.version("struct") returns a structure with fields:
%       Name
%       Version
%       DisplayName
%
%   Example
%       v = OnlineBSStool.version();

    if nargin == 0
        outputFormat = "string";
    end

    info = struct( ...
        "Name", "OnlineBSStool", ...
        "Version", "0.1.0", ...
        "DisplayName", "Online Blind Source Separation Toolbox");

    switch lower(string(outputFormat))
        case "string"
            out = info.Version;
        case "struct"
            out = info;
        otherwise
            error("OnlineBSStool:InvalidVersionFormat", ...
                "Unsupported output format: %s", string(outputFormat));
    end
end

