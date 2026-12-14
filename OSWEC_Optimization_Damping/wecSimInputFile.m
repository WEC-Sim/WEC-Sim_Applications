%% Simulation Data
simu = simulationClass();
simu.simMechanicsFile = 'OSWEC.slx';
simu.mode = 'normal';
simu.explorer = 'off';
simu.stateSpace = 1;

simu.mcrMatFile = fullfile('.', 'wave_conditions', ...
    'wave_conditions_buoy_46050_2020_2021_2022_2023_2024_2025_64_clusters_damping_mcr.mat');

simu.startTime = 0;
simu.rampTime = 50;
simu.endTime = 500;

simu.solver = 'ode4';
simu.dt = 0.01;
simu.cicEndTime = 30;

%% Wave Information
waves = waveClass('irregular');
waves.height = 2.5; % overwritten by wecSimMCR
waves.period = 8.0; % overwritten by wecSimMCR
waves.spectrumType = 'JS';
waves.phaseSeed = 1;

%% Body Data
body(1) = bodyClass('../_Common_Input_Files/OSWEC/hydroData/oswec.h5');
body(1).geometryFile = '../_Common_Input_Files/OSWEC/geometry/flap.stl';
body(1).mass = 127000;
body(1).inertia = [1.85e6 1.85e6 1.85e6];

body(2) = bodyClass('../_Common_Input_Files/OSWEC/hydroData/oswec.h5');
body(2).geometryFile = '../_Common_Input_Files/OSWEC/geometry/base.stl';
body(2).mass = 999;
body(2).inertia = [999 999 999];

%% PTO and Constraint Parameters
constraint(1) = constraintClass('Constraint1');
constraint(1).location = [0 0 -10];

pto(1) = ptoClass('PTO1');
pto(1).stiffness = 0;
pto(1).location = [0 0 -8.9];

if exist('opt_damping','var')
    pto(1).damping = optDamping;
else
    pto(1).damping = 1e6;
end
