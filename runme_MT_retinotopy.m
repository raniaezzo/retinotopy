%% Retinotopic mapping protocol (HCP images 3hz chnage without motion or 2hz with motion)

clc; clearvars -except images

runparams.debug                     = 1;
initials                            = 'XX'; % specify subjects initials
runparams.totalTRs                  = 300; 
runparams.TRsec                     = 1;

% check that you are in correct directory
if ~isfile(fullfile(pwd, 'runme_MT_retinotopy.m'))
    error("You are not in the correct directory. cd to directory with runme_MT_retinotopy.m")
else
    currdir = pwd;
    runparams.savefilepath         = fullfile(currdir, 'data'); 
end

if runparams.debug
    runparams.doEyelink            = 0;
    runparams.fullscreen           = 0;
    runparams.vpixx                = 0;
    runparams.scannertrigger       = 0;
else
    runparams.doEyelink            = 1;
    runparams.fullscreen           = 1;
    runparams.vpixx                = 1; % will override if computer details not in screensetup.m
end

% load functions & files
addpath(genpath('expfiles'))
addpath(genpath('functions'))

% load aperture content
if ~exist('images', 'var')
    try
        load('HCP_content')
    catch
        error("Please download the required files from OSF" + ...
            "to run this code. See README for details.")
    end
end

%% loop across experimental runs

ii = 1; % start with run # 1
% alternates 2bar (moving, non-moving) - 2 wedgering (moving, non-moving)
barwedge_array = [1 2 5 6 9 10; ... 
                  3 4 7 8 11 12];   

while ii <= 12

    [aperture, ~] = find(barwedge_array == ii);

    movingmode = mod(ii,2) == 1;

    fprintf('%i has aperture: %i and movingmode: %i\n', ...
        ii, aperture, movingmode);

    completed = MTloc_ret(runparams, initials, ii, images, ...
                          movingmode, aperture);

    if completed
        ii = ii + 1;
    else
        fprintf('\nRun %i was aborted.\n', ii);
        fprintf('1 = quit experiment\n');
        fprintf('2 = restart this run\n');
        fprintf('3 = skip to next run\n');

        choice = input('Enter choice (1/2/3): ');

        switch choice
            case 1
                fprintf('Exiting experiment.\n');
                break
            case 2
                fprintf('Repeating run %i.\n', ii); 
            case 3
                fprintf('Skipping run %i.\n', ii); 
                ii = ii + 1;
            otherwise
                fprintf('Invalid choice. Repeating run.\n');
        end
    end
end
