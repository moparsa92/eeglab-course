% COURSE3_TIME_DOMAIN  Every analysis of Course 3 (time domain) as one script.
%
% Part A uses OpenNeuro ds003690, participant sub-AB10 (cued reaction time task):
% target ERP, cue ERP, CNV, high-pass comparison, response-locked average.
% Part B uses the Reading finger-tapping data (14 participants): readiness potential,
% LRP, and a simulation of what a 0.5 Hz high-pass does to a slow ramp.
%
% Tested with EEGLAB 2026.1.0 and MATLAB R2023b. Needs c3_preprocess.m and
% c3_reading2eeglab.m (same folder), and the Picard and Zapline-plus plugins.
% Every number the lessons quote is printed with a tag such as [tgt] or [rp].

%% 0. Setup
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
if ~exist('picard', 'file'), plugin_askinstall('picard', 'picard', true); end
if ~exist('clean_data_with_zapline_plus_eeglab_wrapper', 'file')
    plugin_askinstall('zapline-plus', 'clean_data_with_zapline_plus', true);
end
dataroot = 'D:\eeg-courses-data';                      % change to your data folder
d1  = fullfile(dataroot, 'ds003690', 'sub-AB10', 'eeg');
d2  = fullfile(dataroot, 'reading_finger_tapping');
out = fullfile(dataroot, 'derivatives');  if ~isfolder(out), mkdir(out); end
elc = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');

% every choice in one place
P = struct();
P.srate       = 250;      % Hz, analysis sampling rate
P.hp_analysis = 0.05;     % Hz, high-pass (passband edge) for the analysed data: slow waves need it low
P.hp_ica      = 1;        % Hz, high-pass for the copy ICA learns from
P.srate_ica   = 125;      % Hz, sampling rate of the ICA copy
P.ic_thresh   = 0.6;      % ICLabel probability to remove an Eye or Muscle component
P.lp_erp      = 30;       % Hz, low-pass before measuring ERPs
P.reject_uv   = 100;      % uV, epochs beyond +/- this on scalp channels are removed

%% A1. Download (skipped if the files are there)
if ~isfolder(d1), mkdir(d1); end
for run = 1:2
    f = sprintf('sub-AB10_task-simpleRT_run-%d_eeg.set', run);
    if ~isfile(fullfile(d1, f))
        websave(fullfile(d1, f), ['https://s3.amazonaws.com/openneuro.org/ds003690/sub-AB10/eeg/' f]);
    end
end

%% A2. Load both runs: drop non-EEG channels, standard positions, event names
codes = {1, 'cue'; 2, 'go'; 5, 'press'; 3, 'slow_feedback'; 9, 'task_start'; 10, 'task_end'};
R = cell(1, 2);
for run = 1:2
    E = pop_loadset('filename', sprintf('sub-AB10_task-simpleRT_run-%d_eeg.set', run), 'filepath', d1);
    E = pop_select(E, 'rmchannel', {'EKG', 'R-Dia-X-(mm)', 'R-Dia-Y-(mm)'});
    E = pop_chanedit(E, 'settype', {find(ismember({E.chanlocs.labels}, {'VEO', 'HEO'})), 'EOG'});
    E = pop_chanedit(E, 'lookup', elc);                  % Lesson 1: the digitized positions are off
    for k = 1:numel(E.event)
        v = E.event(k).type;  if ischar(v), v = str2double(v); end
        j = find([codes{:, 1}] == v, 1);
        if ~isempty(j), E.event(k).type = codes{j, 2}; end
    end
    R{run} = E;
end
fprintf('[locs] without position: %s\n', strjoin({R{1}.chanlocs(cellfun(@isempty, {R{1}.chanlocs.X})).labels}, ' '));

