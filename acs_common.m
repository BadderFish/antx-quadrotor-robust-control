function varargout = acs_common(action, varargin)
%ACS_COMMON Shared utilities for the ACS project task files.
%
% The public project structure is intentionally compact:
%   run_ACS_project.m
%   task1_nominal_design.m
%   task2_uncertain_models.m
%   task3_robustness_analysis.m
%   task4_coupling_robustness.m
%   task5_monte_carlo_validation.m
%   acs_common.m
%
% All modelling, plotting, sampling, and simulation helpers are routed through
% this common file so the submitted folder does not contain many small functions.

switch lower(string(action))
    case "project_data"
        varargout{1} = local_project_data(varargin{1});
    case "prepare_output_folders"
        local_prepare_output_folders(varargin{1});
    case "axis_params"
        if numel(varargin) >= 4
            varargout{1} = local_axis_params(varargin{1}, varargin{2}, varargin{3}, varargin{4});
        else
            varargout{1} = local_axis_params(varargin{1}, varargin{2}, varargin{3}, []);
        end
    case "sample_axis_params_gaussian"
        [varargout{1}, varargout{2}] = local_sample_axis_params_gaussian(varargin{1}, varargin{2});
    case "build_axis_model"
        [varargout{1}, varargout{2}] = local_build_axis_model(varargin{1}, varargin{2}, varargin{3});
    case "design_axis_controller"
        varargout{1} = local_design_axis_controller(varargin{1}, varargin{2});
    case "build_axis_controller"
        varargout{1} = local_build_axis_controller(varargin{1});
    case "close_axis_loop"
        varargout{1} = local_close_axis_loop(varargin{1}, varargin{2});
    case "command_doublet"
        varargout{1} = local_command_doublet(varargin{1}, varargin{2});
    case "second_order_metrics"
        varargout{1} = local_second_order_metrics(varargin{1});
    case "save_figure"
        local_save_figure(varargin{1}, varargin{2}, varargin{3});
    case "simulate_axis_doublet"
        varargout{1} = local_simulate_axis_doublet(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5});
    case "axis_closed_loop_matrix"
        varargout{1} = local_axis_closed_loop_matrix(varargin{1}, varargin{2}, varargin{3}, varargin{4});
    case "numeric_axis_metrics"
        varargout{1} = local_numeric_axis_metrics(varargin{1}, varargin{2}, varargin{3}, varargin{4});
    case "pdelta_mu_analysis"
        varargout{1} = local_pdelta_mu_analysis(varargin{1}, varargin{2}, varargin{3});
    case "build_complete_coupled_model"
        varargout{1} = local_build_complete_coupled_model(varargin{1}, varargin{2}, varargin{3}, varargin{4});
    case "close_complete_loop"
        varargout{1} = local_close_complete_loop(varargin{1}, varargin{2}, varargin{3});
    case "complete_closed_loop_matrix"
        varargout{1} = local_complete_closed_loop_matrix(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5}, varargin{6});
    case "simulate_complete_doublet"
        varargout{1} = local_simulate_complete_doublet(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5}, varargin{6}, varargin{7}, varargin{8});
    case "plot_mc_envelope"
        local_plot_mc_envelope(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5}, varargin{6}, varargin{7});
    case "plot_pole_requirement"
        local_plot_pole_requirement(varargin{1}, varargin{2}, varargin{3}, varargin{4});
    case "plot_uncertainty_intervals"
        local_plot_uncertainty_intervals(varargin{1}, varargin{2}, varargin{3}, varargin{4});
    case "plot_wn_zeta_scatter"
        local_plot_wn_zeta_scatter(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5}, varargin{6}, varargin{7});
    case "plot_running_compliance"
        local_plot_running_compliance(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5}, varargin{6});
    case "plot_effort_histograms"
        local_plot_effort_histograms(varargin{1}, varargin{2}, varargin{3}, varargin{4}, varargin{5}, varargin{6}, varargin{7});
    otherwise
        error('Unknown acs_common action "%s".', action);
end
end

function cfg = local_project_data(rootDir)
cfg = struct();
cfg.paths.root = rootDir;
cfg.paths.results = fullfile(rootDir, 'results');
cfg.paths.figures = fullfile(cfg.paths.results, 'figures');
cfg.paths.logs = fullfile(cfg.paths.results, 'logs');

cfg.g = 9.81;
cfg.Tder = 0.02;
cfg.doubletAmp = 10*pi/180;
cfg.gammaMax = 15*pi/180;
cfg.effortLimit = 0.05;
cfg.useEffortLimiter = true;

cfg.time.dt = 0.005;
cfg.time.tFinal = 6;
cfg.time.t = (0:cfg.time.dt:cfg.time.tFinal).';

cfg.req.wnMin = 10;
cfg.req.zetaMin = 0.9;
cfg.design.wn = 10.3;
cfg.design.zeta = 0.95;

cfg.mc.N = 500;
cfg.mc.seed = 2526;

