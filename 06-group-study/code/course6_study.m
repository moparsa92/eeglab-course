% COURSE6_STUDY  Every analysis of Course 6 (group statistics with STUDY) as one script.
%
% Data: OpenNeuro ds003690, simple reaction time task, 12 young (sub-AB4 ... sub-AB33)
% and 12 older (sub-AB7 ... sub-AB32) participants. Part A cleans every participant with
% the Course 2 pipeline, cuts epochs and checks the quality of each person. Part B
% builds the EEGLAB STUDY and its 2 x 2 design (type: cue/go, within; group:
% Young/Older, between) and precomputes ERPs and spectra. Part C tests the group effect
% on the ERP: one window, the EEGLAB statistics over time, and FieldTrip cluster-based
% permutation over all channels and times. Part D compares spectra (individual alpha
% frequency, aperiodic slope) and time-frequency power (ERSP).
%
% Tested with EEGLAB 2026.1.0 and MATLAB R2023b. Needs the Picard, Zapline-plus,
% ICLabel and Fieldtrip-lite extensions (installed below if missing), and c6_prepare.m
% and c3_preprocess.m (same folder). ttest2 is in the Statistics and Machine Learning
% Toolbox. Part A1 takes about 6 minutes per participant (2.5 hours for 24) and is
% skipped for anyone already done. Every number the lessons quote is printed with a tag
% such as [qc], [erp] or [clust].

%% 0. Setup
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
dataroot = 'D:\eeg-courses-data';                      % change to your data folder
rawdir = fullfile(dataroot, 'ds003690');
cd6    = fullfile(dataroot, 'derivatives', 'c6');  ep = fullfile(cd6, 'epochs');
if ~isfolder(ep), mkdir(ep); end
if ~exist('picard', 'file'), plugin_askinstall('picard', 'picard', true); end
if ~exist('clean_data_with_zapline_plus_eeglab_wrapper', 'file')
    plugin_askinstall('zapline-plus', 'clean_data_with_zapline_plus', true);
end
if ~exist('ft_timelockstatistics', 'file'), plugin_askinstall('Fieldtrip-lite', 'ft_timelockstatistics', true); end

young = {'sub-AB4','sub-AB6','sub-AB9','sub-AB10','sub-AB13','sub-AB15','sub-AB16','sub-AB25','sub-AB26','sub-AB28','sub-AB31','sub-AB33'};
older = {'sub-AB7','sub-AB8','sub-AB11','sub-AB12','sub-AB14','sub-AB17','sub-AB19','sub-AB20','sub-AB21','sub-AB22','sub-AB23','sub-AB32'};
subs = [young older];  grp = [repmat({'Young'}, 1, 12) repmat({'Older'}, 1, 12)];  ns = numel(subs);

% every choice in one place
P = struct();
P.clean     = struct('srate', 250, 'hp_analysis', 0.05, 'hp_ica', 1, 'srate_ica', 125, 'ic_thresh', 0.6);
P.epoch     = [-1 1.5];      P.base = [-200 0];   P.reject = 150;   % s, ms, uV
P.rt_max    = 1.5;           % s: first press after go within this time
P.blink_ch  = {'AF3', 'AF4'};  P.blink_uv = 75;  P.blink_pct = 5;   % QC: blinks left after ICA
P.win       = {[300 600], [250 450]};   % Pz window for cue and go (ms)
P.lat_win   = [250 700];     % 50% fractional-area latency of the go P3 (ms)
P.cl_time   = [0 800];       % cluster test window (ms)
P.naccu     = 2000;          % permutations
P.iaf_band  = [7 13];        % Hz, centre of gravity
P.ap_fit    = [2 40];  P.ap_skip = [6 14];   % aperiodic fit range and the alpha range left out
P.tf_chans  = {'C3', 'C4', 'Cz', 'Pz', 'Oz'};
P.tf_cycles = [3 0.8];  P.tf_freqs = [4 40];  P.tf_nfreqs = 37;  P.tf_base = [-700 -200];
P.tf_win    = [300 600];  P.alpha = [8 12];  P.beta = [15 25];

%% A1. Clean every participant (Lesson 1): download, events, template positions, Course 2 pipeline
for s = 1:ns
    f = [subs{s} '_task-simpleRT_clean.set'];
    if isfile(fullfile(cd6, f)), continue; end
    t0 = tic;
    [A, info] = c6_prepare(subs{s}, rawdir, P.clean);
    pop_saveset(A, 'filename', f, 'filepath', cd6);
    fprintf('[prep] %s: bad %s, rank %d, ICs removed %s, %.0f s\n', subs{s}, strjoin(info.bad, ' '), info.rank, mat2str(info.ics_removed), toc(t0));