%% A3. Merge, then label each cue
raw = pop_mergeset(R{1}, R{2}, 0);  clear R E
ty = {raw.event.type};  lat = [raw.event.latency];  fp = [];
for k = find(strcmp(ty, 'cue'))
    nxt = find(~strcmp(ty(k+1:end), 'boundary'), 1) + k;    % next real event
    if ~isempty(nxt) && strcmp(ty{nxt}, 'go')
        raw.event(k).type = 'cue_go';  fp(end+1) = (lat(nxt) - lat(k)) / raw.srate; %#ok<SAGROW>
    else
        raw.event(k).type = 'cue_only';
    end
end
ty = {raw.event.type};  u = unique(ty);
for k = 1:numel(u), fprintf('[ev] %-14s %d\n', u{k}, sum(strcmp(ty, u{k}))); end
fprintf('[ev] foreperiod %.2f to %.2f s, median %.2f s\n', min(fp), max(fp), median(fp));
rt = [];
for k = find(strcmp(ty, 'go'))
    if k < numel(ty) && strcmp(ty{k+1}, 'press'), rt(end+1) = (lat(k+1) - lat(k)) / raw.srate * 1000; end %#ok<SAGROW>
end
fprintf('[rt] %d responses, median %.0f ms, IQR %.0f-%.0f, range %.0f-%.0f ms\n', numel(rt), median(rt), prctile(rt, 25), prctile(rt, 75), min(rt), max(rt));

%% A4. Clean (Course 2 pipeline with the Lesson 1 changes)
[A, info] = c3_preprocess(raw, P);
fprintf('[prep] bad: %s | rank %d | ICs removed %s | Eye %s\n', strjoin([info.bad repmat({'(none)'}, 1, isempty(info.bad))], ' '), ...
        info.rank, mat2str(info.ics_removed), mat2str(round(100 * double(info.ic_eye)) / 100));
pop_saveset(A, 'filename', 'sub-AB10_task-simpleRT_clean.set', 'filepath', out);
A   = pop_eegfiltnew(A, 'hicutoff', P.lp_erp);
eeg = find(strcmp({A.chanlocs.type}, 'EEG'));
ch  = @(E, l) find(strcmp({E.chanlocs.labels}, l));

%% A5. Target ERP and its measures (Lesson 2)
T = pop_rmbase(pop_epoch(A, {'go'}, [-0.2 0.8]), [-200 0]);  n0 = T.trials;
T = pop_eegthresh(T, 1, eeg, -P.reject_uv, P.reject_uv, T.xmin, T.xmax, 0, 1);
fprintf('[tgt] %d of %d epochs kept\n', T.trials, n0);
erp = mean(T.data, 3);  t = T.times;
w = t >= 80 & t <= 140;  x = erp(ch(T, 'FCz'), :);  [pk, k] = min(x(w));  tw = t(w);
fprintf('[tgt] FCz N1 peak %.2f uV at %.0f ms, mean 80-140 %.2f uV\n', pk, tw(k), mean(x(w)));
w = t >= 250 & t <= 500;  x = erp(ch(T, 'Pz'), :);  [pk, k] = max(x(w));  tw = t(w);
cs = cumsum(max(x(w), 0));
fprintf('[tgt] Pz P3 peak %.2f uV at %.0f ms, mean 250-500 %.2f uV, 50%% area latency %.0f ms\n', ...
        pk, tw(k), mean(x(w)), tw(find(cs >= cs(end) / 2, 1)));
gfp = std(erp(eeg, :), 1, 1);  [g, k] = max(gfp .* (t > 50));
fprintf('[tgt] GFP max %.2f uV at %.0f ms\n', g, t(k));
i = ch(T, 'Cz');  s = reshape((-1).^(1:T.trials), 1, 1, []);  pm = mean(T.data(i, :, :) .* s, 3);
fprintf('[tgt] Cz plus-minus RMS %.2f uV, ERP RMS 0-600 ms %.2f uV\n', sqrt(mean(pm.^2)), sqrt(mean(erp(i, t >= 0 & t <= 600).^2)));
figure; pop_timtopo(pop_select(T, 'channel', eeg), [-200 796], [120 310], 'Target ERP');
figure; pop_erpimage(T, 1, ch(T, 'Pz'), [], 'Pz', 5, 1, {'press'}, [], 'latency', 'erp', 'on', 'cbar', 'on', 'caxis', [-15 15]);