cfg.lat.axis = 'lat';
cfg.lat.label = 'lateral';
cfg.lat.rateName = 'p';
cfg.lat.angleName = 'phi';
cfg.lat.inputName = 'delta_lat';
cfg.lat.refName = 'phi_ref';
cfg.lat.stateNames = {'v','p','phi'};
cfg.lat.paramNames = {'Yv','Yp','Lp','Ydel','Ldel'};
cfg.lat.nominal = [-0.1068, -0.1192,  2.6478,  10.1647, 450.7085];
cfg.lat.sigmaPct = [4, 2, 2, 1.5, 1]/100;

cfg.lon.axis = 'lon';
cfg.lon.label = 'longitudinal';
cfg.lon.rateName = 'q';
cfg.lon.angleName = 'theta';
cfg.lon.inputName = 'delta_long';
cfg.lon.refName = 'theta_ref';
cfg.lon.stateNames = {'u','q','theta'};
cfg.lon.paramNames = {'Xu','Xq','Mq','Xdel','Mdel'};
cfg.lon.nominal = [-0.1068,  0.1192, -2.6478, -10.1647, 450.7085];
cfg.lon.sigmaPct = [4, 2, 2, 1.5, 1]/100;

cfg.axes = {'lat','lon'};
end

function local_prepare_output_folders(cfg)
folders = {cfg.paths.results, cfg.paths.figures, cfg.paths.logs};
for k = 1:numel(folders)
    if ~exist(folders{k}, 'dir')
        mkdir(folders{k});
    end
end
end

function p = local_axis_params(cfg, axisName, mode, sample)
axisCfg = cfg.(axisName);
names = axisCfg.paramNames;
nom = axisCfg.nominal;
sigmaPct = axisCfg.sigmaPct;
p = struct();

switch lower(mode)
    case 'nominal'
        vals = nom;
        for k = 1:numel(names)
            p.(names{k}) = vals(k);
        end
    case 'ureal3s'
        for k = 1:numel(names)
            uncName = sprintf('%s_%s', axisName, names{k});
            p.(names{k}) = ureal(uncName, nom(k), ...
                'Percentage', 100*3*sigmaPct(k));
        end
    case 'sample'
        vals = sample;
        for k = 1:numel(names)
            p.(names{k}) = vals(k);
        end
    otherwise
        error('Unknown parameter mode "%s".', mode);
end
end

function [p, values] = local_sample_axis_params_gaussian(cfg, axisName)
axisCfg = cfg.(axisName);
nom = axisCfg.nominal;
sigma = abs(nom).*axisCfg.sigmaPct;
values = nom + sigma.*randn(size(nom));
p = local_axis_params(cfg, axisName, 'sample', values);
end

function [sys, mat] = local_build_axis_model(cfg, axisName, p)
g = cfg.g;
switch lower(axisName)
    case 'lat'
        A = [p.Yv, p.Yp,  g; ...
             0,    p.Lp,  0; ...
             0,    1,     0];
        B = [p.Ydel; p.Ldel; 0];
        axisCfg = cfg.lat;
    case 'lon'
        A = [p.Xu, p.Xq, -g; ...
             0,    p.Mq,  0; ...
             0,    1,     0];
        B = [p.Xdel; p.Mdel; 0];
        axisCfg = cfg.lon;
    otherwise
        error('Unknown axis "%s".', axisName);
end

C = [0 1 0; 0 0 1];
D = zeros(2,1);
sys = ss(A, B, C, D);
sys.InputName = {axisCfg.inputName};
sys.OutputName = {axisCfg.rateName, axisCfg.angleName};
sys.StateName = axisCfg.stateNames;
mat = struct('A', A, 'B', B, 'C', C, 'D', D);
end

function ctrl = local_design_axis_controller(cfg, axisName)
axisCfg = cfg.(axisName);
p = local_axis_params(cfg, axisName, 'nominal', []);
switch lower(axisName)
    case 'lat'
        rateA = p.Lp;
        rateB = p.Ldel;
    case 'lon'
        rateA = p.Mq;
        rateB = p.Mdel;
    otherwise
        error('Unknown axis "%s".', axisName);
end

wn = cfg.design.wn;
zeta = cfg.design.zeta;
alpha = 2*zeta*wn;
beta = wn^2;

ctrl = struct();
ctrl.axis = axisName;
ctrl.rateName = axisCfg.rateName;
ctrl.angleName = axisCfg.angleName;
ctrl.refName = axisCfg.refName;
ctrl.inputName = axisCfg.inputName;
ctrl.KrateP = (alpha + rateA)/rateB;
ctrl.KrateI = 0.005;
ctrl.KrateD = 2e-5;
ctrl.Kangle = beta/(rateB*ctrl.KrateP);
ctrl.Tder = cfg.Tder;
ctrl.wnDesign = wn;
ctrl.zetaDesign = zeta;
ctrl.initialEffort10deg = ctrl.KrateP*ctrl.Kangle*cfg.doubletAmp;
ctrl.initialEffort20deg = ctrl.KrateP*ctrl.Kangle*2*cfg.doubletAmp;
ctrl.effortLimited = cfg.useEffortLimiter;
ctrl.effortLimit = cfg.effortLimit;
end

