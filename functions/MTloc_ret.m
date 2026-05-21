function completed = MTloc_ret(runparams,initials,ii,content,movingmode,aperture)

completed=0; sesNum = ii;
rng(ii); % change random seed based on the run

if ~exist('movingmode','var')
    movingmode = 1; % moving by default
end

if ~exist('aperture','var')
    aperture = 1; % bar by default
end

%% Open Screen/Window

[scr, runparams] =     screensetup(runparams);
runparams        = inputmonitoring(runparams);

% PTB defaults
waitframes  = 1;                 % Defaults to 1 if omitted (to fip every refresh cycle)

%% prepare textures and stimuli

% prepare the apertures as textures
if aperture == 1
    load('bars_nyu.mat', 'ap');
    aperturename = 'bar';
elseif aperture == 2
    load('wedgering_nyu.mat', 'ap');
    aperturename = 'wedgering';
end

[~, ~, masksN] = size(ap);
masktextures = cell(1, masksN);

for mi=1:masksN
    % create 2 channel texture image (grey mask) with alpha
    uniform = ones([scr.winHpx scr.winWpx]) * 127;
    tmpMask = ones([scr.winHpx scr.winWpx]) .* 255;
    
    layer2 = double((ap(:,:,mi) < 1) .* 255);
    layer2 = imresize(layer2, [scr.winHpx scr.winHpx], 'nearest');
    
    % compute centered horizontal placement
    xStart = floor((scr.winWpx - scr.winHpx)/2) + 1;
    xEnd   = xStart + scr.winHpx - 1;
    
    % insert square mask into center
    tmpMask(:, xStart:xEnd) = layer2;

    tex(:,:,1) = uniform;
    tex(:,:,2) = tmpMask;

    % convert to GPU texture
    masktextures{mi}=Screen('MakeTexture', scr.w, tex);
end

% make image array
[~, ~, ~, contentN] = size(content);
imagetextures = {};
for ci=1:contentN
    im1 = content(:,:,:,ci); % just try first image
    imagetextures{ci} = Screen('MakeTexture', scr.w, im1);
end

% image size
[imH, imW, ~] = size(im1);
% scale image so its height matches window height
scale = scr.winHpx / imH;
drawW = imW * scale;
drawH = scr.winHpx;

% speed of the image expanding in/out:
Fc = 1;                            % one cycle per second (temporal freq)
vmax_deg_s = 20;                   % peak velocity of boundary (d/s)
vmax_px_s = vmax_deg_s * scr.ppd;
A = vmax_px_s / (pi * Fc * drawH); % sinusoid with specified peak scr.screenYpixels); 

if ~movingmode
    vmax_deg_s = nan; 
end

% for polar grid
pol.maxX = scr.screenXpixels; pol.cenX = pol.maxX ./2;
pol.maxY = scr.screenYpixels; pol.cenY = pol.maxY ./2;
pol.maxR = min([pol.cenX, pol.cenY]);
pol.rangeR = 0:90:pol.maxR;
pol.rangeTheta = 0:30:330;
pol.gridcolor = [127 127 127] + 20;

% stimulus params
dot.dot_w_deg  = 0.1;           % width of fixation point (deg)
dot.dot_w_px   = dot.dot_w_deg * scr.ppd;  % dot size (pixels)
dot.color1     = [255, 0, 0];
dot.color2     = [0, 255, 0];

%% Prepare & run experimental loop

Screen('DrawDots', scr.w, scr.center, dot.dot_w_px,[255 0 0],[],1)
if runparams.scannertrigger
    trig_msg = ' Please FIXATE. Waiting for trigger.. ';
else
    trig_msg = ' Please FIXATE. Press 5 to start.. ';
end

 % Initialize EyeLink if requested
if runparams.doEyelink
    eyelinksetup(w, initials, sesNum, mfilename)  
    Eyelink('StartRecording');
end

HideCursor(scr.w);
drawPolarGrid(scr, pol)
Screen('DrawDots', scr.w, scr.center, dot.dot_w_px, dot.color1, [], 1);
Screen('DrawText', scr.w, trig_msg, scr.x_mid-scr.bound(3)/2, scr.linelocation-scr.espace, [1 1 1]);