%% A6. Cue ERP and CNV (Lesson 3)
C1 = pop_rmbase(pop_epoch(A, {'cue_only'}, [-0.5 3]), [-200 0]);
C1 = pop_eegthresh(C1, 1, eeg, -P.reject_uv, P.reject_uv, C1.xmin, C1.xmax, 0, 1);
C2 = pop_rmbase(pop_epoch(A, {'cue_go'}, [-0.5 3]), [-200 0]);
C2 = pop_eegthresh(C2, 1, eeg, -P.reject_uv, P.reject_uv, C2.xmin, C2.xmax, 0, 1);
fprintf('[cnv] cue_only %d kept, cue_go %d kept\n', C1.trials, C2.trials);
tc = C1.times;  w = tc >= 1000 & tc <= 1500;
for c = {'Fz', 'FCz', 'Cz', 'CPz', 'Pz', 'Oz', 'C3', 'C4'}
    fprintf('[cnv] %-3s 1000-1500 ms: cue_only %6.2f uV, cue_go %6.2f uV\n', c{1}, ...
            mean(mean(C1.data(ch(C1, c{1}), w, :), 3)), mean(mean(C2.data(ch(C2, c{1}), w, :), 3)));
end
v = squeeze(mean(C1.data(ch(C1, 'Cz'), w, :), 2));
fprintf('[cnv] Cz cue_only %.2f uV, SE over trials %.2f uV\n', mean(v), std(v) / sqrt(numel(v)));
m = mean(C1.data(ch(C1, 'Cz'), :, :), 3);
w2 = tc >= 50 & tc <= 150;  [a, k] = min(m(w2));  tw = tc(w2);  fprintf('[cue] Cz N1 %.2f uV at %.0f ms\n', a, tw(k));
w2 = tc >= 150 & tc <= 260; [a, k] = max(m(w2));  tw = tc(w2);  fprintf('[cue] Cz positivity %.2f uV at %.0f ms\n', a, tw(k));
for hp = [0.1 0.5 1]
    [B, ~, b] = pop_eegfiltnew(A, 'locutoff', hp);
    Cb = pop_rmbase(pop_epoch(B, {'cue_only'}, [-0.5 3]), [-200 0]);
    fprintf('[hp] %.2f Hz (order %d): Cz cue_only 1000-1500 %6.2f uV\n', hp, numel(b) - 1, mean(mean(Cb.data(ch(Cb, 'Cz'), w, :), 3)));
end
clear B Cb

%% A7. Response-locked (Lesson 3, step 4)
Q = pop_rmbase(pop_epoch(A, {'press'}, [-1.2 0.6]), [-1200 -1000]);
Q = pop_eegthresh(Q, 1, eeg, -P.reject_uv, P.reject_uv, Q.xmin, Q.xmax, 0, 1);
q = mean(Q.data, 3);  [a, k] = min(q(ch(Q, 'FCz'), Q.times > -200 & Q.times < 200));  tw = Q.times(Q.times > -200 & Q.times < 200);
fprintf('[resp] %d epochs; FCz minimum %.2f uV at %.0f ms\n', Q.trials, a, tw(k));
clear A T C1 C2 Q

%% B1. Reading finger-tapping data: unzip if needed (download: see Lesson 4)
dd = fullfile(d2, 'data', 'EEG_finger_tapping_data');
if ~isfolder(dd), unzip(fullfile(d2, 'EEG_finger_tapping_data.zip'), fullfile(d2, 'data')); end
S = load(fullfile(dd, 'Participant1.mat'));  C = S.Participant1;  clear S
on = cellfun(@(x) find(x == 0, 1), C(20, 1, :));
fprintf('[tap] P1 right taps: first sensor 0 at sample %d to %d\n', min(on), max(on));  clear C

