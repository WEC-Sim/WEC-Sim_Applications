%% Simulation Data
simu = simulationClass();                       % Initialize Simulation Class
simu.simMechanicsFile = 'oc4_VarMass.slx';    % Specify Simulink Model File
simu.mode = 'normal';                           % Specify Simulation Mode ('normal','accelerator','rapid-accelerator')
simu.explorer = 'on';                           % Turn SimMechanics Explorer (on/off)
simu.startTime = 0;                             % Simulation Start Time [s]
simu.rampTime = 100;                              % Wave Ramp Time [s]
simu.endTime = 4120;                             % Simulation End Time [s]        
simu.solver = 'ode4';                           % simu.solver = 'ode4' for fixed step & simu.solver = 'ode45' for variable step 
simu.dt = 0.1;                                 % Simulation Time-Step [s]
simu.cicEndTime = 15;                           % Specify CI Time [s]
simu.dtOut = 0.1;
simu.rho = 1025;

%% Wave Information
% Regular Waves  
waves = waveClass('noWave');           % Initialize Wave Class and Specify Type                                 
% waves.height = 1;                     % Wave Height [m]
waves.period = 8;                       % Wave Period [s]

%% Body Data
% Define h5 files for the OC4
rho = 1025;
draftVals = 18:0.01:22;
numDraftVals = length(draftVals);

for ii = 1:length(draftVals)
    h5Files{ii} = ['../BEM/depth_' num2str(draftVals(ii), '%.2f'), '.h5'];
    inertiaVals(ii,:) = table2array(readtable(['../BEM/depth_' num2str(draftVals(ii), '%.2f') '_inertiaMatrix.csv']));  % Moment of Inertia [kg*m^2]
    massVals(ii) = table2array(readtable(['../BEM/depth_' num2str(draftVals(ii), '%.2f') '_mass.csv']));  % Mass (kg)
end

% INPUT 
% Define Initial Draft for the Simulation
draftInitial = 22; % m (range is 18 to 22 m)
hydroIndexInitial = find(draftVals == draftInitial);

% OC4
body(1) = bodyClass(h5Files);
body(1).geometryFile = '../BEM/OC4_Semisub.stl';
body(1).mass = massVals(hydroIndexInitial);
body(1).inertia = inertiaVals(hydroIndexInitial,:);
body(1).initial.displacement = [0, 0, -1*(massVals(hydroIndexInitial) - massVals(1))/(rho*386.7983)];
body(1).variableHydro.option = 1;
body(1).variableHydro.hydroForceIndexInitial = 1;
body(1).variableHydro.mass = massVals; % 'equilibrium' for each sphere size. If not set, equilibrium will be assumed by WEC-Sim.
body(1).variableHydro.inertia = inertiaVals;

%% PTO and Constraint Parameters
% Floating (6DOF) Joint
constraint(1) = constraintClass('Constraint1'); % Initialize Constraint Class for Constraint1
constraint(1).location = [0 0 0];               % Constraint Location [m]