function K = local_build_axis_controller(ctrl)
inputNames = {ctrl.refName, ctrl.rateName, ctrl.angleName};
outputName = {ctrl.inputName};
Kp = ctrl.KrateP;
Ki = ctrl.KrateI;
Kd = ctrl.KrateD;
Ka = ctrl.Kangle;
T = ctrl.Tder;
useI = abs(Ki) > 0;
useD = abs(Kd) > 0;
n = double(useI) + double(useD);
D = [Kp*Ka, -Kp, -Kp*Ka];

if n == 0
    K = ss([], [], [], D);
else
    A = zeros(n);
    B = zeros(n, 3);
    C = zeros(1, n);
    stateNames = {};
    idx = 0;
    if useI
        idx = idx + 1;
        B(idx,:) = [Ka, -1, -Ka];
        C(idx) = Ki;
        stateNames{idx} = sprintf('int_%s', ctrl.rateName);
    end
    if useD
        idx = idx + 1;
        A(idx,idx) = -1/T;
        B(idx,:) = [0, -1/T, 0];
        C(idx) = -Kd/T;
        D(2) = D(2) - Kd/T;
        stateNames{idx} = sprintf('der_%s', ctrl.rateName);
    end
    K = ss(A, B, C, D);
    K.StateName = stateNames;
end
K.InputName = inputNames;
K.OutputName = outputName;
end

function CL = local_close_axis_loop(plant, ctrl)
K = local_build_axis_controller(ctrl);
CL = connect(plant, K, ctrl.refName, ...
    {ctrl.rateName, ctrl.angleName, ctrl.inputName});
CL.InputName = {ctrl.refName};
CL.OutputName = {ctrl.rateName, ctrl.angleName, ctrl.inputName};
end

function r = local_command_doublet(t, amp)
r = zeros(size(t));
r(t >= 1 & t < 3) = amp;
r(t >= 3 & t < 5) = -amp;
end

function metrics = local_second_order_metrics(sysAngle)
sysMin = minreal(sysAngle, [], false);
p = pole(sysMin);
p = p(real(p) < -1e-8);
if isempty(p)
    metrics = struct('wn', NaN, 'zeta', NaN, 'poles', p, ...
        'meetsRequirement', false, 'stepInfo', struct());
    return;
end
complexPoles = p(abs(imag(p)) > 1e-3);
if ~isempty(complexPoles)
    [~, idx] = sort(real(complexPoles), 'descend');
    pd = complexPoles(idx(1));
else
    [~, idx] = sort(real(p), 'descend');
    pd = p(idx(1));
end
wn = abs(pd);
zeta = -real(pd)/wn;
try
    st = stepinfo(sysMin);
catch
    st = struct();
end
metrics = struct('wn', wn, 'zeta', zeta, 'poles', p, ...
    'stepInfo', st, 'meetsRequirement', wn >= 10 && zeta >= 0.9);
end

function local_save_figure(fig, cfg, fileStem)
pngFile = fullfile(cfg.paths.figures, [fileStem '.png']);
figFile = fullfile(cfg.paths.figures, [fileStem '.fig']);
try
    exportgraphics(fig, pngFile, 'Resolution', 160);
catch
    saveas(fig, pngFile);
end
savefig(fig, figFile);
end

function sim = local_simulate_axis_doublet(cfg, axisName, params, ctrl, applyLimiter)
t = cfg.time.t;
dt = cfg.time.dt;
r = local_command_doublet(t, cfg.doubletAmp);
[~, mat] = local_build_axis_model(cfg, axisName, params);
A = double(mat.A);
B = double(mat.B);
x = zeros(3,1);
z = 0;
eta = 0;
rate = zeros(size(t));
angle = zeros(size(t));
deltaUnsat = zeros(size(t));
delta = zeros(size(t));

for k = 1:numel(t)
    rate(k) = x(2);
    angle(k) = x(3);
    eRate = ctrl.Kangle*(r(k) - angle(k)) - rate(k);
    deltaUnsat(k) = ctrl.KrateP*eRate + ctrl.KrateI*z + ...
        ctrl.KrateD/ctrl.Tder*(-rate(k) - eta);
    if applyLimiter
        delta(k) = min(max(deltaUnsat(k), -cfg.effortLimit), cfg.effortLimit);
    else
        delta(k) = deltaUnsat(k);
    end
    if k == numel(t)
        break;
    end

    f = @(xx) local_axis_doublet_rhs(xx, A, B, ctrl, r(k), cfg.effortLimit, applyLimiter);
    xx = [x; z; eta];
    k1 = f(xx);
    k2 = f(xx + 0.5*dt*k1);
    k3 = f(xx + 0.5*dt*k2);
    k4 = f(xx + dt*k3);
    xx = xx + dt*(k1 + 2*k2 + 2*k3 + k4)/6;
    x = xx(1:3);
    z = xx(4);
    eta = xx(5);
end

