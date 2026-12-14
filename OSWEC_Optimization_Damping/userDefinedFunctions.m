% userDefinedFunctions.m
% For each MCR case:
% calculate mean absorbed power.
% After all MCR cases:
% calculate weighted AEP for each damping value.

%% Detect MCR run
isMcrRun = exist('mcr', 'var') && exist('imcr', 'var') && isfield(mcr, 'cases');

if ~isMcrRun
    return
end

%% Results setup

project_folder = fileparts(which('wecSimInputFile.m'));
results_folder = fullfile(project_folder, 'mcr_results');

if ~exist(results_folder, 'dir')
    mkdir(results_folder);
end

case_results_mat = fullfile(results_folder, 'oswec_mcr_case_results.mat');
case_results_csv = fullfile(results_folder, 'oswec_mcr_case_results.csv');
summary_csv = fullfile(results_folder, 'oswec_damping_summary.csv');
summary_mat = fullfile(results_folder, 'oswec_damping_summary.mat');


%% Initialize storage on first MCR case
nCases = size(mcr.cases, 1);
if imcr == 1
    clusterMeanPower = NaN(nCases, 1);
end

% Remove wave ramp from power calculation
iRamp = simu.rampTime/simu.dtOut;
clusterMeanPower(imcr) = mean(output.ptos(1).powerInternalMechanics(iRamp:end,5)); % negative is producing power
