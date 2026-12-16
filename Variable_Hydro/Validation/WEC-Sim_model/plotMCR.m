% Load MCR dataset
period = 10;
cic = 'cic_'; % '' or 'cic_'
outputfile = ['ws_output_' cic num2str(period) 's_period.mat'];
load(outputfile);
cicTime = 30;
volume = pi/4*25^2*5;
density = 1000;
g = 9.81;
diameter = 25;
height = 5;

%% Analytical/experimental results
analytical.time = 0:0.01:50;
analytical.position = -6.5 + cfdData.PTO_motion_amplitude .* sin(2*pi/period*analytical.time');
analytical.velocity = cfdData.PTO_motion_amplitude*2*pi/period .* cos(2*pi/period*analytical.time');
analytical.acceleration = cfdData.PTO_motion_amplitude*(2*pi/period)^2 .* sin(2*pi/period*analytical.time');
analytical.addedMass = 8/3*density*(diameter/2)^3;
analytical.ca = analytical.addedMass / (density*volume);
analytical.cm = analytical.ca+1;
analytical.cd = 1.12;
analytical.area = pi/4*diameter^2;
analytical.force = density*analytical.cm*volume*analytical.acceleration + ...
                   1/2*density*analytical.cd*analytical.area*analytical.velocity.*abs(analytical.velocity) + ...
                   density*volume*g;

%% Read CFD data
cfdFile = fullfile('CFD_Data/CalmWater.xlsx');
cfdData025 = readmatrix(cfdFile, 'Sheet', 'Amp0.25');
cfdData075 = nan(size(cfdData025));
cfdData25 = readmatrix(cfdFile, 'Sheet', 'Amp2.5');
cfdData40 = readmatrix(cfdFile, 'Sheet', 'Amp4.0');
cfdData50 = readmatrix(cfdFile, 'Sheet', 'Amp5.0');
cfdData60 = nan(size(cfdData025));
cfdData.time = [cfdData025(:,1) cfdData075(:,1) cfdData25(:,1) cfdData40(:,1) cfdData50(:,1) cfdData60(:,1)];
cfdData.position = [cfdData025(:,2) cfdData075(:,2) cfdData25(:,2) cfdData40(:,2) cfdData50(:,2) cfdData60(:,2)];
cfdData.force = [cfdData025(:,5) cfdData075(:,3) cfdData25(:,3) cfdData40(:,3) cfdData50(:,3) cfdData60(:,3)];
cfdData.PTO_motion_period = [10 10 10 10 10 10];
cfdData.PTO_motion_amplitude = [0.25 0.75 2.5 4.0 5.0 6.0];

[m,ind_cfd_max] = max(cfdData.position);
time_peak = cfdData.time(ind_cfd_max(1), :);
cfdData.timeshift = time_peak - 10/4;
cfdData.time = cfdData.time - cfdData.timeshift;


%% Visualize results
% skip 5m and 6m amplitudes at the 6.5m depth because they emerge from the water
% Skip 0.75m amplitude - no CFD data
anDataInds = [1 3 4]; % 0.25m, 2.5m, 4m
cfdDataInds = [1 3 4]; % 0.25m, 2.5m, 4m
wsVHDataInds = [1 3 4]; % 0.25m, 2.5m, 4m
wsDataInds = wsVHDataInds+6; % 0.25m, 2.5m, 4m
lineStyles = {'-','--',':','-.'}; % WSVH, WS, CFD

colors = orderedcolors("gem");
legendString = ["WSVH, A="+string(mcrOut.PTO_motion_amplitude(wsVHDataInds)) ...
    "WS, A="+string(mcrOut.PTO_motion_amplitude(wsDataInds)) ...
    "CFD, A="+string(cfdData.PTO_motion_amplitude(cfdDataInds))...
    "Analytical, A="+string(cfdData.PTO_motion_amplitude(cfdDataInds))];
xlims = [2 4];
figure()
hold on
for i = wsVHDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), mcrOut.position(:,i), lineStyles{1}, 'Color', colors(i,:));
end
for i = wsDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), mcrOut.position(:,i), lineStyles{2}, 'Color', colors(i-6,:));
end
if period == 10
    for i = cfdDataInds
        plot(cfdData.time(:,i)/cfdData.PTO_motion_period(1,i), cfdData.position(:,i), lineStyles{3}, 'Color', colors(i,:));
    end
    for i = anDataInds
        plot(analytical.time/cfdData.PTO_motion_period(1,i), analytical.position(:,i), lineStyles{4}, 'Color', colors(i,:));
    end
end
hold off
title(['Position profile of the CB (' num2str(period) 's period)']);
legend(legendString);
xlabel('Normalized time (-)');
ylabel('Position (m)');
xlim(xlims);

figure()
tiledlayout(3,1);
nexttile
hold on
for i = wsVHDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), -mcrOut.forceRadiationDamping(:,i), lineStyles{1}, 'Color', colors(i,:));
end
for i = wsDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), -mcrOut.forceRadiationDamping(:,i), lineStyles{2}, 'Color', colors(i-6,:));
end
hold off
title(['Radiation force across motion amplitudes (' num2str(period) 's period)']);
legend(legendString(1:length(wsVHDataInds)+length(wsDataInds)));
xlabel('Normalized time (-)');
ylabel('Force (N)');
xlim(xlims);

nexttile
hold on
for i = wsVHDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), -mcrOut.forceAddedMass(:,i), lineStyles{1}, 'Color', colors(i,:));
end
for i = wsDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), -mcrOut.forceAddedMass(:,i), lineStyles{2}, 'Color', colors(i-6,:));
end
hold off
title(['Added mass force across motion amplitudes (' num2str(period) 's period)']);
legend(legendString(1:length(wsVHDataInds)+length(wsDataInds)));
xlabel('Normalized time (-)');
ylabel('Force (N)');
xlim(xlims);

for j = 1:2
    if j==1
        nexttile
    else
        figure()
    end
    hold on
    for i = wsVHDataInds
        plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), mcrOut.forceTotal(:,i)+volume*density*g, lineStyles{1}, 'Color', colors(i,:));
    end
    for i = wsDataInds
        plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), mcrOut.forceTotal(:,i)+volume*density*g, lineStyles{2}, 'Color', colors(i-6,:));
    end
    if period == 10
        for i = cfdDataInds
            plot(cfdData.time(:,i)/cfdData.PTO_motion_period(1,i), cfdData.force(:,i), lineStyles{3}, 'Color', colors(i,:));
        end
        for i = anDataInds
            plot(analytical.time/cfdData.PTO_motion_period(1,i), analytical.force(:,i), lineStyles{4}, 'Color', colors(i,:));
        end
    end
    hold off
    title(['Total force across motion amplitudes (' num2str(period) 's period)']);
    legend(legendString);
    xlabel('Normalized time (-)');
    ylabel('Force (N)');
    xlim(xlims);
end

% plot hydro force index
xlims = [2 4];

figure()
hold on
for i = wsVHDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), mcrOut.hydroForceIndex(:,i), lineStyles{1}, 'Color', colors(i,:));
end
for i = wsDataInds
    plot(mcrOut.time(:,i)/mcrOut.PTO_motion_period(:,i), mcrOut.hydroForceIndex(:,i), lineStyles{2}, 'Color', colors(i-6,:));
end
hold off
title(['Hydro Force index (' num2str(period) 's period)']);
legend(legendString(1:length(wsVHDataInds)+length(wsDataInds)));
xlabel('Normalized time (-)');
ylabel('Index ()');
xlim(xlims);
