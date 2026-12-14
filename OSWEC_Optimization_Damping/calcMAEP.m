function MAEP = calcMAEP(optDamping)
% This function runs WEC-Sim for all of the wave conditions in the chosen
% cluster via wecSimMCR and returns the mean annual energy production. Can
% be passed into an optimization function to select the ideal damping.

mcr = runWaveConditions(optDamping);

% Note: negative clusterMeanpower is producing power
annualHours = 365.25*24;
clusterMeanPower = mcr.metadata(:,4);
clusterAEP = clusterMeanPower * annualHours / 1e3; % kWh

clusterProbability = mcr.metadata(:,3);
MAEP = sum(clusterProbability * clusterAEP); % kWh

end
