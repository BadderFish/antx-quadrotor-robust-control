%% Aerospace Control Systems exam project AA 25/26
% Robust multivariable control of the lateral/longitudinal dynamics
% of the ANT-X quadrotor.
%
% This is the main runner. It executes the project in the same order as the
% professor's task list:
%   Task 1 - nominal modelling, analysis, and controller design
%   Task 2 - uncertain lateral/longitudinal models with +-3 sigma bounds
%   Task 3 - P-Delta robust-stability analysis for the uncertain axes
%   Task 4 - robust-stability analysis including longitudinal/lateral coupling
%   Task 5 - Monte Carlo validation with Gaussian parameters and uniform gamma
%
% The code uses Control System Toolbox and Robust Control Toolbox functions
% such as ss, connect, ureal, usample, lftdata, and mussv. The forbidden
% wrappers robstab, robgain, and robustperf are deliberately not used.

clear; clc; close all;

rootDir = fileparts(mfilename('fullpath'));
addpath(fullfile(rootDir, 'src'));

cfg = acs_common('project_data', rootDir);
acs_common('prepare_output_folders', cfg);

fprintf('\nACS project runner started at %s\n', char(datetime('now')));
fprintf('Results folder: %s\n\n', cfg.paths.results);

results = struct();

results.task1 = task1_nominal_design(cfg);
results.task2 = task2_uncertain_models(cfg, results.task1);
results.task3 = task3_robustness_analysis(cfg, results.task1, results.task2);
results.task4 = task4_coupling_robustness(cfg, results.task1, results.task2);
results.task5 = task5_monte_carlo_validation(cfg, results.task1);

save(fullfile(cfg.paths.results, 'ACS_project_results.mat'), 'cfg', 'results');

fprintf('\nAll tasks completed. MATLAB data saved in:\n  %s\n', ...
    fullfile(cfg.paths.results, 'ACS_project_results.mat'));
