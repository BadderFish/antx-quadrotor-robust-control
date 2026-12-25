function out = task5_monte_carlo_validation(cfg, task1)
%TASK5_MONTE_CARLO_VALIDATION Gaussian/uniform complete-system validation.

fprintf('\n================ TASK 5: Control system validation ================\n');

rng(cfg.mc.seed);
N = cfg.mc.N;
fprintf('Monte Carlo iterations: %d\n', N);
fprintf('Parameter density: Gaussian with the slide sigma values.\n');
fprintf('Coupling density: uniform gamma in [%.1f, %.1f] deg.\n', ...
    -cfg.gammaMax*180/pi, cfg.gammaMax*180/pi);

ctrlLat = task1.lat.controller;
ctrlLon = task1.lon.controller;

latWn = zeros(N,1); latZeta = zeros(N,1); latReq = false(N,1);
lonWn = zeros(N,1); lonZeta = zeros(N,1); lonReq = false(N,1);
gamma = zeros(N,1);

latMaxCmd = zeros(N,1); latMaxCmdUnsat = zeros(N,1); latMaxActual = zeros(N,1);
lonMaxCmd = zeros(N,1); lonMaxCmdUnsat = zeros(N,1); lonMaxActual = zeros(N,1);
latFinite = false(N,1); lonFinite = false(N,1);

t = cfg.time.t;
phiSamplesDeg = zeros(N, numel(t));
thetaSamplesDeg = zeros(N, numel(t));
latDeltaSamples = zeros(N, numel(t));
lonDeltaSamples = zeros(N, numel(t));

for k = 1:N
    [pLat, ~] = acs_common('sample_axis_params_gaussian', cfg, 'lat');
    [pLon, ~] = acs_common('sample_axis_params_gaussian', cfg, 'lon');
    gamma(k) = -cfg.gammaMax + 2*cfg.gammaMax*rand();

    mLat = acs_common('numeric_axis_metrics', cfg, 'lat', pLat, ctrlLat);
    mLon = acs_common('numeric_axis_metrics', cfg, 'lon', pLon, ctrlLon);
    latWn(k) = mLat.wn; latZeta(k) = mLat.zeta; latReq(k) = mLat.meetsRequirement;
    lonWn(k) = mLon.wn; lonZeta(k) = mLon.zeta; lonReq(k) = mLon.meetsRequirement;

    simLat = acs_common('simulate_complete_doublet', cfg, pLat, pLon, gamma(k), ...
        ctrlLon, ctrlLat, 'lat', cfg.useEffortLimiter);
    simLon = acs_common('simulate_complete_doublet', cfg, pLat, pLon, gamma(k), ...
        ctrlLon, ctrlLat, 'lon', cfg.useEffortLimiter);

    latMaxCmd(k) = simLat.maxAbsDeltaCmd;
    latMaxCmdUnsat(k) = simLat.maxAbsDeltaCmdUnsat;
    latMaxActual(k) = simLat.maxAbsDeltaActual;
    latFinite(k) = simLat.finite;

    lonMaxCmd(k) = simLon.maxAbsDeltaCmd;
    lonMaxCmdUnsat(k) = simLon.maxAbsDeltaCmdUnsat;
    lonMaxActual(k) = simLon.maxAbsDeltaActual;
    lonFinite(k) = simLon.finite;

    phiSamplesDeg(k,:) = simLat.phi(:).'*180/pi;
    thetaSamplesDeg(k,:) = simLon.theta(:).'*180/pi;
    latDeltaSamples(k,:) = max(abs([simLat.deltaLon(:), simLat.deltaLat(:)]), [], 2).';
    lonDeltaSamples(k,:) = max(abs([simLon.deltaLon(:), simLon.deltaLat(:)]), [], 2).';
end

latEffortOk = latMaxCmd <= cfg.effortLimit + 1e-10;
lonEffortOk = lonMaxCmd <= cfg.effortLimit + 1e-10;
latUnsatEffortOk = latMaxCmdUnsat <= cfg.effortLimit + 1e-10;
lonUnsatEffortOk = lonMaxCmdUnsat <= cfg.effortLimit + 1e-10;
overallOk = latReq & lonReq & latFinite & lonFinite & latEffortOk & lonEffortOk;