end

%% A2. Reaction times and epochs (Lesson 1)
rt = nan(ns, 1); ntr = nan(ns, 2); cmd = {};
for s = 1:ns
    A = pop_loadset('filename', [subs{s} '_task-simpleRT_clean.set'], 'filepath', cd6);
    ty = {A.event.type}; la = [A.event.latency]; g = find(strcmp(ty, 'go')); p = find(strcmp(ty, 'press')); r = nan(size(g));
    for k = 1:numel(g)
        q = p(la(p) > la(g(k)) & la(p) < la(g(k)) + P.rt_max*A.srate);
        if ~isempty(q), r(k) = (la(q(1)) - la(g(k))) / A.srate * 1000; end
    end
    rt(s) = median(r, 'omitnan');
    E = pop_epoch(A, {'cue', 'go'}, P.epoch);
    E = pop_rmbase(E, P.base);
    eegi = find(strcmp({E.chanlocs.type}, 'EEG'));
    E = pop_eegthresh(E, 1, eegi, -P.reject, P.reject, E.xmin, E.xmax, 0, 1);
    E = pop_select(E, 'channel', eegi);
    tl = c6_epochtype(E);
    ntr(s, :) = [sum(strcmp(tl, 'cue')) sum(strcmp(tl, 'go'))];
    E.subject = subs{s}; E.group = grp{s};
    pop_saveset(E, 'filename', [subs{s} '_epochs.set'], 'filepath', ep);
    cmd{end+1} = {'index', s, 'load', fullfile(ep, [subs{s} '_epochs.set']), 'subject', subs{s}, 'group', grp{s}}; %#ok<SAGROW>
    fprintf('[epo] %-9s %-5s RT %3.0f ms, epochs cue %d go %d, chans %d\n', subs{s}, grp{s}, rt(s), ntr(s, :), E.nbchan);
end
yg = strcmp(grp, 'Young');
[~, p, ~, st] = ttest2(rt(yg), rt(~yg), 'vartype', 'unequal');
fprintf('[rt] Young median %.0f ms (IQR %.0f-%.0f), Older %.0f ms (IQR %.0f-%.0f); Welch t(%.1f) = %.2f, p = %.2f\n', ...
    median(rt(yg)), prctile(rt(yg), [25 75]), median(rt(~yg)), prctile(rt(~yg), [25 75]), st.df, st.tstat, p);

%% A3. Quality check: blinks left after ICA, and each person's average ERPs (Lesson 1)
G = cell(2, ns); blink = nan(ns, 1);     % G{c, s}: channels x time average, c = 1 cue, 2 go
for s = 1:ns
    E = pop_loadset('filename', [subs{s} '_epochs.set'], 'filepath', ep);
    fp = ismember({E.chanlocs.labels}, P.blink_ch); w = E.times >= -200 & E.times <= 800;
    mx = reshape(max(max(abs(E.data(fp, w, :)), [], 1), [], 2), [], 1);
    blink(s) = 100 * mean(mx > P.blink_uv);
    tl = c6_epochtype(E);
    G{1, s} = mean(E.data(:, :, strcmp(tl, 'cue')), 3);  G{2, s} = mean(E.data(:, :, strcmp(tl, 'go')), 3);
    fprintf('[qc] %-9s %-5s epochs %3d, |AF3/AF4| > %d uV in %5.1f%% of epochs, median max %5.1f uV\n', subs{s}, grp{s}, E.trials, P.blink_uv, blink(s), median(mx));
end
tt = E.times; chans = {E.chanlocs.labels}; chanlocs = E.chanlocs;
drop = subs(blink > P.blink_pct);
fprintf('[qc] more than %d%% of epochs with blinks left: %s\n', P.blink_pct, strjoin(drop, ' '));

%% B1. Build the STUDY and its design (Lesson 2)
[STUDY, ALLEEG] = std_editset([], [], 'name', 'ds003690 simple RT, young vs older', 'task', 'simpleRT', ...
    'filename', 'c6_study.study', 'filepath', cd6, 'commands', cmd, 'updatedat', 'off', 'savedat', 'off');