sim = struct('t', t, 'ref', r, 'rate', rate, 'angle', angle, ...
    'deltaUnsat', deltaUnsat, 'delta', delta, ...
    'maxAbsDeltaUnsat', max(abs(deltaUnsat)), ...
    'maxAbsDelta', max(abs(delta)), 'applyLimiter', applyLimiter);
end

function dxx = local_axis_doublet_rhs(xx, A, B, ctrl, ref, effortLimit, applyLimiter)
x = xx(1:3);
z = xx(4);
eta = xx(5);
rate = x(2);
angle = x(3);
eRate = ctrl.Kangle*(ref - angle) - rate;
dUnsat = ctrl.KrateP*eRate + ctrl.KrateI*z + ...
    ctrl.KrateD/ctrl.Tder*(-rate - eta);
if applyLimiter
    d = min(max(dUnsat, -effortLimit), effortLimit);
else
    d = dUnsat;
end
dxx = [A*x + B*d; eRate; (-rate - eta)/ctrl.Tder];
end

function Acl = local_axis_closed_loop_matrix(cfg, axisName, params, ctrl)
if abs(ctrl.KrateI) > 0 || abs(ctrl.KrateD) > 0
    [plant, ~] = local_build_axis_model(cfg, axisName, params);
    CL = local_close_axis_loop(plant, ctrl);
    Acl = CL.A;
    return;
end
[~, mat] = local_build_axis_model(cfg, axisName, params);
Kx = [0, -ctrl.KrateP, -ctrl.KrateP*ctrl.Kangle];
Acl = double(mat.A) + double(mat.B)*Kx;
end

function metrics = local_numeric_axis_metrics(cfg, axisName, params, ctrl)
Acl = local_axis_closed_loop_matrix(cfg, axisName, params, ctrl);
poles = eig(Acl);
complexPoles = poles(abs(imag(poles)) > 1e-3);
if ~isempty(complexPoles)
    [~, idx] = sort(real(complexPoles), 'descend');
    pd = complexPoles(idx(1));
else
    stablePoles = poles(real(poles) < -1e-8);
    [~, idx] = sort(real(stablePoles), 'descend');
    pd = stablePoles(idx(1));
end
wn = abs(pd);
zeta = -real(pd)/wn;
metrics = struct();
metrics.wn = wn;
metrics.zeta = zeta;
metrics.poles = poles;
metrics.stable = all(real(poles) < -1e-8);
metrics.meetsRequirement = metrics.stable && ...
    metrics.wn >= cfg.req.wnMin && metrics.zeta >= cfg.req.zetaMin;
end

function report = local_pdelta_mu_analysis(usys, omega, label)
report = struct('label', label);
try
    [P, Delta, blk] = lftdata(usys);
    nDelta = size(Delta, 1);
    P11 = P(1:nDelta, 1:nDelta);
    report.P = P;
    report.Delta = Delta;
    report.blockStructure = blk;
    report.P11 = P11;
    report.nDelta = nDelta;
    report.nominalStable = isstable(P);
    blkCandidates = local_blk_for_mussv(blk);
    lastError = [];
    for b = 1:numel(blkCandidates)
        try
            blkForMu = blkCandidates{b};
            muUpper = zeros(numel(omega), 1);
            muLower = zeros(numel(omega), 1);
            for k = 1:numel(omega)
                Mjw = freqresp(P11, omega(k));
                Mjw = Mjw(:,:,1);
                bnds = mussv(Mjw, blkForMu);
                muLower(k) = bnds(1);
                muUpper(k) = bnds(2);
            end
            lastError = [];
            break;
        catch MEinner
            lastError = MEinner;
        end
    end
    if ~isempty(lastError)
        rethrow(lastError);
    end
    [peakUpper, idx] = max(muUpper);
    report.omega = omega;
    report.muLower = muLower;
    report.muUpper = muUpper;
    report.peakMuUpper = peakUpper;
    report.peakMuLower = muLower(idx);
    report.peakFrequency = omega(idx);
    report.robustlyStable = report.nominalStable && peakUpper < 1;
    if peakUpper > 0
        report.robustStabilityMarginLowerBound = 1/peakUpper;
    else
        report.robustStabilityMarginLowerBound = Inf;
    end
    report.method = 'lftdata + mussv';
    report.status = 'ok';
catch ME
    report.status = 'failed';
    report.errorMessage = ME.message;
    report.robustlyStable = false;
    report.method = 'failed lftdata/mussv';
end
end

function blkCandidates = local_blk_for_mussv(blk)
if isnumeric(blk)
    blkCandidates = {blk};
    return;
end
blkCandidates = {blk};
try
    blkNumeric = zeros(numel(blk), 2);
    for k = 1:numel(blk)
        sz = [1 1];
        if isfield(blk, 'Size')
            sz = blk(k).Size;
        end
        r = sz(1);
        if isfield(blk, 'Occurrences')
            r = blk(k).Occurrences;
        elseif isfield(blk, 'Occurrence')
            r = blk(k).Occurrence;
        end
        type = "";
        if isfield(blk, 'Type')
            type = lower(string(blk(k).Type));
        end
        if contains(type, "real") || contains(type, "ureal")
            blkNumeric(k,:) = [-r, 0];
        else
            blkNumeric(k,:) = [sz(1), sz(2)];
        end
    end
    blkCandidates{end+1} = blkNumeric;
