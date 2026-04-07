clc;
clear;
close all;

% Access webcam
cam = webcam;

figure
title('Traffic Sign Detection (Press any key to stop)')

while true
    
    % Capture frame
    frame = snapshot(cam);
    
    % Convert to HSV
    hsvImage = rgb2hsv(frame);
    
    % Extract channels
    H = hsvImage(:,:,1);
    S = hsvImage(:,:,2);
    V = hsvImage(:,:,3);
    
    % Detect RED color (traffic signs are usually red)
    redMask = (H < 0.05 | H > 0.95) & S > 0.5 & V > 0.5;
    
    % Morphological operations (clean noise)
    redMask = imopen(redMask, strel('disk',5));
    redMask = imclose(redMask, strel('disk',7));
    redMask = imfill(redMask, 'holes');
    
    % Find connected components
    stats = regionprops(redMask, 'BoundingBox', 'Area');
    
    % Loop through detected regions
    for i = 1:length(stats)
        
        % Filter small objects
        if stats(i).Area > 500
            
            bbox = stats(i).BoundingBox;
            
            % Draw bounding box
            frame = insertShape(frame, 'Rectangle', bbox, ...
                'Color', 'red', 'LineWidth', 3);
            
            % Simple classification based on shape
            width = bbox(3);
            height = bbox(4);
            
            if abs(width - height) < 20
                label = 'STOP / PROHIBITORY';
            else
                label = 'TRAFFIC SIGN';
            end
            
            % Put label text
            frame = insertText(frame, [bbox(1), bbox(2)-20], ...
                label, 'TextColor','yellow','BoxOpacity',0.6);
        end
    end
    
    % Show output
    imshow(frame);
    drawnow;
    
    % Press any key to stop
    if waitforbuttonpress
        break;
    end
    
end

% Release camera
clear cam;

disp('Detection stopped');