STUDY = std_makedesign(STUDY, ALLEEG, 1, 'name', 'type x group', 'variable1', 'type', 'values1', {'cue', 'go'}, ...
    'vartype1', 'categorical', 'variable2', 'group', 'values2', {'Young', 'Older'}, 'vartype2', 'categorical');
v1 = STUDY.design(1).variable(1).value; v2 = STUDY.design(1).variable(2).value;
fprintf('[study] %d datasets, %d subjects; design: %s x %s\n', numel(ALLEEG), numel(STUDY.subject), strjoin(v1, '/'), strjoin(v2, '/'));

%% B2. Precompute ERPs and spectra (Lesson 2)
[STUDY, ALLEEG] = std_precomp(STUDY, ALLEEG, {}, 'savetrials', 'on', 'recompute', 'on', ...
    'erp', 'on', 'erpparams', {'rmbase', P.base}, ...
    'spec', 'on', 'specparams', {'specmode', 'fft', 'logtrials', 'off', 'freqrange', [1 40]});
STUDY = pop_savestudy(STUDY, ALLEEG, 'filename', 'c6_study.study', 'filepath', cd6);

%% C1. One window at Pz: t-test, effect size, confidence interval, latency (Lesson 3)
[STUDY, erp, t] = std_readdata(STUDY, ALLEEG, 'channels', {'Pz'}, 'datatype', 'erp');
for c = 1:2
    w = t >= P.win{c}(1) & t <= P.win{c}(2);
    y = mean(erp{c, 1}(w, :), 1); a = mean(erp{c, 2}(w, :), 1);
    [~, p, ci, st] = ttest2(y, a, 'vartype', 'unequal');
    d = (mean(y) - mean(a)) / sqrt((var(y) + var(a)) / 2);
    fprintf('[erp] %s Pz %d-%d ms: Young %.2f (sd %.2f), Older %.2f (sd %.2f); Welch t(%.1f) = %.2f, p = %.4f, d = %.2f, CI of diff [%.2f %.2f]\n', ...
        v1{c}, P.win{c}, mean(y), std(y), mean(a), std(a), st.df, st.tstat, p, d, ci);
end
w = t >= P.lat_win(1) & t <= P.lat_win(2); tw = t(w); L = cell(1, 2);
for g = 1:2
    x = erp{2, g}(w, :); x(x < 0) = 0; ca = cumsum(x) ./ sum(x);
    L{g} = arrayfun(@(s) tw(find(ca(:, s) >= 0.5, 1)), 1:size(x, 2));
end
[~, p, ~, st] = ttest2(L{1}, L{2}, 'vartype', 'unequal');
fprintf('[lat] go Pz 50%% area latency: Young %.0f ms (sd %.0f), Older %.0f ms (sd %.0f); t(%.1f) = %.2f, p = %.2f\n', mean(L{1}), std(L{1}), mean(L{2}), std(L{2}), st.df, st.tstat, p);

%% C2. EEGLAB statistics at every time point at Pz: none, FDR, permutation + FDR (Lesson 3)
STUDY = pop_erpparams(STUDY, 'topotime', [], 'plotgroups', 'together', 'plotconditions', 'apart', 'timerange', [-200 1000]);
meth = {{'method', 'param', 'mcorrect', 'none'}, {'method', 'param', 'mcorrect', 'fdr'}, {'method', 'perm', 'mcorrect', 'fdr', 'naccu', P.naccu}};
nm = {'param none', 'param fdr', 'perm fdr'};
for m = 1:3
    STUDY = pop_statparams(STUDY, 'groupstats', 'on', 'condstats', 'off', 'mode', 'eeglab', 'alpha', NaN, meth{m}{:});
    [STUDY, ~, tt2, pgroup] = std_erpplot(STUDY, ALLEEG, 'channels', {'Pz'}, 'noplot', 'on');
    for c = 1:2
        ix = find(pgroup{c} < 0.05);
        if isempty(ix), fprintf('[stat] %-10s group effect, %s: none (min p %.3g)\n', nm{m}, v1{c}, min(pgroup{c}));
        else, fprintf('[stat] %-10s group effect, %s: %d samples, first %.0f ms, last %.0f ms (min p %.3g)\n', nm{m}, v1{c}, numel(ix), tt2(ix(1)), tt2(ix(end)), min(pgroup{c})); end
    end