catch
end
end

function plant = local_build_complete_coupled_model(cfg, pLat, pLon, coupling)
[~, matLon] = local_build_axis_model(cfg, 'lon', pLon);
[~, matLat] = local_build_axis_model(cfg, 'lat', pLat);
A = blkdiag(matLon.A, matLat.A);
Buncoupled = blkdiag(matLon.B, matLat.B);
if isstruct(coupling)
    c = coupling.c;
    s = coupling.s;
else
    gamma = coupling;
    c = cos(gamma);
    s = sin(gamma);
end
R = [c, s; -s, c];
B = Buncoupled*R;
C = [0 1 0 0 0 0; ...
     0 0 1 0 0 0; ...
     0 0 0 0 1 0; ...
     0 0 0 0 0 1];
D = zeros(4,2);
plant = ss(A, B, C, D);
plant.StateName = {'u','q','theta','v','p','phi'};
plant.InputName = {'delta_long','delta_lat'};
plant.OutputName = {'q','theta','p','phi'};
end

function CL = local_close_complete_loop(plant, ctrlLon, ctrlLat)
Klon = local_build_axis_controller(ctrlLon);
Klat = local_build_axis_controller(ctrlLat);
CL = connect(plant, Klon, Klat, ...
    {'theta_ref','phi_ref'}, ...
    {'q','theta','p','phi','delta_long','delta_lat'});
CL.InputName = {'theta_ref','phi_ref'};
CL.OutputName = {'q','theta','p','phi','delta_long','delta_lat'};
end

function Acl = local_complete_closed_loop_matrix(cfg, pLat, pLon, gamma, ctrlLon, ctrlLat)
if any(abs([ctrlLon.KrateI, ctrlLon.KrateD, ctrlLat.KrateI, ctrlLat.KrateD]) > 0)
    plant = local_build_complete_coupled_model(cfg, pLat, pLon, gamma);
    CL = local_close_complete_loop(plant, ctrlLon, ctrlLat);
    Acl = CL.A;
    return;
end
[~, matLon] = local_build_axis_model(cfg, 'lon', pLon);
[~, matLat] = local_build_axis_model(cfg, 'lat', pLat);
A = blkdiag(double(matLon.A), double(matLat.A));
Buncoupled = blkdiag(double(matLon.B), double(matLat.B));
R = [cos(gamma), sin(gamma); -sin(gamma), cos(gamma)];
Kfb = [0, -ctrlLon.KrateP, -ctrlLon.KrateP*ctrlLon.Kangle, 0, 0, 0; ...
       0, 0, 0, 0, -ctrlLat.KrateP, -ctrlLat.KrateP*ctrlLat.Kangle];
Acl = A + Buncoupled*R*Kfb;
end

function sim = local_simulate_complete_doublet(cfg, pLat, pLon, gamma, ctrlLon, ctrlLat, commandCase, applyLimiter)
t = cfg.time.t;
dt = cfg.time.dt;
dbl = local_command_doublet(t, cfg.doubletAmp);
switch lower(commandCase)
    case 'lat'
        thetaRef = zeros(size(t));
        phiRef = dbl;
    case 'lon'
        thetaRef = dbl;
        phiRef = zeros(size(t));
    case 'both'
        thetaRef = dbl;
        phiRef = dbl;
    otherwise
        error('Unknown commandCase "%s".', commandCase);
end

[~, matLon] = local_build_axis_model(cfg, 'lon', pLon);
[~, matLat] = local_build_axis_model(cfg, 'lat', pLat);
Alon = double(matLon.A); Blon = double(matLon.B);
Alat = double(matLat.A); Blat = double(matLat.B);
R = [cos(gamma), sin(gamma); -sin(gamma), cos(gamma)];

if any(abs([ctrlLon.KrateI, ctrlLon.KrateD, ctrlLat.KrateI, ctrlLat.KrateD]) > 0)
    sim = local_simulate_complete_pid(cfg, Alon, Blon, Alat, Blat, R, ...
        thetaRef, phiRef, gamma, ctrlLon, ctrlLat, commandCase, applyLimiter);
    return;
end

x = zeros(6,1);
q = zeros(size(t)); theta = zeros(size(t));
p = zeros(size(t)); phi = zeros(size(t));
deltaLonUnsat = zeros(size(t)); deltaLatUnsat = zeros(size(t));
deltaLon = zeros(size(t)); deltaLat = zeros(size(t));
actualLon = zeros(size(t)); actualLat = zeros(size(t));

