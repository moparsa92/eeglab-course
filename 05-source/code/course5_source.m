% COURSE5_SOURCE  Every analysis of Course 5 (source localization) as one script.
%
% Data: OpenNeuro ds003690, participant sub-AB10, simple reaction time task (as in
% Courses 3 and 4). Part A decomposes the data with ICA and fits an equivalent dipole to
% every component (DIPFIT, template BEM). Part B links the brain components to what
% Courses 3 and 4 measured on the scalp: their spectra, their power changes after the
% target, and their share of the target ERP. Part C builds the lead field on a cortex
% mesh and solves the distributed inverse problem with minimum norm and eLORETA.
%
% Tested with EEGLAB 2026.1.0 and MATLAB R2023b (pagemtimes and pageinv need R2022a or
% later). Needs the Picard, Zapline-plus, ICLabel and Fieldtrip-lite extensions; the
% script installs the ones that are missing. Needs c5_decompose.m, c5_dipole_area.m and
% c5_eloreta.m (same folder). pwelch is in the Signal Processing Toolbox.
% Every number the lessons quote is printed with a tag such as [fit] or [inv].

%% 0. Setup
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
dataroot = 'D:\eeg-courses-data';                      % change to your data folder
d1  = fullfile(dataroot, 'ds003690', 'sub-AB10', 'eeg');
out = fullfile(dataroot, 'derivatives');  if ~isfolder(out), mkdir(out); end
p   = fileparts(which('eeglab'));
elc = fullfile(p, 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');
hmf = fullfile(p, 'functions', 'supportfiles', 'head_modelColin27_5003_Standard-10-5-Cap339.mat');
if ~exist('picard', 'file'), plugin_askinstall('picard', 'picard', true); end
if ~exist('clean_data_with_zapline_plus_eeglab_wrapper', 'file')
    plugin_askinstall('zapline-plus', 'clean_data_with_zapline_plus', true);
end
if ~exist('ft_dipolefitting', 'file'), plugin_askinstall('Fieldtrip-lite', 'ft_dipolefitting', true); end

% every choice in one place
P = struct();
P.ica        = struct('srate', 250, 'hp_analysis', 0.05, 'hp_ica', 1, 'srate_ica', 125);
P.elec2mni   = [0 0 0 0 0 -pi/2 1 1 1];  % standard_1005 positions -> template BEM (MNI)
P.mesh2mni   = [0 -26.6046230000 -46 0.1234625600 0 -1.5707963000 1000 1000 1000];  % Colin27 cortex mesh -> MNI, mm
P.rv_max     = 0.15;        % a component counts as dipolar below this residual variance
P.brain_min  = 0.5;         % ICLabel brain probability
% component numbers below are for this decomposition: look at the maps before you reuse them
P.artifact   = [1 2 7];     % eye, eye, muscle (Lesson 3: left out of the ERP contributions)
P.pairs      = [3 5 13];    % refitted with two symmetric dipoles
P.show       = [1 3 5 13 16 7];  % maps with dipoles
P.ersp_ics   = [3 4 5 8 10 13 16 19 35];
P.tf_epoch   = [-1.2 1.5];  P.tf_reject = 150;  P.tf_cycles = [3 0.8];
P.tf_freqs   = [4 40];      P.tf_nfreqs = 37;   P.tf_base = [-700 -200];
P.erp_epoch  = [-0.2 0.8];  P.erp_lp = 30;      P.erp_reject = 100;  P.erp_win = [250 500];
P.lambda     = [0.01 0.05 0.2 1];   % regularization, as a fraction of trace(K)/channels
P.nit        = 50;          % eLORETA weight iterations

%% A1. ICA with all components kept (Lesson 2, step 1)
af = 'sub-AB10_task-simpleRT_ica.set';
if ~isfile(fullfile(out, af))
    if ~isfolder(d1), mkdir(d1); end
    codes = {1, 'cue'; 2, 'go'; 5, 'press'; 3, 'slow_feedback'; 9, 'task_start'; 10, 'task_end'};
    R = cell(1, 2);
    for run = 1:2
        f = sprintf('sub-AB10_task-simpleRT_run-%d_eeg.set', run);
        if ~isfile(fullfile(d1, f))
            websave(fullfile(d1, f), ['https://s3.amazonaws.com/openneuro.org/ds003690/sub-AB10/eeg/' f]);
        end
        E = pop_loadset('filename', f, 'filepath', d1);
        E = pop_select(E, 'rmchannel', {'EKG', 'R-Dia-X-(mm)', 'R-Dia-Y-(mm)'});
        E = pop_chanedit(E, 'settype', {find(ismember({E.chanlocs.labels}, {'VEO', 'HEO'})), 'EOG'});
        E = pop_chanedit(E, 'lookup', elc);
        for k = 1:numel(E.event)
            v = E.event(k).type;  if ischar(v), v = str2double(v); end
            j = find([codes{:, 1}] == v, 1);
            if ~isempty(j), E.event(k).type = codes{j, 2}; end
        end
        R{run} = E;
    end
    raw = pop_mergeset(R{1}, R{2}, 0);  clear R E
    [A, info] = c5_decompose(raw, P.ica);  clear raw
    fprintf('[ica] bad channels: %s; rank %d; %d components\n', strjoin(info.bad, ' '), info.rank, size(A.icaweights, 1));
    pop_saveset(A, 'filename', af, 'filepath', out);
end
A  = pop_loadset('filename', af, 'filepath', out);
C  = A.etc.ic_classification.ICLabel.classifications;  cl = A.etc.ic_classification.ICLabel.classes;
[~, top] = max(C, [], 2);  nc = size(A.icaweights, 1);
eegi = find(strcmp({A.chanlocs.type}, 'EEG'));
fprintf('[ica] %d components from %d EEG channels\n', nc, numel(A.icachansind));

%% A2. DIPFIT: head model, coregistration, one dipole per component (Lesson 2)
nopos = {A.chanlocs(eegi(cellfun(@isempty, {A.chanlocs(eegi).X}))).labels};
fprintf('[set] EEG channels without a template position: %s\n', strjoin(nopos, ' '));
A = pop_dipfit_settings(A, 'model', 'standardBEM', 'coord_transform', P.elec2mni, 'chansel', eegi);
fprintf('[set] channels used for fitting: %d\n', numel(A.dipfit.chansel));
tic;  A = pop_multifit(A, 1:nc, 'threshold', 100, 'dipoles', 1);
fprintf('[fit] %d components in %.0f s\n', nc, toc);
rv  = arrayfun(@(m) m.rv, A.dipfit.model)';
pos = cell2mat(arrayfun(@(m) m.posxyz(1, :), A.dipfit.model', 'uni', 0));
[ar, dd] = c5_dipole_area(pos);
B = eeg_compatlas(A);  ar0 = arrayfun(@(m) m.areadk, B.dipfit.model, 'uni', 0)';  clear B
for c = 1:nc
    fprintf('[ic] %2d %-14s %.2f RV %5.1f%% [%4.0f %4.0f %4.0f] %-26s %4.1f mm | eeg_compatlas: %s\n', ...
        c, cl{top(c)}, C(c, top(c)), 100*rv(c), pos(c, :), ar{c}, dd(c), ar0{c});
end
good = find(rv < P.rv_max & C(:, 1) > P.brain_min)';
fprintf('[fit] RV < 15%%: %d of %d; of these with brain > 0.5: %s\n', sum(rv < P.rv_max), nc, mat2str(good));
grp = {find(top == 1), find(top == 2 | top == 3), find(top > 3)};  gn = {'Brain', 'Eye/Muscle', 'Other'};
for g = 1:3
    fprintf('[fit] top class %-10s n = %2d, median RV %.1f%%, %d below 15%%\n', gn{g}, numel(grp{g}), 100*median(rv(grp{g})), sum(rv(grp{g}) < P.rv_max));
end

%% A3. Two symmetric dipoles (Lesson 2, step 7)
for c = P.pairs
    B = pop_multifit(A, c, 'threshold', 100, 'dipoles', 2);  m = B.dipfit.model(c);
    fprintf('[fit2] IC%d two symmetric dipoles: RV %.1f%% (one: %.1f%%) at %s\n', c, 100*m.rv, 100*rv(c), mat2str(round(m.posxyz)));
end
clear B
pop_saveset(A, 'filename', 'sub-AB10_task-simpleRT_dipfit.set', 'filepath', out);

%% A4. Plots (Lesson 2, steps 5 and 6)
pop_dipplot(A, good, 'mri', A.dipfit.mrifile, 'normlen', 'on', 'projlines', 'on', 'view', [1 -1 1]);
pop_topoplot(A, 0, P.show, 'ICs with dipoles', [2 3], 1, 'electrodes', 'off');

%% B1. Component spectra: alpha and mu (Lesson 3, step 1)
X = eeg_getdatact(A, 'component', 1:nc);  fs = A.srate;
[Pc, f] = pwelch(double(X'), hann(2*fs), fs, 2*fs, fs);  Pc = Pc';  clear X
rel = mean(Pc(:, f >= 8 & f <= 12), 2) ./ mean(Pc(:, (f >= 3 & f <= 6) | (f >= 15 & f <= 25)), 2);
[~, s] = sort(rel, 'descend');  fa = f(f >= 7 & f <= 14);
for c = s(1:6)'
    [~, k] = max(Pc(c, f >= 7 & f <= 14));
    fprintf('[spec] IC%-2d 8-12 Hz %.1f x its neighbours, peak %.1f Hz, RV %.1f%%, %s\n', c, rel(c), fa(k), 100*rv(c), ar{c});
end
[~, k] = max(Pc(5, f >= 15 & f <= 30));  fb = f(f >= 15 & f <= 30);
fprintf('[spec] IC5 beta peak %.1f Hz\n', fb(k));

%% B2. Power changes of components after the target (Lesson 3, step 2)
T = pop_rmbase(pop_epoch(A, {'go'}, P.tf_epoch), []);
T = pop_eegthresh(T, 1, eegi, -P.tf_reject, P.tf_reject, T.xmin, T.xmax, 0, 1);
act = eeg_getdatact(T, 'component', 1:nc);
opt = {'freqs', P.tf_freqs, 'nfreqs', P.tf_nfreqs, 'timesout', 200, 'baseline', P.tf_base, ...
       'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off'};
for c = P.ersp_ics
    x = double(squeeze(act(c, :, :)));
    [ersp, ~, ~, tms, frq] = newtimef(x, T.pnts, [T.xmin T.xmax]*1000, T.srate, P.tf_cycles, opt{:});
    al = frq >= 8 & frq <= 12;  be = frq >= 15 & frq <= 25;
    w2 = tms >= 300 & tms <= 600;  w3 = tms >= 600 & tms <= 1000;
    fprintf('[icersp] IC%-2d %-22s alpha 300-600 %+.2f dB, 600-1000 %+.2f dB | beta 300-600 %+.2f dB\n', ...
        c, ar{c}, mean(ersp(al, w2), 'all'), mean(ersp(al, w3), 'all'), mean(ersp(be, w2), 'all'));
end
fprintf('[icersp] %d target epochs\n', T.trials);
figure; pop_newtimef(T, 0, 13, [T.xmin T.xmax]*1000, P.tf_cycles, 'freqs', P.tf_freqs, 'nfreqs', P.tf_nfreqs, ...
    'baseline', P.tf_base, 'topovec', T.icawinv(:, 13), 'elocs', T.chanlocs(T.icachansind), ...
    'chaninfo', T.chaninfo, 'caption', 'IC13, target', 'plotphase', 'off', 'padratio', 1);
clear T act

%% B3. Which components make the target ERP? (Lesson 3, step 3)
L = pop_eegfiltnew(A, 'hicutoff', P.erp_lp);
E = pop_rmbase(pop_epoch(L, {'go'}, P.erp_epoch), [P.erp_epoch(1)*1000 0]);  clear L
E = pop_eegthresh(E, 1, eegi, -P.erp_reject, P.erp_reject, E.xmin, E.xmax, 0, 1);
ch = E.icachansind;  pz = find(strcmp({E.chanlocs(ch).labels}, 'Pz'));  w = E.times >= P.erp_win(1) & E.times <= P.erp_win(2);
erpic = mean(eeg_getdatact(E, 'component', 1:nc), 3);
X  = mean(E.data(ch, :, :), 3);
Xc = X - E.icawinv(:, P.artifact) * erpic(P.artifact, :);         % ERP without eye and muscle
fprintf('[erp] %d epochs; Pz %d-%d ms: %.2f uV, without ICs %s: %.2f uV\n', E.trials, P.erp_win, mean(X(pz, w)), mat2str(P.artifact), mean(Xc(pz, w)));
for c = [6 4 5 9 16 13 3]
    fprintf('[erp] IC%-2d adds %+.2f uV at Pz in %d-%d ms\n', c, mean(E.icawinv(pz, c) * erpic(c, w)), P.erp_win);
end
figure; pop_envtopo(E, [E.xmin E.xmax]*1000, 'limcontrib', P.erp_win, 'compsplot', 5, 'subcomps', P.artifact, ...
    'sortvar', 'pv', 'title', 'Target ERP: largest contributions, 250-500 ms', 'electrodes', 'off');
clear E

%% C1. Lead field and eLORETA in EEGLAB (Lesson 4, steps 1 and 4)
S = pop_select(A, 'time', [0 10]);         % only the component maps are used: 10 s is enough
tic;  S = pop_leadfield(S, 'sourcemodel', hmf, 'sourcemodel2mni', P.mesh2mni);
fprintf('[lf] %d source points, %d channels, %.0f s\n', size(S.dipfit.sourcemodel.pos, 1), numel(S.dipfit.sourcemodel.label), toc);
tic;  pop_dipfit_loreta(S, 13);  fprintf('[lf] eLORETA of IC13 in %.0f s\n', toc);

%% C2. Minimum norm and eLORETA by hand (Lesson 4, steps 2, 3, 5 and 6)
SM  = S.dipfit.sourcemodel;  cpos = SM.pos;  n = size(cpos, 1);
Lf  = cat(3, SM.leadfield{:});                    % channels x 3 x points
Lf  = Lf - mean(Lf, 1);                           % average reference
m   = size(Lf, 1);  L2 = reshape(Lf, m, []);      % channels x (3 points)
sv  = svd(L2);
fprintf('[inv] lead field %d x %d; singular values: first/57th %.0f, last/first %.1e\n', m, size(L2, 2), sv(1)/sv(m-1), sv(m)/sv(1));
[~, ic] = ismember(SM.label, {S.chanlocs(S.icachansind).labels});
Wm  = S.icawinv(ic, :);  Wm = Wm - mean(Wm, 1);   % component maps in lead-field channel order
mne = @(lam) L2' / (L2*L2' + lam*trace(L2*L2')/m*eye(m));
near = @(x) find(sum((cpos - x).^2, 2) == min(sum((cpos - x).^2, 2)), 1);
mag  = @(j) sqrt(sum(reshape(j, 3, []).^2, 1))';
T05 = c5_eloreta(Lf, 0.05, P.nit);   M05 = mne(0.05);
rng(0);
for x0 = [36 -13 51; 5 -36 43]'
    k = near(x0');  [~, ~, V] = svd(Lf(:, :, k));  v = Lf(:, :, k) * V(:, 1);   % strongest orientation
    nz = randn(m, 1);  nz = nz - mean(nz);  nz = nz * sqrt(0.05 * sum(v.^2) / sum(nz.^2));   % 5 % noise power
    [~, a] = max(mag(M05 * v));  [~, b] = max(mag(T05 * v));  [~, bn] = max(mag(T05 * (v + nz)));
    fprintf('[inv] source at %s: peak error minimum norm %.0f mm, eLORETA %.0f mm, eLORETA with 5%% noise %.0f mm\n', ...
        mat2str(round(cpos(k, :))), norm(cpos(a, :) - cpos(k, :)), norm(cpos(b, :) - cpos(k, :)), norm(cpos(bn, :) - cpos(k, :)));
end
for lam = P.lambda
    if lam == 0.05, Tl = T05; else, Tl = c5_eloreta(Lf, lam, P.nit); end
    fprintf('[inv] lambda %4.2f:', lam);
    for c = [3 13 5 16]
        [~, b] = max(mag(Tl * Wm(:, c)));
        fprintf('  IC%d peak %2.0f mm from the dipole', c, norm(cpos(b, :) - pos(c, :)));
    end
    fprintf('\n');
end
disp('COURSE 5 DONE');