end
STUDY = pop_statparams(STUDY, 'groupstats', 'on', 'condstats', 'off', 'mode', 'eeglab', 'method', 'perm', 'mcorrect', 'fdr', 'alpha', 0.05, 'naccu', P.naccu);
std_erpplot(STUDY, ALLEEG, 'channels', {'Pz'}, 'design', 1);       % the figure in Lesson 3

%% C3. Cluster-based permutation over all channels and times (Lesson 3)
STUDY = pop_statparams(STUDY, 'default');            % std_prepare_neighbors needs STUDY.etc.statistics
[STUDY, nb] = std_prepare_neighbors(STUDY, ALLEEG, 'force', 'on', 'channels', chans);
fprintf('[clust] neighbours: %d channels, mean %.1f each\n', numel(nb), mean(arrayfun(@(x) numel(x.neighblabel), nb)));
keep = tt >= P.cl_time(1) & tt <= P.cl_time(2); tk = tt(keep);
CL = struct([]);
for run = 1:3            % 1: cue, all 24; 2: go, all 24; 3: go without the participants flagged in A3
    c = 1 + (run > 1); use = true(1, ns); if run == 3, use = ~ismember(subs, drop); end
    D = {cat(3, G{c, use & yg}), cat(3, G{c, use & ~yg})}; D = cellfun(@(x) x(:, keep, :), D, 'uni', 0);
    rng(0);
    F = statcondfieldtrip(D, 'paired', 'off', 'method', 'permutation', 'naccu', P.naccu, 'mcorrect', 'cluster', ...
        'neighbours', nb, 'alpha', 0.05, 'structoutput', 'on', 'chandim', 1);
    m = logical(F.mask); dY = mean(D{1}, 3) - mean(D{2}, 3);
    lbl = sprintf('%s, %d + %d', v1{c}, sum(use & yg), sum(use & ~yg));
    if ~any(m(:)), fprintf('[clust] %s: no significant cluster\n', lbl); end
    for sg = [1 -1]
        mm = m & sign(dY) == sg;  if ~any(mm(:)), continue; end
        for pv = unique(F.pval(mm))'
            cc = mm & F.pval == pv; [ci, ti] = find(cc);
            fprintf('[clust] %s: Young %s Older, p = %.4f, %d points, %.0f to %.0f ms, mean diff %+.2f uV, %d channels: %s\n', lbl, ...
                char('>' * (sg > 0) + '<' * (sg < 0)), pv, sum(cc(:)), min(tk(ti)), max(tk(ti)), mean(dY(cc)), numel(unique(ci)), strjoin(chans(unique(ci)), ' '));
        end
    end
    CL(run).mask = m; CL(run).stat = F.stat; CL(run).pval = F.pval; CL(run).dY = dY; CL(run).use = use; %#ok<SAGROW>
end

