% Visualize and save response after each case
eq_index = body(1).variableHydro.hydroForceIndexInitial;

if ~exist('mcr','var')
    % Visualize results when not an MCR run
    output.plotForces(1,3);
    output.plotResponse(1,3);

    figure()
    plot(output.bodies(1).time, output.bodies(1).position(:,3), ...
         output.bodies(1).time, bemDepths(output.bodies(1).hydroForceIndex), '--');
    xlabel('Time (s)');
    ylabel('CG depth (m)');
    legend('Body position','Hydrodata utilized');
    title('Verification of hydrodynamic data indexing');

    % Plot IRF contour 
    f = figure();
    time = 0:simu.cicDt:simu.cicEndTime;
    state = bemDepths;
    dof = 3;
    irf = squeeze(body(1).variableHydro.radiationIrfSurface(:,dof,dof,:));
    contourf(time, state, irf', 50, 'LineColor', 'none');
    xlabel('Time History (s)');
    ylabel('Depth (m)');
    colorbar;
    title('Varying Radiation IRF Contour');
    saveas(f, 'irf_contour.jpeg');

    % Optionally draw line on top of contour
    hold on
    nt = length(output.bodies(1).time);
    inds = [nt-simu.cicEndTime/simu.dtOut nt];
    index_trace = output.bodies(1).hydroForceIndex(inds(1):inds(2));
    state_trace = state(index_trace);
    time_trace = output.bodies(1).time(inds(2)) - output.bodies(1).time(inds(1):inds(2));
    plot(time_trace, state_trace, 'r--');
    legend('IRF Contour','State history')
    saveas(f, 'irf_contour_traced.jpeg');
    hold off

    % Plot instantaneous IRF used at end of simulation;
    instantaneous_irf = nan(1,length(time_trace));
    irf_3m = nan(1,length(time_trace));
    irf_eq = nan(1,length(time_trace));
    irf_15m = nan(1,length(time_trace));
    for it = 1:length(time_trace)
        s = state_trace(it);
        t = time_trace(it);
        [~,s_ind] = min(abs(state-s));
        [~,t_ind] = min(abs(time-t));
        instantaneous_irf(it) = irf(t_ind, s_ind);
        irf_3m(it) = irf(t_ind, 1);
        irf_eq(it) = irf(t_ind, eq_index);
        irf_15m(it) = irf(t_ind, end);
    end
    f = figure();
    plot(time_trace, instantaneous_irf,...
         time_trace, irf_eq, '--');
    hold on
    plot(time_trace, irf_3m, '-.k');
    plot(time_trace, irf_15m, ':k');
    hold off
    legend('Variable hydro', sprintf('%.1fm depth (equilibrium)', abs(bemDepths(eq_index))),'3m depth', '15m depth');
    xlabel('Time History (s)');
    ylabel('IRF magnitude');
    title('Instantaneous IRF Samples');
    saveas(f, 'irf_instant.jpeg');

    % Plot IRF surface
    f = figure();
    surf(time, state, irf','EdgeColor','none');
    xlabel('Time History (s)');
    ylabel('Depth (m)');
    zlabel('IRF magnitude');
    title('Varying Radiation IRF Surface');
    colorbar;
    view(-14, 42)
    saveas(f, 'irf_surface.jpeg');
else
    % Save relevant data during MCR runs
    if imcr==1
        % Initialize the mcr output structure
        mcrOut = struct();
        mcrOut.header = mcr.header;
        mcrOut.cases = mcr.cases;
    end
    % Save MCR data
    mcrOut.PTO_motion_amplitude(imcr) = PTO_motion_amplitude;
    mcrOut.PTO_motion_period(imcr) = PTO_motion_period;
    mcrOut.time(:,imcr) = output.bodies(1).time;
    mcrOut.position(:,imcr) = output.bodies(1).position(:,3);
    mcrOut.velocity(:,imcr) = output.bodies(1).velocity(:,3);
    mcrOut.acceleration(:,imcr) = output.bodies(1).acceleration(:,3);
    mcrOut.forceTotal(:,imcr) = output.bodies(1).forceTotal(:,3);
    mcrOut.forceExcitation(:,imcr) = output.bodies(1).forceExcitation(:,3); % only relevant in wave cases
    mcrOut.forceRadiationDamping(:,imcr) = output.bodies(1).forceRadiationDamping(:,3);
    mcrOut.forceAddedMass(:,imcr) = output.bodies(1).forceAddedMass(:,3);
    % mcrOut.forceRestoring(:,imcr) = output.bodies(1).forceRestoring(:,3); % should always be zero
    % mcrOut.forceMorisonAndViscous(:,imcr) = output.bodies(1).forceMorisonAndViscous(:,3); % not variable hydro informed
    % mcrOut.forceLinearDamping(:,imcr) = output.bodies(1).forceLinearDamping(:,3); % not variable hydro informed
    if body.variableHydro.option == 0
        mcrOut.hydroForceIndex(:,imcr) = 0;
    else
        mcrOut.hydroForceIndex(:,imcr) = output.bodies(1).hydroForceIndex(:);
    end

    if imcr == length(mcr.cases)
        if isequal(waves.type, 'noWave')
            str1 = [num2str(PTO_motion_period) 's_period'];
        elseif isequal(waves.type, 'noWaveCIC')
            str1 = ['cic_' num2str(PTO_motion_period) 's_period'];
        end
        outputfile = ['ws_output_' str1 '.mat'];
        save(outputfile, "mcrOut", '-v7.3');

        % plotMCR
    end
end