out = struct();
out.N = N;
out.gamma = gamma;
out.lat = struct('wn', latWn, 'zeta', latZeta, 'requirementOk', latReq, ...
    'maxCmd', latMaxCmd, 'maxCmdUnsat', latMaxCmdUnsat, ...
    'maxActual', latMaxActual, 'finite', latFinite, ...
    'effortOk', latEffortOk, 'unsatEffortOk', latUnsatEffortOk);
out.lon = struct('wn', lonWn, 'zeta', lonZeta, 'requirementOk', lonReq, ...
    'maxCmd', lonMaxCmd, 'maxCmdUnsat', lonMaxCmdUnsat, ...
    'maxActual', lonMaxActual, 'finite', lonFinite, ...
    'effortOk', lonEffortOk, 'unsatEffortOk', lonUnsatEffortOk);
out.overallComplianceOk = overallOk;

fprintf('\nMonte Carlo compliance summary:\n');
fprintf('  Lateral pole requirement:      %.1f %%\n', 100*mean(latReq));
fprintf('  Longitudinal pole requirement: %.1f %%\n', 100*mean(lonReq));
fprintf('  Lateral finite simulations:    %.1f %%\n', 100*mean(latFinite));
fprintf('  Longitudinal finite sims:      %.1f %%\n', 100*mean(lonFinite));
fprintf('  Lateral limited effort <=0.05: %.1f %%\n', 100*mean(latEffortOk));
fprintf('  Longitudinal limited effort:   %.1f %%\n', 100*mean(lonEffortOk));
fprintf('  Lateral unsat demand <=0.05:   %.1f %%\n', 100*mean(latUnsatEffortOk));
fprintf('  Longitudinal unsat demand:     %.1f %%\n', 100*mean(lonUnsatEffortOk));
fprintf('  Combined limited validation:   %.1f %%\n', 100*mean(overallOk));
fprintf('  Worst limited command:         %.5f\n', ...
    max([latMaxCmd; lonMaxCmd]));
fprintf('  Worst unsaturated demand:      %.5f\n', ...
    max([latMaxCmdUnsat; lonMaxCmdUnsat]));

refDeg = acs_common('command_doublet', t, cfg.doubletAmp)*180/pi;
acs_common('plot_mc_envelope', cfg, t, refDeg, phiSamplesDeg, '\phi [deg]', ...
    'Task 5 - lateral MC angle envelope', 'task5_lateral_phi_envelope');
acs_common('plot_mc_envelope', cfg, t, refDeg, thetaSamplesDeg, '\theta [deg]', ...
    'Task 5 - longitudinal MC angle envelope', 'task5_longitudinal_theta_envelope');
acs_common('plot_mc_envelope', cfg, t, cfg.effortLimit*ones(size(t)), latDeltaSamples, ...
    'max |\delta| [-]', 'Task 5 - lateral-command MC effort envelope', ...
    'task5_lateral_effort_envelope');
acs_common('plot_mc_envelope', cfg, t, cfg.effortLimit*ones(size(t)), lonDeltaSamples, ...
    'max |\delta| [-]', 'Task 5 - longitudinal-command MC effort envelope', ...
    'task5_longitudinal_effort_envelope');

acs_common('plot_wn_zeta_scatter', cfg, latWn, latZeta, lonWn, lonZeta, gamma, ...
    'task5_wn_zeta_requirement_scatter');
acs_common('plot_running_compliance', cfg, latReq, lonReq, latEffortOk, lonEffortOk, ...
    'task5_mc_compliance_convergence');
acs_common('plot_effort_histograms', cfg, latMaxCmd, lonMaxCmd, ...
    latMaxCmdUnsat, lonMaxCmdUnsat, ...
    'Task 5 - Monte Carlo effort distributions', 'task5_effort_histograms');

fig = figure('Visible','off', 'Name', 'Monte Carlo gamma density');
histogram(gamma*180/pi, 25);
xline(-cfg.gammaMax*180/pi, 'r--');
xline(cfg.gammaMax*180/pi, 'r--');
grid on; xlabel('\gamma [deg]'); ylabel('Count');
title('Task 5 - sampled uniform coupling angle');
acs_common('save_figure', fig, cfg, 'task5_gamma_histogram');
close(fig);
end