Screen('Flip', scr.w);
WaitSecs(1)
wait4T(runparams);

%% initialize vectors for time stamps

im_iter = randi(numel(imagetextures));

fixationDurationSec = 1;
nFixChunks = ceil(runparams.totalTRs * runparams.TRsec / fixationDurationSec);
fixation_changes = randi([0 1], nFixChunks, 1);

nFixEvents   = ceil(runparams.totalTRs * runparams.TRsec / fixationDurationSec);
nImageEvents = runparams.totalTRs * (movingmode + 2*~movingmode);
nApertEvents = runparams.totalTRs;

fixChangeTimes  = nan(1, nFixEvents);
fixChangeValues = nan(1, nFixEvents);
fixPressTimes   = nan(1, nFixEvents*100); % make longer in case the subject presses too many times %nframes);
imageChangeTimes = nan(1, nImageEvents);
imageChangeIdx   = nan(1, nImageEvents);
apertureChangeTimes = nan(1, nApertEvents);
apertureIdx         = nan(1, nApertEvents);
fixEventCounter   = 0;
fixPressCounter   = 0;
imageEventCounter = 0;
apertEventCounter = 0;
wasPressed        = 0;

lastFixIdx = -1;
lastImageBin = -1;
lastAperture = -1;

%% main exp loop

drawPolarGrid(scr, pol)
Screen('DrawDots', scr.w, scr.center, dot.dot_w_px, dot.color1, [], 1);
runStart = GetSecs;
vbl = Screen('Flip', scr.w);

while vbl - runStart < runparams.totalTRs * runparams.TRsec

    tRun = vbl - runStart;
    ai   = floor(tRun / runparams.TRsec) + 1;
    tTR  = tRun - (ai-1)*runparams.TRsec;

    % safety
    if ai > runparams.totalTRs
        break
    end

    % fixation changes based on run time
    fixIdx = min(floor(tRun / fixationDurationSec) + 1, numel(fixation_changes));

    if fixation_changes(fixIdx)
        dotColor = dot.color1;
    else
        dotColor = dot.color2;
    end

    % check for button box or keyboard responses to fixation task
    [keyIsDown, ~, keyCode] = KbCheck(runparams.devices.responsebox);
    
    if keyIsDown==1 && keyCode(runparams.devices.escapekeycode)
    
        % Close PTB screen and connections
        Screen('CloseAll');
        IOPort('CloseAll');
        ShowCursor;
        Priority(0);
        return % abort program
    end

    if runparams.vpixx == 1
        Datapixx('RegWrRd');
        kbcheck = dec2bin(Datapixx('GetDinValues'));
    
        isPressed = kbcheck(end) == '1' || kbcheck(end-1) == '1' || ...
                    kbcheck(end-2) == '1' || kbcheck(end-3) == '1' || ...
                    kbcheck(end-4) == '1' || kbcheck(end-5) == '1' || ...
                    kbcheck(end-6) == '1' || kbcheck(end-7) == '1' || ...
                    kbcheck(end-8) == '1' || kbcheck(end-9) == '1';
    else
        isPressed = keyIsDown && any(keyCode(runparams.devices.responsecodes));
    end
    
    % log only first frame of press
    if isPressed && ~wasPressed
        fixPressCounter = fixPressCounter + 1;
        fixPressTimes(fixPressCounter) = vbl;
    end
    
    wasPressed = isPressed;


    % image changes based on time within TR
    if movingmode
        % scale from time directly
        theScale = A * sin(2*pi*Fc*tTR) + 1.5;
        imageBin = floor(tTR / 0.5);   % 0 or 1
    else
        theScale = 1;
        imageBin = floor(tTR / 0.33);  % 0,1,2
    end
    
    % only log new image when there is a change
    if imageBin ~= lastImageBin
    
        im_iter = randi(numel(imagetextures));
    
        imageEventCounter = imageEventCounter + 1;
        imageChangeTimes(imageEventCounter) = vbl;
        imageChangeIdx(imageEventCounter) = im_iter;
    
        lastImageBin = imageBin;
    end

    % draw textures
    baseRect = CenterRectOnPointd( ...
        [0 0 drawW drawH] .* theScale, ...
        scr.center(1), scr.center(2));
    Screen('DrawTexture', scr.w, imagetextures{im_iter}, [], baseRect, 0);
    Screen('DrawTexture', scr.w, masktextures{ai}, [], [], [], []);

    % draw polar grid  
    drawPolarGrid(scr, pol)

    % draw fixation
    Screen('DrawDots', scr.w, scr.center, dot.dot_w_px, dotColor, [], 1);

    Screen('DrawingFinished', scr.w);
    vbl = Screen('Flip', scr.w, vbl + (waitframes-0.5)*scr.ifi);

    % save timestamps
    % aperture changes
    if ai ~= lastAperture
        apertEventCounter = apertEventCounter+1;
        apertureChangeTimes(apertEventCounter) = vbl;
        apertureIdx(apertEventCounter) = ai;
        lastAperture = ai;
    end
    
    % fixation color changes
    if fixIdx ~= lastFixIdx
        fixEventCounter = fixEventCounter + 1;
        fixChangeTimes(fixEventCounter) = vbl;
        fixChangeValues(fixEventCounter) = fixation_changes(fixIdx);
        lastFixIdx = fixIdx;
    end


