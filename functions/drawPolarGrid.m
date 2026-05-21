function drawPolarGrid(scr, pol)

    % draw the polar grid  
    for r = pol.rangeR
        Screen('FrameOval', scr.w, pol.gridcolor, ...
            [pol.cenX-r pol.cenY-r pol.cenX+r pol.cenY+r]);
    end
    
    for th = pol.rangeTheta
        [x_, y_] = pol2cart(deg2rad(th), pol.maxR);
        x_ = x_+ pol.cenX;
        y_ = y_+ pol.cenY;
        Screen('DrawLine', scr.w, pol.gridcolor, pol.cenX, pol.cenY, x_, y_);
    end

end