function out = task3_robustness_analysis(cfg, ~, task2)
%TASK3_ROBUSTNESS_ANALYSIS P-Delta robust stability of uncertain axes.

fprintf('\n================ TASK 3: Robustness analysis ================\n');

out = struct();
omega = logspace(-2, 3, 350);

for i = 1:numel(cfg.axes)
    axisName = cfg.axes{i};
    axisCfg = cfg.(axisName);
    fprintf('\n-- %s axis P-Delta/mu analysis --\n', axisCfg.label);

    CLunc = task2.(axisName).closedLoop;
    report = acs_common('pdelta_mu_analysis', CLunc, omega, sprintf('%s axis', axisCfg.label));
    out.(axisName) = report;

    if strcmp(report.status, 'ok')
        fprintf('P-Delta uncertainty dimension: %d\n', report.nDelta);
        fprintf('Peak mu upper bound %.4f at %.4f rad/s\n', ...
            report.peakMuUpper, report.peakFrequency);
        fprintf('Guaranteed RS margin from upper bound: %.4f\n', ...
            report.robustStabilityMarginLowerBound);
        fprintf('Robust stability condition max mu < 1: %d\n', report.robustlyStable);

        fig = figure('Visible','off', 'Name', sprintf('%s mu RS', axisCfg.label));
        semilogx(report.omega, report.muUpper, 'b', 'LineWidth', 1.2); hold on;
        semilogx(report.omega, report.muLower, 'b:', 'LineWidth', 1.0);
        yline(1, 'r--');
        grid on; xlabel('\omega [rad/s]'); ylabel('\mu bounds');
        title(sprintf('Task 3 - %s robust-stability mu test', axisCfg.label));
        legend('upper bound','lower bound','RS limit','Location','best');
        acs_common('save_figure', fig, cfg, sprintf('task3_%s_mu_bounds', axisName));
        close(fig);

        fig = figure('Visible','off', 'Name', sprintf('%s RS margin', axisCfg.label));
        margin = 1./report.muUpper;
        margin(~isfinite(margin)) = NaN;
        semilogx(report.omega, margin, 'm', 'LineWidth', 1.2); hold on;
        yline(1, 'r--');
        grid on; xlabel('\omega [rad/s]'); ylabel('1 / \mu upper bound');
        title(sprintf('Task 3 - %s robust-stability margin over frequency', axisCfg.label));
        legend('margin lower bound','RS limit','Location','best');
        acs_common('save_figure', fig, cfg, sprintf('task3_%s_rs_margin', axisName));
        close(fig);
    else
        fprintf('P-Delta/mussv analysis failed: %s\n', report.errorMessage);
    end
end
end