for k = 1:numel(t)
    [dlu, dlaU, dl, dla, alon, alat] = local_static_complete_control( ...
        x, thetaRef(k), phiRef(k), R, ctrlLon, ctrlLat, cfg.effortLimit, applyLimiter);
    q(k) = x(2); theta(k) = x(3); p(k) = x(5); phi(k) = x(6);
    deltaLonUnsat(k) = dlu; deltaLatUnsat(k) = dlaU;
    deltaLon(k) = dl; deltaLat(k) = dla;
    actualLon(k) = alon; actualLat(k) = alat;
    if k == numel(t)
        break;
    end
    f = @(xLocal) local_static_complete_rhs(xLocal, thetaRef(k), phiRef(k), ...
        R, ctrlLon, ctrlLat, cfg.effortLimit, applyLimiter, Alon, Blon, Alat, Blat);
    k1 = f(x);
    k2 = f(x + 0.5*dt*k1);
    k3 = f(x + 0.5*dt*k2);
    k4 = f(x + dt*k3);
    x = x + dt*(k1 + 2*k2 + 2*k3 + k4)/6;
end

sim = struct();
sim.t = t;
sim.thetaRef = thetaRef;
sim.phiRef = phiRef;
sim.q = q;
sim.theta = theta;
sim.p = p;
sim.phi = phi;
sim.deltaLonUnsat = deltaLonUnsat;
sim.deltaLatUnsat = deltaLatUnsat;
sim.deltaLon = deltaLon;
sim.deltaLat = deltaLat;
sim.actualLon = actualLon;
sim.actualLat = actualLat;
sim.maxAbsDeltaCmdUnsat = max(max(abs([deltaLonUnsat, deltaLatUnsat])));
sim.maxAbsDeltaCmd = max(max(abs([deltaLon, deltaLat])));
sim.maxAbsDeltaActual = max(max(abs([actualLon, actualLat])));
sim.applyLimiter = applyLimiter;
sim.commandCase = commandCase;
sim.gamma = gamma;
sim.finite = all(isfinite([theta; phi; deltaLon; deltaLat]));
end

function sim = local_simulate_complete_pid(cfg, Alon, Blon, Alat, Blat, R, thetaRef, phiRef, gamma, ctrlLon, ctrlLat, commandCase, applyLimiter)
t = cfg.time.t;
dt = cfg.time.dt;
x = zeros(10,1); % [u q theta v p phi z_lon eta_lon z_lat eta_lat]'

q = zeros(size(t)); theta = zeros(size(t));
p = zeros(size(t)); phi = zeros(size(t));
deltaLonUnsat = zeros(size(t)); deltaLatUnsat = zeros(size(t));
deltaLon = zeros(size(t)); deltaLat = zeros(size(t));
actualLon = zeros(size(t)); actualLat = zeros(size(t));

for k = 1:numel(t)
    [dlu, dlaU, dl, dla, alon, alat] = local_pid_complete_control( ...
        x, thetaRef(k), phiRef(k), R, ctrlLon, ctrlLat, cfg.effortLimit, applyLimiter);
    q(k) = x(2); theta(k) = x(3); p(k) = x(5); phi(k) = x(6);
    deltaLonUnsat(k) = dlu; deltaLatUnsat(k) = dlaU;
    deltaLon(k) = dl; deltaLat(k) = dla;
    actualLon(k) = alon; actualLat(k) = alat;
    if k == numel(t)
        break;
    end
    f = @(xLocal) local_pid_complete_rhs(xLocal, thetaRef(k), phiRef(k), ...
        R, ctrlLon, ctrlLat, cfg.effortLimit, applyLimiter, Alon, Blon, Alat, Blat);
    k1 = f(x);
    k2 = f(x + 0.5*dt*k1);
    k3 = f(x + 0.5*dt*k2);
    k4 = f(x + dt*k3);
    x = x + dt*(k1 + 2*k2 + 2*k3 + k4)/6;
end

sim = struct();
sim.t = t;
sim.thetaRef = thetaRef;
sim.phiRef = phiRef;
sim.q = q;
sim.theta = theta;
sim.p = p;
sim.phi = phi;
sim.deltaLonUnsat = deltaLonUnsat;
sim.deltaLatUnsat = deltaLatUnsat;
sim.deltaLon = deltaLon;
sim.deltaLat = deltaLat;
sim.actualLon = actualLon;
sim.actualLat = actualLat;
sim.maxAbsDeltaCmdUnsat = max(max(abs([deltaLonUnsat, deltaLatUnsat])));
sim.maxAbsDeltaCmd = max(max(abs([deltaLon, deltaLat])));
sim.maxAbsDeltaActual = max(max(abs([actualLon, actualLat])));
sim.applyLimiter = applyLimiter;
sim.commandCase = commandCase;
sim.gamma = gamma;
sim.finite = all(isfinite([theta; phi; deltaLon; deltaLat]));
end

function xdot = local_pid_complete_rhs(x, thetaRef, phiRef, R, ctrlLon, ctrlLat, effortLimit, applyLimiter, Alon, Blon, Alat, Blat)
[~, ~, ~, ~, alon, alat] = local_pid_complete_control( ...
    x, thetaRef, phiRef, R, ctrlLon, ctrlLat, effortLimit, applyLimiter);
