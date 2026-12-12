% HT_SOLUTION  The answer key of the EEGLAB hands-on test, as one script.
%
% Data: OpenNeuro ds003061 (Delorme, auditory oddball with eyes closed), run 1 of all 13
% participants. Every number in answers/answer-key.md is printed by this script with a
% tag such as [raw], [beh] or [erp]. Try the test yourself before you run it.
%
% Tested with EEGLAB 2026.1.0 and MATLAB R2023b. Needs the Picard, Zapline-plus,
% ICLabel and Fieldtrip-lite extensions, and ht_prepare.m, c3_preprocess.m and
% c5_dipole_area.m (same folder). pwelch is in the Signal Processing Toolbox, ttest2 and
% ttest in the Statistics and Machine Learning Toolbox. Part A cleans every participant
% (about 4 to 8 minutes each) and is skipped for anyone already done.

%% 0. Setup
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
dataroot = 'D:\eeg-courses-data';                       % change to your data folder
rawdir = fullfile(dataroot, 'ds003061');
out    = fullfile(dataroot, 'derivatives', 'ht');  ep = fullfile(out, 'epochs');
if ~isfolder(ep), mkdir(ep); end
if ~exist('picard', 'file'), plugin_askinstall('picard', 'picard', true); end
if ~exist('clean_data_with_zapline_plus_eeglab_wrapper', 'file')
    plugin_askinstall('zapline-plus', 'clean_data_with_zapline_plus', true);
end
if ~exist('ft_timelockstatistics', 'file'), plugin_askinstall('Fieldtrip-lite', 'ft_timelockstatistics', true); end
subs = arrayfun(@(s) sprintf('sub-%03d', s), 1:13, 'uni', 0);  ns = numel(subs);
if ~isfile(fullfile(rawdir, 'participants.tsv'))
    websave(fullfile(rawdir, 'participants.tsv'), 'https://s3.amazonaws.com/openneuro.org/ds003061/participants.tsv');
end
PT = readtable(fullfile(rawdir, 'participants.tsv'), 'FileType', 'text', 'Delimiter', '\t');
ac = strcmp(PT.Air_conditioning, 'on')';

P = struct();
P.clean   = struct('srate', [], 'hp_analysis', 0.05, 'hp_ica', 1, 'srate_ica', 128, 'ic_thresh', 0.6);
P.types   = {'standard', 'oddball_with_reponse', 'noise'};   % the spelling is the dataset's
P.epoch   = [-1 1.5];  P.base = [-200 0];  P.reject = 150; P.rejwin = [-0.2 0.8];   % the ±150 µV rule is checked in the ERP window only
P.n1      = [80 130];  P.p3a = [250 350];  P.p3b = [300 500];  P.lat = [250 700];
P.cl_time = [0 800];   P.naccu = 1000;   % with 10 people there are only 2^10 = 1024 sign flips
P.tf_cycles = [3 0.8]; P.tf_freqs = [3 30]; P.tf_nfreqs = 28; P.tf_base = [-300 0];
P.theta = [4 7];  P.alpha = [8 12];  P.theta_win = [150 400];  P.alpha_win = [400 800];
P.elec2mni = [0 0 0 0 0 -pi/2 1 1 1];
P.min_dur = 600; P.max_bad = 13;   % exclusion rule, set before the analysis: run under 10 min, or more than 20 % of 64 channels bad

%% A. Raw data of sub-001 (Part 1 of the test)
d1 = fullfile(rawdir, 'sub-001', 'eeg');  f1 = 'sub-001_task-P300_run-1_eeg.set';
if ~isfile(fullfile(d1, f1))
    if ~isfolder(d1), mkdir(d1); end
    websave(fullfile(d1, f1), ['https://s3.amazonaws.com/openneuro.org/ds003061/sub-001/eeg/' f1]);
