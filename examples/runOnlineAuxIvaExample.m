%% Run Online AuxIVA Example
% Save this script as a Live Script in MATLAB if you need an .mlx example.

clear

sampleRate = 16000;
numSamples = sampleRate * 2;
timeAxis = (0:numSamples - 1).' / sampleRate;

source1 = sin(2 * pi * 330 * timeAxis);
source2 = sin(2 * pi * 554.37 * timeAxis + 0.25 * sin(2 * pi * 3 * timeAxis));
sources = [source1, source2];

mixture = sources * [1.0, 0.5; 0.2, 1.0].';

[separatedSignals, info] = OnlineBSStool.separateSources(mixture, "onlineAuxIva", ...
    "NumSources", 2, ...
    "WindowLength", 512, ...
    "HopLength", 128, ...
    "FftLength", 512, ...
    "SampleRate", sampleRate);

disp(info)
soundsc(separatedSignals(:, 1), sampleRate)