xdotLon = Alon*x(1:3) + Blon*alon;
xdotLat = Alat*x(4:6) + Blat*alat;
eLon = ctrlLon.Kangle*(thetaRef - x(3)) - x(2);
eLat = ctrlLat.Kangle*(phiRef - x(6)) - x(5);
zdotLon = eLon;
etadotLon = (-x(2) - x(8))/ctrlLon.Tder;
zdotLat = eLat;
etadotLat = (-x(5) - x(10))/ctrlLat.Tder;
xdot = [xdotLon; xdotLat; zdotLon; etadotLon; zdotLat; etadotLat];
end

function [dLonUnsat, dLatUnsat, dLon, dLat, actualLon, actualLat] = ...
    local_pid_complete_control(x, thetaRef, phiRef, R, ctrlLon, ctrlLat, effortLimit, applyLimiter)
eLon = ctrlLon.Kangle*(thetaRef - x(3)) - x(2);
eLat = ctrlLat.Kangle*(phiRef - x(6)) - x(5);
dLonUnsat = ctrlLon.KrateP*eLon + ctrlLon.KrateI*x(7) + ...
    ctrlLon.KrateD/ctrlLon.Tder*(-x(2) - x(8));
dLatUnsat = ctrlLat.KrateP*eLat + ctrlLat.KrateI*x(9) + ...
    ctrlLat.KrateD/ctrlLat.Tder*(-x(5) - x(10));
if applyLimiter
    dLon = min(max(dLonUnsat, -effortLimit), effortLimit);
    dLat = min(max(dLatUnsat, -effortLimit), effortLimit);
else
    dLon = dLonUnsat;
    dLat = dLatUnsat;
end
actual = R*[dLon; dLat];
actualLon = actual(1);
actualLat = actual(2);
end

function xdot = local_static_complete_rhs(x, thetaRef, phiRef, R, ctrlLon, ctrlLat, effortLimit, applyLimiter, Alon, Blon, Alat, Blat)
[~, ~, ~, ~, alon, alat] = local_static_complete_control( ...
    x, thetaRef, phiRef, R, ctrlLon, ctrlLat, effortLimit, applyLimiter);
xdot = [Alon*x(1:3) + Blon*alon; Alat*x(4:6) + Blat*alat];
end

function [dLonUnsat, dLatUnsat, dLon, dLat, actualLon, actualLat] = ...
    local_static_complete_control(x, thetaRef, phiRef, R, ctrlLon, ctrlLat, effortLimit, applyLimiter)
eLon = ctrlLon.Kangle*(thetaRef - x(3)) - x(2);
eLat = ctrlLat.Kangle*(phiRef - x(6)) - x(5);
dLonUnsat = ctrlLon.KrateP*eLon;
dLatUnsat = ctrlLat.KrateP*eLat;
if applyLimiter
    dLon = min(max(dLonUnsat, -effortLimit), effortLimit);
    dLat = min(max(dLatUnsat, -effortLimit), effortLimit);
else
    dLon = dLonUnsat;
    dLat = dLatUnsat;
end
actual = R*[dLon; dLat];
actualLon = actual(1);
actualLat = actual(2);
end

function local_plot_mc_envelope(cfg, t, ref, samples, yLabelText, titleText, fileStem)
lo = min(samples, [], 1);
hi = max(samples, [], 1);
meanVal = mean(samples, 1);
fig = figure('Visible','off', 'Name', titleText);
fill([t(:); flipud(t(:))], [lo(:); flipud(hi(:))], ...
    [0.80 0.86 0.95], 'EdgeColor', 'none'); hold on;
plot(t, meanVal, 'b', 'LineWidth', 1.2);
plot(t, ref, 'k--', 'LineWidth', 1.0);
grid on; xlabel('Time [s]'); ylabel(yLabelText);
title(titleText);
legend('MC min/max envelope','MC mean','command','Location','best');
local_save_figure(fig, cfg, fileStem);
close(fig);
end

function local_plot_pole_requirement(cfg, poles, titleText, fileStem)
poles = poles(:);
poles = poles(isfinite(real(poles)) & isfinite(imag(poles)));
fig = figure('Visible','off', 'Name', titleText);
hold on;
hPoles = plot(real(poles), imag(poles), 'bx', 'LineWidth', 1.8, 'MarkerSize', 9);
maxRadius = max([abs(poles); cfg.req.wnMin])*1.15;
if isempty(maxRadius) || maxRadius <= 0
    maxRadius = 1.15*cfg.req.wnMin;
end
r = linspace(0, maxRadius, 200);
z = cfg.req.zetaMin;
hZeta = plot(-z*r, sqrt(1 - z^2)*r, 'r--', 'LineWidth', 1.0);
plot(-z*r, -sqrt(1 - z^2)*r, 'r--', 'LineWidth', 1.0, ...
    'HandleVisibility','off');