end
R = pop_loadset('filename', f1, 'filepath', d1);
[ut, ~, k] = unique({R.chanlocs.type});
fprintf('[raw] %d channels (%s), %d Hz, %.1f s, %d events\n', R.nbchan, strjoin(cellfun(@(u, n) sprintf('%s %d', u, n), ut, num2cell(accumarray(k(:), 1))', 'uni', 0), ', '), R.srate, R.pnts / R.srate, numel(R.event));
[ue, ~, k] = unique({R.event.type});  n = accumarray(k(:), 1);
fprintf('[raw] events: %s\n', strjoin(cellfun(@(u, c) sprintf('%s %d', u, c), ue, num2cell(n)', 'uni', 0), ', '));
fprintf('[raw] mean of Fp1 %.0f uV, of Oz %.0f uV; EEG.ref = %s\n', mean(R.data(strcmp({R.chanlocs.labels}, 'Fp1'), :)), mean(R.data(strcmp({R.chanlocs.labels}, 'Oz'), :)), char(string(R.ref)));
isi = diff([R.event(ismember({R.event.type}, P.types)).latency]) / R.srate;
fprintf('[raw] stimulus onset asynchrony: median %.3f s, 5th-95th percentile %.3f-%.3f s\n', median(isi), prctile(isi, [5 95]));
clear R

%% B. Clean every participant (Part 2)
for s = 1:ns
    f = [subs{s} '_task-P300_clean.set'];
    if isfile(fullfile(out, f)), continue; end
    [A, info] = ht_prepare(subs{s}, rawdir, P.clean);
    A.etc.ht_info = info;
    pop_saveset(A, 'filename', f, 'filepath', out);
end
lin = nan(1, ns); inc = true(1, ns);
for s = 1:ns
    A = pop_loadset('filename', [subs{s} '_task-P300_clean.set'], 'filepath', out, 'loadmode', 'info');
    I = A.etc.ht_info;  lin(s) = I.line_db;  inc(s) = I.dur >= P.min_dur && numel(I.bad) <= P.max_bad;
    fprintf('[prep] %s %4.0f s, AC %-3s line %5.1f dB; bad %-12s rank %d; ICs removed %d (eye %d, muscle %d); brain ICs %d; max eye p %.2f\n', ...
        subs{s}, I.dur, PT.Air_conditioning{s}, I.line_db, strjoin(I.bad, ' '), I.rank, numel(I.ics_removed), I.n_eye, I.n_muscle, I.n_brain, I.eye_max);
end
[~, p, ~, st] = ttest2(lin(ac), lin(~ac), 'vartype', 'unequal');
fprintf('[excl] excluded: %s; analysed: n = %d\n', strjoin(subs(~inc), ', '), sum(inc));
fprintf('[ac] 50 Hz line noise, AC on (n = %d) %.1f dB vs off (n = %d) %.1f dB; Welch t(%.1f) = %.2f, p = %.3f\n', sum(ac), mean(lin(ac)), sum(~ac), mean(lin(~ac)), st.df, st.tstat, p);

%% C. Behaviour, epochs and each person's ERPs (Parts 1 and 3)
subs = subs(inc); grp = PT.Air_conditioning(inc); ns = numel(subs);   % from here on, the included people only
G = cell(3, ns); ntr = nan(ns, 3); beh = nan(ns, 5); cmd = {}; X3 = cell(ns, 2);   % X3: single trials at Fz, Cz, Pz for Part 4
for s = 1:ns
    A = pop_loadset('filename', [subs{s} '_task-P300_clean.set'], 'filepath', out);
    ty = {A.event.type};
    hit = sum(strcmp(ty, 'oddball_with_reponse')); miss = sum(strcmp(ty, 'oddball'));
    fan = sum(strcmp(ty, 'noise_with_reponse')); fas = sum(strcmp(ty, 'standard_with_reponse'));
    rt = [A.event(strcmp(ty, 'oddball_with_reponse')).response_time];  if iscell(rt), rt = cell2mat(rt); end
    beh(s, :) = [hit miss fan fas median(rt)];
    E = pop_epoch(A, P.types, P.epoch);
    E = pop_rmbase(E, P.base);
    E = pop_eegthresh(E, 1, 1:E.nbchan, -P.reject, P.reject, P.rejwin(1), P.rejwin(2), 0, 1);
    tl = cell(1, E.trials);
    for q = 1:E.trials
        et = E.epoch(q).eventtype; el = E.epoch(q).eventlatency; if ~iscell(et), et = {et}; el = {el}; end
        tl{q} = et{find(abs(cell2mat(el)) < 1e-6, 1)};
    end
    for c = 1:2, X3{s, c} = E.data(cellfun(@(x) find(strcmp({E.chanlocs.labels}, x)), {'Fz', 'Cz', 'Pz'}), :, strcmp(tl, P.types{c})); end
    for c = 1:3, ntr(s, c) = sum(strcmp(tl, P.types{c})); G{c, s} = mean(E.data(:, :, strcmp(tl, P.types{c})), 3); end
    E.subject = subs{s}; E.group = grp{s};
    pop_saveset(E, 'filename', [subs{s} '_epochs.set'], 'filepath', ep);
    cmd{end+1} = {'index', s, 'load', fullfile(ep, [subs{s} '_epochs.set']), 'subject', subs{s}}; %#ok<SAGROW>
    fprintf('[beh] %s hits %3d, misses %d, false alarms noise %d standard %d, median RT %.0f ms; epochs %d/%d/%d\n', subs{s}, beh(s, :), ntr(s, :));
end
hr = beh(:, 1) ./ (beh(:, 1) + beh(:, 2));
fprintf('[beh] hit rate mean %.3f (min %.3f); false alarms in total: noise %d, standard %d; RT mean of medians %.0f ms (sd %.0f, range %.0f-%.0f)\n', ...
    mean(hr), min(hr), sum(beh(:, 3)), sum(beh(:, 4)), mean(beh(:, 5)), std(beh(:, 5)), min(beh(:, 5)), max(beh(:, 5)));
fprintf('[beh] epochs kept, mean: standard %.0f, oddball %.0f, noise %.0f\n', mean(ntr));
tt = E.times; fs_ep = E.srate; chanlocs = E.chanlocs; chans = {E.chanlocs.labels}; ci = @(c) find(strcmp(chans, c));
win = @(w) tt >= w(1) & tt <= w(2);
M = @(c, ch, w) cellfun(@(g) mean(g(ci(ch), win(w))), G(c, :));       % one value per person

%% D. ERP measures and paired tests (Part 3)
n1 = M(1, 'FCz', P.n1);
fprintf('[erp] N1 standard FCz %d-%d ms: %.2f uV (sd %.2f)\n', P.n1, mean(n1), std(n1));
for row = {{2, 'Pz', P.p3b, 'P3b oddball'}, {3, 'FCz', P.p3a, 'P3a noise'}, {2, 'FCz', P.p3a, 'oddball at FCz'}, {3, 'Pz', P.p3b, 'noise at Pz'}}
    r = row{1}; a = M(r{1}, r{2}, r{3}); b = M(1, r{2}, r{3});
    [~, p, cI, st] = ttest(a, b);  dz = mean(a - b) / std(a - b);
    fprintf('[erp] %-15s %s %d-%d ms: %.2f vs standard %.2f uV; paired t(%d) = %.2f, p = %.2g, dz = %.2f, CI [%.2f %.2f]\n', r{4}, r{2}, r{3}, mean(a), mean(b), st.df, st.tstat, p, dz, cI);
end
% where is each difference largest? (difference waves, 13-person average)
for c = 2:3
    w = win(ifelse_(c == 2, P.p3b, P.p3a));
    D = mean(cat(3, G{c, :}) - cat(3, G{1, :}), 3);  [v, k] = max(mean(D(:, w), 2));
    fprintf('[topo] %s minus standard, %.0f-%.0f ms: largest at %s (%.2f uV); Fz %.2f, Cz %.2f, Pz %.2f\n', P.types{c}, tt(find(w, 1)), tt(find(w, 1, 'last')), chans{k}, v, mean(D(ci('Fz'), w)), mean(D(ci('Cz'), w)), mean(D(ci('Pz'), w)));
end
% anterior-posterior index of each difference: FCz minus Pz, per person, P3a window vs P3b window
ap_n = (M(3, 'FCz', P.p3a) - M(1, 'FCz', P.p3a)) - (M(3, 'Pz', P.p3a) - M(1, 'Pz', P.p3a));
ap_o = (M(2, 'FCz', P.p3b) - M(1, 'FCz', P.p3b)) - (M(2, 'Pz', P.p3b) - M(1, 'Pz', P.p3b));
[~, p, ~, st] = ttest(ap_n, ap_o);
fprintf('[topo] FCz-minus-Pz of the difference: noise %.2f uV, oddball %.2f uV; paired t(%d) = %.2f, p = %.2g\n', mean(ap_n), mean(ap_o), st.df, st.tstat, p);
% latencies: 50% area of the difference waves
for c = 2:3
    ch = ifelse_(c == 2, 'Pz', 'FCz'); w = win(P.lat); tw = tt(w); lat = nan(1, ns);
    for s = 1:ns
        x = G{c, s}(ci(ch), w) - G{1, s}(ci(ch), w); x(x < 0) = 0;
        if sum(x) > 0, cs = cumsum(x) / sum(x); lat(s) = tw(find(cs >= 0.5, 1)); end   % NaN if the difference is never positive
    end
    L{c} = lat; %#ok<SAGROW>
    fprintf('[lat] %s minus standard at %s, 50%% area %d-%d ms: %.0f ms (sd %.0f, n = %d)\n', P.types{c}, ch, P.lat, mean(lat, 'omitnan'), std(lat, 'omitnan'), sum(~isnan(lat)));
end
[~, p, ~, st] = ttest(L{3}, L{2});
fprintf('[lat] noise (FCz) vs oddball (Pz): paired t(%d) = %.2f, p = %.2g\n', st.df, st.tstat, p);

%% E. STUDY, design and cluster-based permutation (Part 6)
[STUDY, ALLEEG] = std_editset([], [], 'name', 'ds003061 auditory oddball', 'task', 'P300', ...
    'filename', 'ht_study.study', 'filepath', out, 'commands', cmd, 'updatedat', 'off', 'savedat', 'off');
STUDY = std_makedesign(STUDY, ALLEEG, 1, 'name', 'stimulus', 'variable1', 'type', 'values1', P.types, 'vartype1', 'categorical');
fprintf('[study] %d datasets; variable type = %s, pairing %s\n', numel(ALLEEG), strjoin(STUDY.design(1).variable(1).value, '/'), STUDY.design(1).variable(1).pairing);
STUDY = pop_statparams(STUDY, 'default');
[STUDY, nb] = std_prepare_neighbors(STUDY, ALLEEG, 'force', 'on', 'channels', chans);
clear ALLEEG   % the STUDY loaded every epoched dataset; the test below only needs the averages in G
keep = win(P.cl_time); tk = tt(keep);
for c = 2:3
    D = {cat(3, G{c, :}), cat(3, G{1, :})}; D = cellfun(@(x) single(x(:, keep, :)), D, 'uni', 0);
    rng(0);
    F = statcondfieldtrip(D, 'paired', 'on', 'method', 'permutation', 'naccu', P.naccu, 'mcorrect', 'cluster', ...
        'neighbours', nb, 'alpha', 0.05, 'structoutput', 'on', 'chandim', 1);
    m = logical(F.mask); dY = mean(D{1}, 3) - mean(D{2}, 3);
    for sg = [1 -1]
        mm = m & sign(dY) == sg;  if ~any(mm(:)), continue; end
        for pv = unique(F.pval(mm))'
            cc = mm & F.pval == pv; [cI, tI] = find(cc);
            fprintf('[clust] %s vs standard: %s, p = %.4f, %d points, %.0f to %.0f ms, %d channels, mean diff %+.2f uV\n', P.types{c}, ...
                ifelse_(sg > 0, 'larger', 'smaller'), pv, sum(cc(:)), min(tk(tI)), max(tk(tI)), numel(unique(cI)), mean(dY(cc)));
        end
    end
end

clear STUDY D F nb E   % free memory: the STUDY holds all epoched datasets

%% F. Eyes-closed alpha (Part 4)
iaf = nan(1, ns); pk = nan(1, ns); apow = nan(1, ns); spec = [];
for s = 1:ns
    A = pop_loadset('filename', [subs{s} '_task-P300_clean.set'], 'filepath', out);
    [pw, f] = pwelch(double(A.data(strcmp({A.chanlocs.labels}, 'Oz'), :)), hamming(4*A.srate), 2*A.srate, 4*A.srate, A.srate);
    spec(s, :) = pw; %#ok<SAGROW>
    a = f >= 7 & f <= 13;  iaf(s) = sum(f(a) .* pw(a)) / sum(pw(a));  [~, k] = max(pw(a)); fa = f(a); pk(s) = fa(k);
    clear A
    apow(s) = 10*log10(mean(pw(f >= 8 & f <= 12)) / mean(pw((f >= 3 & f <= 6) | (f >= 15 & f <= 25))));
end
fspec = f;
fprintf('[iaf] Oz, whole recording: centre of gravity %.2f Hz (sd %.2f, range %.2f-%.2f); peak %.2f Hz; alpha / neighbours %.1f dB (range %.1f-%.1f)\n', ...
    mean(iaf), std(iaf), min(iaf), max(iaf), mean(pk), mean(apow), min(apow), max(apow));

%% G. Time-frequency: oddball vs standard (Part 4)
chs = {'Fz', 'Cz', 'Pz'}; T = nan(ns, 3, 2, 3); EG = 0; IG = 0;   % EG, IG: grand ERSP and ITC; T: person x channel x condition x (theta ERSP, alpha ERSP, theta ITC)
for s = 1:ns
    for h = 1:3
        for c = 1:2
            x = double(squeeze(X3{s, c}(h, :, :)));   % same epochs as the ERPs
            [ersp, itc, ~, tms, frq] = newtimef(x, numel(tt), [tt(1) tt(end)], fs_ep, P.tf_cycles, 'freqs', P.tf_freqs, ...
                'nfreqs', P.tf_nfreqs, 'timesout', 200, 'baseline', P.tf_base, 'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off');
            EG = EG + reshape(ersp, [1 1 size(ersp)]) .* ((1:3)' == h & (1:2) == c) / ns;
            IG = IG + reshape(abs(itc), [1 1 size(itc)]) .* ((1:3)' == h & (1:2) == c) / ns;
            th = frq >= P.theta(1) & frq <= P.theta(2); al = frq >= P.alpha(1) & frq <= P.alpha(2);
            T(s, h, c, :) = [mean(ersp(th, tms >= P.theta_win(1) & tms <= P.theta_win(2)), 'all'), ...
                             mean(ersp(al, tms >= P.alpha_win(1) & tms <= P.alpha_win(2)), 'all'), ...
                             mean(abs(itc(th, tms >= P.theta_win(1) & tms <= P.theta_win(2))), 'all')];
        end
    end
end
fprintf('[tf] output times %.0f to %.0f ms\n', tms(1), tms(end));
mn = {'theta ERSP', 'alpha ERSP', 'theta ITC'};
for h = 1:3, for q = 1:3
    a = T(:, h, 2, q); b = T(:, h, 1, q); [~, p, ~, st] = ttest(a, b);
    fprintf('[tf] %-2s %-10s oddball %+.2f, standard %+.2f; paired t(%d) = %.2f, p = %.2g\n', chs{h}, mn{q}, mean(a), mean(b), st.df, st.tstat, p);
end, end

%% H. Components and dipoles of sub-001 (Part 5)
A = pop_loadset('filename', 'sub-001_task-P300_clean.set', 'filepath', out);
% The last re-reference of the cleaning used interpolated channels, so EEGLAB removed the
% ICA fields. Put the decomposition back on the channels it was learned from: selecting
% them and taking their average reference gives back exactly the data ICA saw.
F = A.etc.ica_full;
A = pop_select(A, 'channel', F.chanlabels);  A = pop_reref(A, []);
assert(isequal({A.chanlocs.labels}, F.chanlabels));
A.icaweights = F.weights; A.icasphere = F.sphere; A.icawinv = F.winv; A.icachansind = 1:A.nbchan;
A.icaact = []; A = eeg_checkset(A, 'ica');
nc = size(A.icaweights, 1);  C = F.iclabel;  kept = setdiff(1:nc, F.removed);
fprintf('[dip] sub-001: %d channels, %d components, %d removed in cleaning (%s)\n', A.nbchan, nc, numel(F.removed), mat2str(F.removed));
A = pop_dipfit_settings(A, 'model', 'standardBEM', 'coord_transform', P.elec2mni, 'chansel', 1:A.nbchan);
A = pop_multifit(A, 1:nc, 'threshold', 100, 'dipoles', 1);
rv = arrayfun(@(m) m.rv, A.dipfit.model)';  pos = cell2mat(arrayfun(@(m) m.posxyz(1, :), A.dipfit.model', 'uni', 0));
ar = c5_dipole_area(pos);
good = intersect(find(rv < 0.15 & C(:, 1) >= 0.5)', kept);
fprintf('[dip] kept components with RV < 15%%: %d; of these brain >= 0.5: %d\n', sum(rv(kept) < 0.15), numel(good));
X = eeg_getdatact(A, 'component', 1:nc);
[Pc, f] = pwelch(double(X'), hamming(4*A.srate), 2*A.srate, 4*A.srate, A.srate);  Pc = Pc';  clear X
rel = 10*log10(mean(Pc(:, f >= 8 & f <= 12), 2) ./ mean(Pc(:, (f >= 3 & f <= 6) | (f >= 15 & f <= 25)), 2));
[~, o] = sort(rel(good), 'descend');
for c = good(o(1:min(4, end)))
    fprintf('[dip] IC%-2d brain %.2f, alpha %+.1f dB, RV %.1f%%, [%.0f %.0f %.0f] %s\n', c, C(c, 1), rel(c), 100*rv(c), pos(c, :), ar{c});
end
% which components make the oddball P3b? pvaf over 300-500 ms, all channels
E = pop_epoch(A, {'oddball_with_reponse'}, [-0.3 0.8]); E = pop_rmbase(E, P.base);
X = mean(E.data, 3); w = E.times >= P.p3b(1) & E.times <= P.p3b(2); act = eeg_getdatact(E, 'component', 1:nc); act = mean(act, 3);
pv = nan(1, nc);
pv(kept) = arrayfun(@(c) 100 * (1 - mean(var(X(:, w) - A.icawinv(:, c) * act(c, w), 0, 1)) / mean(var(X(:, w), 0, 1))), kept);
[~, o] = sort(pv, 'descend', 'MissingPlacement', 'last');
for c = o(1:4)
    fprintf('[pvaf] IC%-2d pvaf %.1f%%, brain %.2f, RV %.1f%%, [%.0f %.0f %.0f] %s\n', c, pv(c), C(c, 1), 100*rv(c), pos(c, :), ar{c});
end

save(fullfile(out, 'ht_results.mat'), 'subs', 'inc', 'G', 'tt', 'chanlocs', 'ntr', 'beh', 'lin', 'ac', 'L', 'iaf', 'pk', 'apow', 'spec', 'fspec', ...
    'T', 'EG', 'IG', 'tms', 'frq', 'rv', 'pos', 'ar', 'C', 'rel', 'pv', 'kept', 'P');
winv = A.icawinv; icalocs = A.chanlocs; save(fullfile(out, 'ht_results.mat'), 'winv', 'icalocs', '-append');
disp('HT SOLUTION DONE');

function y = ifelse_(c, a, b)
if c, y = a; else, y = b; end
end
