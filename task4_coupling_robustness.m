function out = task4_coupling_robustness(cfg, task1, task2)
%TASK4_COUPLING_ROBUSTNESS Robust-stability analysis including axis coupling.

fprintf('\n================ TASK 4: Robustness to coupling ================\n');

out = struct();

% Conservative rectangular P-Delta representation of the coupling rotation.
coupling = struct();
coupling.c = ureal('c_gamma', (cos(cfg.gammaMax)+1)/2, 'Range', [cos(cfg.gammaMax), 1]);
coupling.s = ureal('s_gamma', 0, 'Range', [-sin(cfg.gammaMax), sin(cfg.gammaMax)]);

pLat = task2.lat.params;
pLon = task2.lon.params;
plantCoupledUnc = acs_common('build_complete_coupled_model', cfg, pLat, pLon, coupling);
CLcoupledUnc = acs_common('close_complete_loop', plantCoupledUnc, ...
    task1.lon.controller, task1.lat.controller);

omega = logspace(-2, 3, 450);
report = acs_common('pdelta_mu_analysis', CLcoupledUnc, omega, 'complete coupled plant');

out.coupling = coupling;
out.plant = plantCoupledUnc;
out.closedLoop = CLcoupledUnc;
out.muReport = report;

if strcmp(report.status, 'ok')
    fprintf('Coupled P-Delta uncertainty dimension: %d\n', report.nDelta);
    fprintf('Peak mu upper bound %.4f at %.4f rad/s\n', ...
        report.peakMuUpper, report.peakFrequency);
    fprintf('Guaranteed coupled RS margin from upper bound: %.4f\n', ...
        report.robustStabilityMarginLowerBound);
    fprintf('Robust stability with coupling condition max mu < 1: %d\n', report.robustlyStable);

    fig = figure('Visible','off', 'Name', 'coupled mu RS');
    semilogx(report.omega, report.muUpper, 'b', 'LineWidth', 1.2); hold on;
    semilogx(report.omega, report.muLower, 'b:', 'LineWidth', 1.0);
    yline(1, 'r--');
    grid on; xlabel('\omega [rad/s]'); ylabel('\mu bounds');
    title('Task 4 - coupled longitudinal/lateral robust-stability mu test');
    legend('upper bound','lower bound','RS limit','Location','best');
    acs_common('save_figure', fig, cfg, 'task4_coupled_mu_bounds');
    close(fig);

    fig = figure('Visible','off', 'Name', 'coupled RS margin');
    margin = 1./report.muUpper;
    margin(~isfinite(margin)) = NaN;
    semilogx(report.omega, margin, 'm', 'LineWidth', 1.2); hold on;
    yline(1, 'r--');
    grid on; xlabel('\omega [rad/s]'); ylabel('1 / \mu upper bound');
    title('Task 4 - coupled robust-stability margin over frequency');
    legend('margin lower bound','RS limit','Location','best');
    acs_common('save_figure', fig, cfg, 'task4_coupled_rs_margin');
    close(fig);
else
    fprintf('Coupled P-Delta/mussv analysis failed: %s\n', report.errorMessage);
end

% Extra deterministic diagnostic using the exact rotation gamma on a grid. This
% complements the conservative c/s P-Delta embedding above.
gammas = linspace(-cfg.gammaMax, cfg.gammaMax, 41);
maxRealPoleByGamma = zeros(size(gammas));
for k = 1:numel(gammas)
    Acl = acs_common('complete_closed_loop_matrix', cfg, ...
        acs_common('axis_params', cfg, 'lat', 'nominal'), ...
        acs_common('axis_params', cfg, 'lon', 'nominal'), gammas(k), ...
        task1.lon.controller, task1.lat.controller);
    maxRealPoleByGamma(k) = max(real(eig(Acl)));
end
[maxRealPole, worstIdx] = max(maxRealPoleByGamma);
out.exactGammaGrid = struct('gamma', gammas, ...
    'maxRealPole', maxRealPoleByGamma, ...
    'worstMaxRealPole', maxRealPole, ...
    'worstGamma', gammas(worstIdx));
fprintf('Exact nominal gamma grid max real closed-loop pole: %.5f\n', maxRealPole);

fig = figure('Visible','off', 'Name', 'exact gamma pole sweep');
plot(gammas*180/pi, maxRealPoleByGamma, 'LineWidth', 1.3); hold on;
plot(gammas(worstIdx)*180/pi, maxRealPole, 'rx', 'LineWidth', 1.8, 'MarkerSize', 9);
yline(0, 'r--');
grid on; xlabel('\gamma [deg]'); ylabel('Max real closed-loop pole');
title('Task 4 - exact nominal coupling-angle pole sweep');
legend('max real pole','worst grid point','stability boundary','Location','best');
acs_common('save_figure', fig, cfg, 'task4_exact_gamma_pole_sweep');
close(fig);
end