theta = linspace(pi/2, 3*pi/2, 300);
hWn = plot(cfg.req.wnMin*cos(theta), cfg.req.wnMin*sin(theta), 'k:', 'LineWidth', 1.1);
hStability = xline(0, 'k-');
grid on; axis equal;
xlabel('Real'); ylabel('Imaginary');
title(titleText);
legend([hPoles, hZeta, hWn, hStability], ...
    {'closed-loop poles', sprintf('\\zeta = %.2f boundary', cfg.req.zetaMin), ...
    sprintf('\\omega_n = %.1f rad/s boundary', cfg.req.wnMin), ...
    'stability boundary'}, 'Location','best');
local_save_figure(fig, cfg, fileStem);
close(fig);
end

function local_plot_uncertainty_intervals(cfg, axisName, titleText, fileStem)
axisCfg = cfg.(axisName);
x = 1:numel(axisCfg.paramNames);
errPct = 300*axisCfg.sigmaPct;
fig = figure('Visible','off', 'Name', titleText);
errorbar(x, zeros(size(x)), errPct, 'o', 'LineWidth', 1.4, ...
    'MarkerFaceColor', [0.10 0.35 0.70], 'Color', [0.10 0.35 0.70]);
yline(0, 'k-');
grid on;
xlim([0.5, numel(x)+0.5]);
xticks(x);
xticklabels(axisCfg.paramNames);
set(gca, 'TickLabelInterpreter', 'none');
ylabel('Deviation from nominal [%]');
title(titleText);
local_save_figure(fig, cfg, fileStem);
close(fig);
end

function local_plot_wn_zeta_scatter(cfg, latWn, latZeta, lonWn, lonZeta, gamma, fileStem)
gammaDeg = gamma(:)*180/pi;
fig = figure('Visible','off', 'Name', 'Monte Carlo wn-zeta scatter');
tiledlayout(1,2);
nexttile;
scatter(latWn, latZeta, 16, gammaDeg, 'filled');
xline(cfg.req.wnMin, 'r--'); yline(cfg.req.zetaMin, 'r--');
grid on; xlabel('\omega_n [rad/s]'); ylabel('\zeta');
title('Lateral samples');
nexttile;
scatter(lonWn, lonZeta, 16, gammaDeg, 'filled');
xline(cfg.req.wnMin, 'r--'); yline(cfg.req.zetaMin, 'r--');
grid on; xlabel('\omega_n [rad/s]'); ylabel('\zeta');
title('Longitudinal samples');
cb = colorbar;
cb.Label.String = '\gamma [deg]';
sgtitle('Task 5 - Monte Carlo pole-requirement samples');
local_save_figure(fig, cfg, fileStem);
close(fig);
end

function local_plot_running_compliance(cfg, latReq, lonReq, latEffortOk, lonEffortOk, fileStem)
n = numel(latReq);
k = (1:n).';
overallOk = latReq(:) & lonReq(:) & latEffortOk(:) & lonEffortOk(:);
fig = figure('Visible','off', 'Name', 'Monte Carlo convergence');
plot(k, 100*cumsum(latReq(:))./k, 'LineWidth', 1.2); hold on;
plot(k, 100*cumsum(lonReq(:))./k, 'LineWidth', 1.2);
plot(k, 100*cumsum(latEffortOk(:))./k, 'LineWidth', 1.2);
plot(k, 100*cumsum(lonEffortOk(:))./k, 'LineWidth', 1.2);
plot(k, 100*cumsum(overallOk)./k, 'k', 'LineWidth', 1.5);
grid on; xlabel('Monte Carlo iteration'); ylabel('Running compliance [%]');
ylim([0 105]);
title('Task 5 - Monte Carlo compliance convergence');
legend('lat pole requirement','lon pole requirement','lat effort limit', ...
    'lon effort limit','combined', 'Location','best');
local_save_figure(fig, cfg, fileStem);
close(fig);
end

function local_plot_effort_histograms(cfg, latMaxCmd, lonMaxCmd, latMaxCmdUnsat, lonMaxCmdUnsat, titleText, fileStem)
fig = figure('Visible','off', 'Name', titleText);
tiledlayout(2,2);
nexttile;
histogram(latMaxCmd, 25);
xline(cfg.effortLimit, 'r--', 'LineWidth', 1.2);
grid on; xlabel('max limited |\delta| [-]'); ylabel('Count');
title('Lateral command');
nexttile;
histogram(lonMaxCmd, 25);
xline(cfg.effortLimit, 'r--', 'LineWidth', 1.2);
grid on; xlabel('max limited |\delta| [-]'); ylabel('Count');
title('Longitudinal command');
nexttile;
histogram(latMaxCmdUnsat, 25);
xline(cfg.effortLimit, 'r--', 'LineWidth', 1.2);
grid on; xlabel('max unsat demand [-]'); ylabel('Count');
title('Lateral unsaturated demand');
nexttile;
histogram(lonMaxCmdUnsat, 25);
xline(cfg.effortLimit, 'r--', 'LineWidth', 1.2);
grid on; xlabel('max unsat demand [-]'); ylabel('Count');
title('Longitudinal unsaturated demand');
sgtitle(titleText);
local_save_figure(fig, cfg, fileStem);
close(fig);
end