%% B2. Person averages per condition
nP = 14;  cn = {'tap_right', 'rest', 'tap_left'};
for p = 1:nP
    E = c3_reading2eeglab(fullfile(dd, sprintf('Participant%d.mat', p)));
    E = pop_rmbase(E, [-3000 -2500]);
    if p == 1, lab = {E.chanlocs.labels};  t = E.times;  G = nan(E.nbchan, E.pnts, 3, nP); end
    nt = zeros(1, 3);
    for c = 1:3
        ix = find(strcmp({E.epoch.eventtype}, cn{c}));
        G(:, :, c, p) = mean(E.data(:, :, ix), 3);  nt(c) = numel(ix);
    end
    fprintf('[subj] P%-2d trials right/rest/left %d/%d/%d\n', p, nt);
end
clear E

%% B3. RP and LRP (Lesson 4)
ci = @(l) find(strcmp(lab, l));  w = t >= -200 & t <= 0;  we = t >= -1500 & t <= -500;
tap = @(win) squeeze(mean(mean(G(ci('Cz'), win, [1 3], :), 3), 2)) - squeeze(mean(G(ci('Cz'), win, 2, :), 2));
d = tap(w);   fprintf('[rp] Cz tap-rest -200..0: %.2f uV, SE %.2f, t(%d) = %.2f, %d of %d negative\n', mean(d), std(d) / sqrt(nP), nP - 1, mean(d) / (std(d) / sqrt(nP)), sum(d < 0), nP);
d = tap(we);  fprintf('[rp] Cz tap-rest -1500..-500: %.2f uV, SE %.2f, %d of %d negative\n', mean(d), std(d) / sqrt(nP), sum(d < 0), nP);
c3 = ci('C3');  c4 = ci('C4');
for h = [1 3], fprintf('[lat] %s: C3 %.2f, C4 %.2f uV\n', cn{h}, mean(mean(G(c3, w, h, :), 2), 4), mean(mean(G(c4, w, h, :), 2), 4)); end
L  = squeeze(0.5 * ((G(c3, :, 1, :) - G(c4, :, 1, :)) + (G(c4, :, 3, :) - G(c3, :, 3, :))));
lw = mean(L(w, :), 1);
fprintf('[lrp] -200..0: %.2f uV, SE %.2f, t(%d) = %.2f, %d of %d negative\n', mean(lw), std(lw) / sqrt(nP), nP - 1, mean(lw) / (std(lw) / sqrt(nP)), sum(lw < 0), nP);
figure; plot(t, squeeze(mean(mean(G(ci('Cz'), :, [1 3], :), 3), 4)), t, squeeze(mean(G(ci('Cz'), :, 2, :), 4)), t, mean(L, 2));
legend({'Cz, tap', 'Cz, rest', 'LRP'}); xlabel('Time from the tap (ms)'); ylabel('\muV'); xlim([-2500 1000]);

%% B4. Simulation: a slow ramp through EEGLAB's high-pass (Lesson 4, step 4)
fs = 1024;  tr = zeros(1, 12 * fs);  o = 6 * fs;
tr(o - 1.5*fs + 1 : o) = -5 * ((1:1.5*fs) / (1.5*fs)).^2;
tr(o + 1 : o + 0.5*fs) = linspace(-5, 0, 0.5*fs);
X = eeg_emptyset;  X.data = repmat(tr, 1, 30);  X.srate = fs;  X.nbchan = 1;  X.pnts = numel(X.data);
X.trials = 1;  X.xmin = 0;  X.chanlocs = struct('labels', 'sim');  X = eeg_checkset(X);
for hp = [0.1 0.5 1]
    Y = pop_eegfiltnew(X, 'locutoff', hp);
    y = reshape(Y.data, numel(tr), []);  y = mean(y(:, 10:20), 2)';
    y = y - mean(y(o - 3*fs + 1 : o - 2.5*fs));
    fprintf('[sim] %.1f Hz: at the tap %.2f uV (true -5), at -1 s %.2f (true %.2f)\n', hp, y(o), y(o - fs), tr(o - fs));
end
