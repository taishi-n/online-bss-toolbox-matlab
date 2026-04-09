function outputFile = buildToolboxRelease(options)
%BUILDTOOLBOXRELEASE Package this repository as a MATLAB toolbox file.
%   outputFile = buildToolboxRelease() packages the current repository into
%   dist/OnlineBlindSourceSeparationToolbox.mltbx using the toolbox metadata
%   defined in this repository.
%
%   outputFile = buildToolboxRelease(Name=Value) customizes the generated
%   toolbox package.
%
%   Name-Value arguments:
%       OutputDirectory        - Destination folder for the .mltbx file
%       OutputFileName         - Name of the output .mltbx file
%       MinimumMatlabRelease   - Minimum supported MATLAB release
%       AuthorName             - Toolbox author name
%       AuthorEmail            - Toolbox author email
%       AuthorCompany          - Toolbox author affiliation
%
%   Example
%       addpath(fullfile(pwd, "packaging"));
%       buildToolboxRelease("AuthorName", "Your Name");

    arguments
        options.OutputDirectory (1, 1) string = ""
        options.OutputFileName (1, 1) string = "OnlineBlindSourceSeparationToolbox.mltbx"
        options.MinimumMatlabRelease (1, 1) string = "R2024b"
        options.AuthorName (1, 1) string = ""
        options.AuthorEmail (1, 1) string = ""
        options.AuthorCompany (1, 1) string = ""
    end

    scriptDirectory = fileparts(mfilename("fullpath"));
    repositoryRoot = fileparts(scriptDirectory);
    versionInfo = OnlineBSStool.version("struct");

    outputDirectory = options.OutputDirectory;
    if strlength(outputDirectory) == 0
        outputDirectory = fullfile(repositoryRoot, "dist");
    end

    if ~isfolder(outputDirectory)
        mkdir(outputDirectory);
    end

    toolboxIdentifier = "89FE7555-6C99-4023-BE2A-69CA6BE5D8A9";
    includedEntries = [ ...
        fullfile(repositoryRoot, "+OnlineBSStool")
        fullfile(repositoryRoot, "examples")
        fullfile(repositoryRoot, "tests")
        fullfile(repositoryRoot, "docs")
        fullfile(repositoryRoot, "README.md")
        fullfile(repositoryRoot, "LICENSE")
        fullfile(repositoryRoot, "CHANGELOG.md")];

    opts = matlab.addons.toolbox.ToolboxOptions(repositoryRoot, toolboxIdentifier);
    opts.ToolboxName = versionInfo.DisplayName;
    opts.ToolboxVersion = versionInfo.Version;
    opts.Summary = "Online blind source separation and source tracking toolbox for MATLAB";
    opts.Description = strcat( ...
        "Online Blind Source Separation Toolbox provides online AuxIVA, ", ...
        "online ISS-IVA, online source tracking, modular STFT/ISTFT ", ...
        "utilities, evaluation metrics, examples, and tests for MATLAB.");
    opts.AuthorName = options.AuthorName;
    opts.AuthorEmail = options.AuthorEmail;
    opts.AuthorCompany = options.AuthorCompany;
    opts.ToolboxMatlabPath = string(repositoryRoot);
    opts.ToolboxFiles = collectToolboxFiles(includedEntries);
    opts.ToolboxGettingStartedGuide = fullfile(repositoryRoot, "examples", "gettingStarted.m");
    opts.MinimumMatlabRelease = options.MinimumMatlabRelease;
    opts.OutputFile = fullfile(outputDirectory, options.OutputFileName);

    matlab.addons.toolbox.packageToolbox(opts);

    outputFile = string(opts.OutputFile);
    fprintf("Packaged toolbox: %s\n", outputFile);
end

function toolboxFiles = collectToolboxFiles(includedEntries)
    collectedFiles = strings(0, 1);

    for entryIndex = 1:numel(includedEntries)
        currentEntry = string(includedEntries(entryIndex));

        if isfolder(currentEntry)
            collectedFiles = [collectedFiles; collectFilesRecursively(currentEntry)]; %#ok<AGROW>
        elseif isfile(currentEntry)
            collectedFiles(end + 1, 1) = currentEntry; %#ok<AGROW>
        else
            error("OnlineBSStool:MissingPackagingEntry", ...
                "Packaging entry not found: %s", currentEntry);
        end
    end

    toolboxFiles = unique(collectedFiles, "stable");
end

function files = collectFilesRecursively(folderPath)
    listing = dir(folderPath);
    entryNames = string({listing.name});
    listing = listing(entryNames ~= "." & entryNames ~= "..");

    files = strings(0, 1);

    for entryIndex = 1:numel(listing)
        currentEntry = listing(entryIndex);
        fullPath = fullfile(currentEntry.folder, currentEntry.name);

        if currentEntry.isdir
            files = [files; collectFilesRecursively(fullPath)]; %#ok<AGROW>
        else
            files(end + 1, 1) = string(fullPath); %#ok<AGROW>
        end
    end
end