end


%%

% crease folder to save files
if ~exist(runparams.savefilepath, 'dir')
    mkdir(runparams.savefilepath)
end

d = datetime;
d.Format = 'uuuuMMdd';
t = datetime;
t.Format = 'HHmmss';
datestring = sprintf('%sT%s',d,t);
savename = sprintf('%s/%s%i_%s',runparams.savefilepath,initials,sesNum,datestring);


if runparams.doEyelink
    Eyelink('StopRecording');
    Eyelink('ReceiveFile', ELfileName, fileparts(vistadispRootPath) ,1);
    Eyelink('CloseFile');
    Eyelink('Shutdown');
    movefile(sprintf('%s/%s',fileparts(vistadispRootPath),ELfileName),sprintf('%s.edf',savename))

end

Priority(0);
ShowCursor;
Screen('CloseAll');

expdetails.exp                   = 'MT_ret';
expdetails.initials              = initials;
expdetails.sesNum                = sesNum;
expdetails.scr                   = scr;              % screen settings
expdetails.aperture              = aperturename;     % bar/wedge run
expdetails.movingmode            = movingmode;       % moving image or not
expdetails.runparams             = runparams;           % for running PTB (inputs etc.)
expdetails.startTime             = runStart;
%expdetails.timestamps_predefined = timestamps;

expdetails.stimparams.imageWpix            = drawW;
expdetails.stimparams.imageHpix            = drawH;
expdetails.stimparams.image_maxVel_degs    = vmax_deg_s;
expdetails.stimparams.dot                  = dot;   
expdetails.stimparams.pol                  = pol;   

expdetails.timing.fixChangeTimes = fixChangeTimes - runStart;
expdetails.timing.fixChangeValues = fixChangeValues;

fixPressTimes = fixPressTimes(~isnan(fixPressTimes));
expdetails.timing.fixPressTimes = fixPressTimes - runStart;

expdetails.timing.imageChangeTimes = imageChangeTimes - runStart;
expdetails.timing.imageChangeIdx = imageChangeIdx;
expdetails.timing.apertureChangeTimes = apertureChangeTimes - runStart;
expdetails.timing.apertureIdx = apertureIdx;


save(sprintf('%s.mat',savename),'expdetails')
completed=1;

vpixxShutdown(runparams); % checks whether vpixx needs to be closed 

end

function wait4T(params)

    if params.scannertrigger == 1
        % wait for trigger from datapixx
        Datapixx('RegWrRd');
        init_check = dec2bin(Datapixx('GetDinValues'));
        trigger_state = init_check(14);
        while 1
            Datapixx('RegWrRd');
            regcheck = dec2bin(Datapixx('GetDinValues'));
            if regcheck(14) ~= trigger_state
                disp('TRIGGERED!')
                break;
            end
        end
    else
        ch = '';
        while ~strcmp(ch,'5')
            [ ~, ~, keyCode ] = KbCheck(params.devices.keyboard);
            keyPressed= KbName(keyCode);
            if ~isempty(keyPressed)
                ch = keyPressed(1);
            end
        end
    end

end
