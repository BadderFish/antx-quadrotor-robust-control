function out = task2_uncertain_models(cfg, task1)
%TASK2_UNCERTAIN_MODELS Build +-3 sigma ureal models and analyze samples.

fprintf('\n================ TASK 2: Uncertain modelling ================\n');

out = struct();
nSamples = 80;
rng(2526);

for i = 1:numel(cfg.axes)
    axisName = cfg.axes{i};
    axisCfg = cfg.(axisName);
    fprintf('\n-- %s axis uncertain model --\n', axisCfg.label);

    pUnc = acs_common('axis_params', cfg, axisName, 'ureal3s');
    [plantUnc, ~] = acs_common('build_axis_model', cfg, axisName, pUnc);
    CLunc = acs_common('close_axis_loop', plantUnc, task1.(axisName).controller);
    plantSamples = usample(plantUnc, nSamples);

    out.(axisName).params = pUnc;
    out.(axisName).plant = plantUnc;
    out.(axisName).closedLoop = CLunc;

    fprintf('Uncertain blocks in plant:\n');
    disp(fieldnames(pUnc));

    % Analyze uncertain plant poles/FRFs through deterministic samples.
    poles = [];
    angleZeros = [];
    for k = 1:nSamples
        poles = [poles; pole(plantSamples(:,:,k))]; %#ok<AGROW>
        zk = tzero(plantSamples(2,1,k));
        angleZeros = [angleZeros; zk(:)]; %#ok<AGROW>
    end
    out.(axisName).sampledPlantPoles = poles;
    out.(axisName).sampledAngleZeros = angleZeros;

    acs_common('plot_uncertainty_intervals', cfg, axisName, ...
        sprintf('Task 2 - %s +-3 sigma parameter intervals', axisCfg.label), ...
        sprintf('task2_%s_parameter_intervals', axisName));

    fig = figure('Visible','off', 'Name', sprintf('%s uncertain bode', axisCfg.label));
    bodemag(plantSamples); hold on;
    bodemag(task1.(axisName).plant);
    grid on;
    title(sprintf('Task 2 - %s uncertain plant Bode samples (+-3 sigma)', axisCfg.label));
    acs_common('save_figure', fig, cfg, sprintf('task2_%s_uncertain_bode_samples', axisName));
    close(fig);

    fig = figure('Visible','off', 'Name', sprintf('%s uncertain poles', axisCfg.label));
    plot(real(poles), imag(poles), '.', 'Color', [0.55 0.55 0.55]); hold on;
    plot(real(pole(task1.(axisName).plant)), imag(pole(task1.(axisName).plant)), ...
        'bx', 'LineWidth', 1.8, 'MarkerSize', 9);
    grid on; xlabel('Real'); ylabel('Imaginary');
    title(sprintf('Task 2 - %s uncertain plant pole samples (+-3 sigma)', axisCfg.label));
    acs_common('save_figure', fig, cfg, sprintf('task2_%s_uncertain_pole_samples', axisName));
    close(fig);

    fig = figure('Visible','off', 'Name', sprintf('%s uncertain zeros', axisCfg.label));
    if isempty(angleZeros)
        text(0.5, 0.5, 'No finite sampled zeros', 'HorizontalAlignment','center');
        axis off;
    else
        plot(real(angleZeros), imag(angleZeros), '.', 'Color', [0.55 0.55 0.55]); hold on;
        nominalZeros = tzero(task1.(axisName).plant(2,1));
        plot(real(nominalZeros), imag(nominalZeros), 'bx', ...
            'LineWidth', 1.8, 'MarkerSize', 9);
        grid on; xlabel('Real'); ylabel('Imaginary');
        legend('sampled zeros','nominal zeros','Location','best');
    end
    title(sprintf('Task 2 - %s uncertain angle-channel zero samples (+-3 sigma)', axisCfg.label));
    acs_common('save_figure', fig, cfg, sprintf('task2_%s_uncertain_zero_samples', axisName));
    close(fig);
end
end