%% C4. The same idea by hand at one channel, Fz, go trials, all 24 (Lesson 3)
x = cell2mat(cellfun(@(g) g(strcmp(chans, 'Fz'), keep)', G(2, :), 'uni', 0));     % time x subjects
thr = tinv(0.975, ns - 2);
tmap = @(lab) (mean(x(:, lab), 2) - mean(x(:, ~lab), 2)) ./ sqrt(((sum(lab)-1)*var(x(:, lab), 0, 2) + (sum(~lab)-1)*var(x(:, ~lab), 0, 2)) / (ns-2) * (1/sum(lab) + 1/sum(~lab)));
[mass0, run0] = c6_clustermass(tmap(yg), thr);
[big, k] = max(abs(mass0)); rng(0); null = zeros(P.naccu, 1);
for i = 1:P.naccu
    lab = false(1, ns); lab(randperm(ns, sum(yg))) = true;
    mp = c6_clustermass(tmap(lab), thr);  if ~isempty(mp), null(i) = max(abs(mp)); end
end
fprintf('[byhand] Fz go: threshold |t| > %.3f; largest cluster %.0f to %.0f ms, mass %.1f; 95th percentile of the null %.1f; p = %.4f\n', ...
    thr, tk(run0(k, 1)), tk(run0(k, 2)), mass0(k), prctile(null, 95), (sum(null >= big) + 1) / (P.naccu + 1));

%% D1. Spectra: individual alpha frequency and aperiodic slope at Oz, cue epochs (Lesson 4)
[STUDY, spec, f] = std_readdata(STUDY, ALLEEG, 'channels', {'Oz'}, 'datatype', 'spec');    % dB
a = f >= P.iaf_band(1) & f <= P.iaf_band(2); fa = f(a); cog = cell(1, 2); slope = cell(1, 2);
fs = f >= P.ap_fit(1) & f <= P.ap_fit(2) & ~(f >= P.ap_skip(1) & f <= P.ap_skip(2));
for g = 1:2
    Pw = 10.^(spec{1, g}(a, :) / 10);
    cog{g} = sum(Pw .* fa(:)) ./ sum(Pw);
    slope{g} = zeros(1, size(spec{1, g}, 2));
    for s = 1:numel(slope{g})
        b = polyfit(log10(f(fs)), spec{1, g}(fs, s)' / 10, 1);  slope{g}(s) = b(1);   % log10 power per decade
    end
end
[~, p, ~, st] = ttest2(cog{1}, cog{2}, 'vartype', 'unequal');
fprintf('[iaf] Oz, cue epochs, centre of gravity %d-%d Hz: Young %.2f Hz (sd %.2f), Older %.2f Hz (sd %.2f); t(%.1f) = %.2f, p = %.2f\n', P.iaf_band, mean(cog{1}), std(cog{1}), mean(cog{2}), std(cog{2}), st.df, st.tstat, p);
[~, p, ~, st] = ttest2(slope{1}, slope{2}, 'vartype', 'unequal');
fprintf('[slope] Oz aperiodic slope: Young %.2f (sd %.2f), Older %.2f (sd %.2f); t(%.1f) = %.2f, p = %.2f\n', mean(slope{1}), std(slope{1}), mean(slope{2}), std(slope{2}), st.df, st.tstat, p);

%% D2. Time-frequency power (ERSP) after the go signal, per person, as in Course 4 (Lesson 4)
nc = numel(P.tf_chans); EA = nan(ns, nc, 2);
for s = 1:ns
    E = pop_loadset('filename', [subs{s} '_epochs.set'], 'filepath', ep, 'verbose', 'off');
    gi = strcmp(c6_epochtype(E), 'go');
    for h = 1:nc
        x = double(squeeze(E.data(strcmp({E.chanlocs.labels}, P.tf_chans{h}), :, gi)));
        [ersp, ~, ~, tms, frq] = newtimef(x, E.pnts, [E.xmin E.xmax]*1000, E.srate, P.tf_cycles, 'freqs', P.tf_freqs, ...
            'nfreqs', P.tf_nfreqs, 'timesout', 200, 'baseline', P.tf_base, 'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off');
        tw = tms >= P.tf_win(1) & tms <= P.tf_win(2);
        EA(s, h, 1) = mean(ersp(frq >= P.alpha(1) & frq <= P.alpha(2), tw), 'all');
        EA(s, h, 2) = mean(ersp(frq >= P.beta(1) & frq <= P.beta(2), tw), 'all');
    end
end
bn = {'alpha', 'beta'}; pp = nan(nc, 2); setname = {'all 24', 'without flagged'};
for set_ = 1:2
    use = true(1, ns); if set_ == 2, use = ~ismember(subs, drop); end
    for h = 1:nc, for b = 1:2
        [~, pp(h, b), ~, st] = ttest2(EA(use & yg, h, b), EA(use & ~yg, h, b), 'vartype', 'unequal');
        fprintf('[ersp] %s: %-2s %-5s %d-%d ms: Young %+.2f dB, Older %+.2f dB; t(%.1f) = %.2f, p = %.4f\n', ...
            setname{set_}, P.tf_chans{h}, bn{b}, P.tf_win, mean(EA(use & yg, h, b)), mean(EA(use & ~yg, h, b)), st.df, st.tstat, pp(h, b));
    end, end
    ps = sort(pp(:)); k = find(ps <= 0.05 * (1:numel(ps))' / numel(ps), 1, 'last'); if isempty(k), k = 0; end
    fprintf('[ersp] %s (%d people): %d of %d tests pass FDR (q = 0.05), %d pass Bonferroni (p < %.4f)\n', setname{set_}, sum(use), k, numel(ps), sum(ps < 0.05/numel(ps)), 0.05/numel(ps));
end

%% E. Save what the figures need
save(fullfile(cd6, 'course6_results.mat'), 'subs', 'grp', 'rt', 'ntr', 'blink', 'drop', 'tt', 'chans', 'chanlocs', ...
    'G', 'erp', 't', 'L', 'CL', 'tk', 'spec', 'f', 'cog', 'slope', 'EA', 'P', '-v7.3');
disp('COURSE 6 DONE');
