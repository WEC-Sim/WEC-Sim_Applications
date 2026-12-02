function body1_hydroForceIndex = calcIndex(time)

body1_hydroForceIndex = 401;

% % Increase the mass every 10 seconds
% body1_hydroForceIndex = floor(time/10) + 1; 
% 
% if body1_hydroForceIndex > 401
%     body1_hydroForceIndex = 401; % restrict to 401 (# of hydrodata files)
% end

% % Sine Wave with 10x total index period
% sumIndex = 401;
% period = sumIndex*1;
% calmTime = 100; % time with no change to hydroIndex
% if time < calmTime
%     body1_hydroForceIndex = ceil(sumIndex/2);
% else
%     body1_hydroForceIndex = round(floor(sumIndex/2)*sin(2*pi/period*(time-calmTime)) + ceil(sumIndex/2));
% end
% 
% if body1_hydroForceIndex < 1
%     body1_hydroForceIndex = 1;
% elseif body1_hydroForceIndex > sumIndex
%     body1_hydroForceIndex = sumIndex;
% end

end
