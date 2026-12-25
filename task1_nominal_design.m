function out = task1_nominal_design(cfg)
%TASK1_NOMINAL_DESIGN Nominal modelling, analysis, and cascade design.

fprintf('\n================ TASK 1: Nominal modelling and design ================\n');

out = struct();

for i = 1:numel(cfg.axes)
    axisName = cfg.axes{i};
    axisCfg = cfg.(axisName);
    fprintf('\n-- %s axis --\n', axisCfg.label);

    params = acs_common('axis_params', cfg, axisName, 'nominal');
    [plant, mat] = acs_common('build_axis_model', cfg, axisName, params);
    ctrl = acs_common('design_axis_controller', cfg, axisName);
    CL = acs_common('close_axis_loop', plant, ctrl);

    angleTF = CL(axisCfg.angleName, axisCfg.refName);
    metrics = acs_common('second_order_metrics', angleTF);
    simUnsat = acs_common('simulate_axis_doublet', cfg, axisName, params, ctrl, false);
    simLimited = acs_common('simulate_axis_doublet', cfg, axisName, params, ctrl, cfg.useEffortLimiter);

    fprintf('A matrix:\n'); disp(mat.A);
    fprintf('B matrix:\n'); disp(mat.B);
    fprintf('Open-loop plant poles:\n'); disp(pole(plant).');
    fprintf('Open-loop plant zeros to %s:\n', axisCfg.angleName); disp(tzero(plant(2,1)).');
    fprintf('Controller: K_angle=%.6g, K_rate_P=%.6g, Ki=%.6g, Kd=%.6g\n', ...
        ctrl.Kangle, ctrl.KrateP, ctrl.KrateI, ctrl.KrateD);
    fprintf('Closed-loop dominant wn=%.4f rad/s, zeta=%.4f\n', metrics.wn, metrics.zeta);
    fprintf('Nominal unsaturated doublet peak |delta| = %.5f\n', simUnsat.maxAbsDeltaUnsat);
    fprintf('Effort-limited doublet peak |delta| = %.5f\n', simLimited.maxAbsDelta);

    out.(axisName).params = params;
    out.(axisName).plant = plant;
    out.(axisName).controller = ctrl;
    out.(axisName).closedLoop = CL;
    out.(axisName).metrics = metrics;
    out.(axisName).simUnsat = simUnsat;
    out.(axisName).simLimited = simLimited;

    % Task 1 plots: poles/zeros, frequency responses, and doublet validation.
    fig = figure('Visible','off', 'Name', sprintf('%s nominal pzmap', axisCfg.label));
    pzmap(plant); grid on;
    title(sprintf('Task 1 - %s nominal plant pole-zero map', axisCfg.label));
    acs_common('save_figure', fig, cfg, sprintf('task1_%s_nominal_pzmap', axisName));
    close(fig);

    fig = figure('Visible','off', 'Name', sprintf('%s nominal bode', axisCfg.label));
    bode(plant); grid on;
    title(sprintf('Task 1 - %s nominal plant frequency response', axisCfg.label));
    acs_common('save_figure', fig, cfg, sprintf('task1_%s_nominal_bode', axisName));
    close(fig);

    fig = figure('Visible','off', 'Name', sprintf('%s closed-loop step', axisCfg.label));
    step(angleTF, 1.5); grid on;
    title(sprintf('Task 1 - %s closed-loop angle step response', axisCfg.label));
    ylabel(sprintf('%s [rad]', axisCfg.angleName));
    acs_common('save_figure', fig, cfg, sprintf('task1_%s_closed_loop_step', axisName));
    close(fig);

    acs_common('plot_pole_requirement', cfg, pole(minreal(angleTF, [], false)), ...
        sprintf('Task 1 - %s closed-loop pole requirements', axisCfg.label), ...
        sprintf('task1_%s_closed_loop_pole_requirements', axisName));

    fig = figure('Visible','off', 'Name', sprintf('%s doublet', axisCfg.label));
    tiledlayout(3,1);
    nexttile;
    plot(simLimited.t, simLimited.ref*180/pi, 'k--', ...
        simLimited.t, simLimited.angle*180/pi, 'LineWidth', 1.1);
    grid on; ylabel(sprintf('%s [deg]', axisCfg.angleName));
    legend('command','response', 'Location','best');
    title(sprintf('Task 1B - %s doublet validation', axisCfg.label));
    nexttile;
    plot(simLimited.t, simLimited.rate*180/pi, 'LineWidth', 1.1);
    grid on; ylabel(sprintf('%s [deg/s]', axisCfg.rateName));
    nexttile;
    plot(simUnsat.t, simUnsat.deltaUnsat, ':', 'LineWidth', 1.0); hold on;
    plot(simLimited.t, simLimited.delta, 'LineWidth', 1.1);
    yline(cfg.effortLimit, 'r--'); yline(-cfg.effortLimit, 'r--');
    grid on; ylabel('\delta [-]'); xlabel('Time [s]');
    legend('unsaturated demand','limited command','Location','best');
    acs_common('save_figure', fig, cfg, sprintf('task1_%s_doublet_validation', axisName));
    close(fig);
end

fprintf('\nTask 1 note: the pure unsaturated second-order cascade exceeds 0.05 at the\n');
fprintf('+10 deg to -10 deg reversal. The validation model applies a +-0.05 effort\n');
fprintf('limiter and reports the unsaturated demand separately for transparency.\n');
end
