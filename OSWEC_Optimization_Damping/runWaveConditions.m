function mcr = runWaveConditions(optDamping)
% This function runs WEC-Sim for all of the wave conditions in the chosen
% cluster via wecSimMCR and returns the mean annual energy production. Can
% be passed into an optimization function to select the ideal damping.

% wecSimMCR is a script, so it does not take in or return variables. It
% will use optDamping and define clusterMeanPower
wecSimMCR;
mcr.metadata(:,4) = clusterMeanPower;
mcr.metadata_header{1,4} = 'clusterMeanPower'; % negative is producing power

% Save MCR file
if exist('mcr_results', 'dir') ~= 7
    mkdir('mcr_results');
end
outputFile = fullfile('mcr_results',sprintf('%.0f_results.mat', optDamping));
save(outputFile,'mcr');

end
