function runparams = inputmonitoring(runparams)

    % KbName will switch its internal naming
    % scheme from the operating system specific scheme (which was used in
    % the old Psychtoolboxes on MacOS-9 and on Windows) to the MacOS-X
    % naming scheme, thereby allowing to use one common naming scheme for
    % all operating systems
    KbName('UnifyKeyNames');
    
    if ~isfield(runparams, 'devices')
        devices.autoselect = 1;
    else
        devices = runparams.devices;
    end

    % Code to identify "escape" key
    devices.escapekeycode = KbName('ESCAPE');
    devices.responsecodes = KbName({'1!';'2@';'3#';'4$';'6^';'7&';'8*';'9('; ...
        '1';'2';'3';'4';'6';'7';'8';'9';'a';'b';'c';'d';'e';'f';'g';'h';'i'; ...
        'j';'k';'l';'m';'n';'o';'p';'q';'r';'s';'t';'u';'v';'w';'x';'y';'z'});
    %----------------------------------------------------%

    

    [keyboardIndices, productNames, ~] = GetKeyboardIndices;

    % make an informed guess on what the keyboard is
    if ~isfield(devices,'keyboard') || ~isfield(devices,'responseDevice')

        idxDefault = find(contains(productNames, 'Keyboard', 'IgnoreCase', true), 1);
        
        devices.keyboard    = keyboardIndices(idxDefault);
        devices.responsebox = keyboardIndices(idxDefault);

    else % in this case, you have the info from screensetup

        idx = find(strcmp(productNames, devices.keyboard), 1);
        devices.keyboard = keyboardIndices(find(idx,1));
    
        idx = find(strcmp(productNames, devices.responseDevice), 1);
        devices.responsebox = keyboardIndices(find(idx,1));
    end
    runparams.devices = devices;
end