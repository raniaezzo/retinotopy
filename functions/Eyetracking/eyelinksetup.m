function eyelinksetup(w, initials, sesNum, mfilename)

    fprintf('\n[%s]: Setting up Eyelink..\n',mfilename)
    
    Eyelink('SetAddress','192.168.1.5');
    el = EyelinkInitDefaults(w);
    EyelinkUpdateDefaults(el);
    %
    % %     Initialize the eyetracker
    Eyelink('Initialize', 'PsychEyelinkDispatchCallback');
    % %     Set up 5 point calibration
    s = Eyelink('command', 'calibration_type=HV5');
    %
    % %     Calibrate the eye tracker
    EyelinkDoTrackerSetup(el);
    %
    % %     Throw an error if calibration failed
    if s~=0
        error('link_sample_data error, status: ', s)
    end

    el = prepEyelink(w);
    
    sesFileName = sprintf('%s%d%s', initials, sesNum);

        
    ELfileName = sprintf('%s.edf', sesFileName);
    
    edfFileStatus = Eyelink('OpenFile', ELfileName);
    
    if edfFileStatus ~= 0, fprintf('Cannot open .edf file. Exiting ...');
        Eyelink('CloseFile');
        Eyelink('Shutdown');
        return; 
    else
        fprintf('\n[%s]: Succesfully openend Eyelink file..\n',mfilename)
    end
    
    %cal = EyelinkDoTrackerSetup(el); debug
    EyelinkDoTrackerSetup(el);

end