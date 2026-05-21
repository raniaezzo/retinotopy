function [scr, runparams] = screensetup(runparams)

    % Close (eventually) open connections and PTB screens
    IOPort('CloseAll');
    Screen('CloseAll');
    AssertOpenGL;
    Screen('Preference', 'SkipSyncTests', 1);
    Screen('Preference', 'TextRenderer', 0); % For draw formatted text

    screens=Screen('Screens');

    %% set defaults (will override if explicit info given below)
    screenNumber         = max(screens);
    [scrX_mm, scrY_mm]   = Screen('DisplaySize',screenNumber);
    scr.scr_widthcm      = scrX_mm/10;      % horizontal dimension of viewable screen (cm)
    scr.scr_heightcm     = scrY_mm/10;
    scr.v_distcm         = 57;            % viewing distance (cm)
    requestinput = ['Using default params. ' ...
                    'To input params for your setup, go to screensetup.m and add a case.'];

    % get params for specific setup
    computerDetails = Screen('Computer');  % check computer specs
    if ~computerDetails.windows
        switch computerDetails.localHostName
            case 'ADUAEI20899LPMX'
                scr.computer                   = 'RaniaMacProM4';
                scr.scr_widthcm                = 34.5;   
                scr.scr_heightcm               = 22;   
                scr.v_distcm                   = 57;   
                runparams.devices.keyboard        = 'Apple Internal Keyboard / Trackpad';
                runparams.devices.responseDevice  = 'Apple Internal Keyboard / Trackpad';
                runparams.vpixx                   = 0; % override if yes
            case 'ADUAE08550LP-MX-4'
                scr.computer                   = 'NYUADScanner';
                scr.scr_widthcm                = 72;         
                scr.mon_height                 = 40.5;
                scr.v_distcm                   = 83.5;
                runparams.devices.keyboard        = 'Magic Keyboard with Numeric Keypad';
                runparams.devices.responseDevice  = 'Magic Keyboard with Numeric Keypad';
            case 'Stimulus-Mac-2'
                scr.computer                = 'NYUNYScanner';
                scr.scr_widthcm             = 60; 
                scr.mon_height              = 36.2;
                scr.v_distcm                = 83.5;
                if runparams.debug == 1
                    runparams.devices.keyboard         = 'Magic Keyboard'; % local experimental mac
                    runparams.devices.responseDevice   = 'Magic Keyboard';
                else
                    runparams.devices.keyboard         = '932'; % buttonbox / trigger (different device)
                    runparams.devices.responseDevice   = '932';
                end
            otherwise
                scr.computer = 'unknown'; warning(requestinput)
                runparams.vpixx = 0;
        end
    else
        scr.computer = 'unknown'; warning(requestinput)
        runparams.vpixx = 0;
    end

    % setup vpixx if applicable
    if runparams.vpixx == 1
        Datapixx('Open')
        Datapixx('StopAllSchedules');
        Datapixx('RegWrRd');    % Synchronize DATAPixx registers to local register cache
    end

    load_msg = ' Loading stimuli ... ';
    
    screenRect = Screen('Rect', screenNumber);

    fullscreen = runparams.fullscreen; 
    if ~fullscreen
        fullscreen=2;  %2 for half
    end

    Rect = CenterRectOnPointd( ...
    [0 0 screenRect(3)/fullscreen screenRect(4)/fullscreen], ...
    screenRect(3)/2, ...
    screenRect(4)/2);
    
    [scr.w, scr.rect] = Screen('OpenWindow', screenNumber, 127, Rect);
    [scr.screenXpixels, scr.screenYpixels] = Screen('WindowSize', scr.w);
    [scr.winWpx, scr.winHpx] = Screen('WindowSize', scr.w);
    scr.winWpx = round(scr.winWpx); scr.winHpx = round(scr.winHpx);
    
    textsize = 20;
    scr.bound = Screen('TextBounds', scr.w, load_msg);
    scr.x_mid = round(scr.screenXpixels/2);
    scr.y_mid = round(scr.screenYpixels/2);
    scr.espace = textsize*2;
    scr.linelocation = scr.y_mid - scr.espace;
    
    % Display message
    Screen('Preference', 'TextAntiAliasing',1);
    Screen('TextSize', scr.w, textsize);
    Screen('TextFont', scr.w, 'Helvetica');
    Screen('DrawText', scr.w, load_msg, scr.x_mid-scr.bound(3)/2, scr.linelocation-scr.espace, [1 1 1]);
    
    commandwindow
    % Enable alpha blending with proper blend-function. We need it
    % for drawing of smoothed points:
    Screen('BlendFunction', scr.w, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    [center(1), center(2)] = RectCenter(scr.rect);
    scr.center = center;

    scr.fps=Screen('FrameRate',scr.w);      % frames per second
    scr.ifi=Screen('GetFlipInterval', scr.w);
    if scr.fps==0
        scr.fps=1/ifi;
    end

    scr.ppd = pi * (scr.rect(3)-scr.rect(1)) / atan(scr.scr_widthcm/scr.v_distcm/2) / 360;    % pixels per degree
    
    HideCursor;	% Hide the mouse cursor
    Priority(MaxPriority(scr.w));
    
    % Do initial flip...
    vbl=Screen('Flip', scr.w);
    Screen('FillRect', scr.w,[127 127 127]); %[0 0 0])


end