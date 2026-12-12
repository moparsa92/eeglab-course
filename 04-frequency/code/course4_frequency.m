% COURSE4_FREQUENCY  Every analysis of Course 4 (frequency and time-frequency) as one script.
%
% Part A uses OpenNeuro ds003690, participant sub-AB10, cleaned as in Course 3:
% Welch power spectra, the 1/f slope, wavelet ERSP and ITC around the target, and the
% split into evoked and induced power.
% Part B uses the Reading finger-tapping data (14 participants): mu and beta ERD/ERS
% around self-paced finger taps, tested across people.
%
% Tested with EEGLAB 2026.1.0 and MATLAB R2023b. Needs c3_preprocess.m and
% c3_reading2eeglab.m (same folder). The t-tests use ttest from the Statistics and
% Machine Learning Toolbox; pwelch is in the Signal Processing Toolbox.
% Every number the lessons quote is printed with a tag such as [psd] or [erd].

%% 0. Setup
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
dataroot = 'D:\eeg-courses-data';                      % change to your data folder
d1  = fullfile(dataroot, 'ds003690', 'sub-AB10', 'eeg');
d2  = fullfile(dataroot, 'reading_finger_tapping');
out = fullfile(dataroot, 'derivatives');  if ~isfolder(out), mkdir(out); end
elc = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');

% every choice in one place
P = struct();
P.welch_win  = 2;           % s, Welch segment length (0.5 Hz resolution)
P.psd_freqs  = [1 45];      % Hz, plotted range
P.tf_epoch   = [-1.2 1.5];  % s, target epochs: longer than the output, for the wavelet edges
P.tf_reject  = 150;         % uV, epochs beyond +/- this on EEG channels are removed
P.tf_freqs   = [4 40];      % Hz
P.tf_nfreqs  = 37;          % one row per Hz
P.tf_cycles  = [3 0.8];     % 3 cycles at 4 Hz rising linearly to 6 at 40 Hz
P.tf_base    = [-700 -200]; % ms, ERSP baseline (divisive, in dB)
P.rd_srate   = 256;         % Hz, Reading data resampled for speed
P.rd_ref     = [-2500 -1500]; % ms, ERD reference interval
P.mu         = [8 12];      % Hz
P.beta       = [15 30];     % Hz
% Course 3 cleaning settings, used only if the cleaned file is not there yet
C3 = struct('srate', 250, 'hp_analysis', 0.05, 'hp_ica', 1, 'srate_ica', 125, 'ic_thresh', 0.6);

%% A1. The cleaned continuous data from Course 3 (made here if missing)
cf = 'sub-AB10_task-simpleRT_clean.set';
if ~isfile(fullfile(out, cf))
    if ~exist('picard', 'file'), plugin_askinstall('picard', 'picard', true); end
    if ~exist('clean_data_with_zapline_plus_eeglab_wrapper', 'file')
        plugin_askinstall('zapline-plus', 'clean_data_with_zapline_plus', true);
    end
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
    A = c3_preprocess(raw, C3);  clear raw
    pop_saveset(A, 'filename', cf, 'filepath', out);
    fprintf('[clean] made %s\n', cf);
end
A   = pop_loadset('filename', cf, 'filepath', out);
eeg = find(strcmp({A.chanlocs.type}, 'EEG'));
fprintf('[data] %d EEG channels, %.0f Hz, %.1f min\n', numel(eeg), A.srate, A.xmax / 60);

%% A2. Power spectra (Lesson 1)
AE  = pop_select(A, 'channel', eeg);
lab = {AE.chanlocs.labels};  ci = @(l) find(strcmp(lab, l));
X   = double(AE.data);  fs = AE.srate;
b   = round([AE.event(strcmp({AE.event.type}, 'boundary')).latency]);
keep = true(1, size(X, 2));
for k = b, keep(max(1, k - fs):min(end, k + fs)) = false; end     % 1 s around the run boundary
nw = P.welch_win * fs;
[Pxx, f] = pwelch(X(:, keep)', hann(nw), nw / 2, nw, fs);         % Hann, 50 % overlap
Pxx = Pxx';  clear X
fprintf('[psd] %.0f s used, resolution %.2f Hz\n', sum(keep) / fs, f(2) - f(1));
a = f >= 7 & f <= 13;  fa = f(a);  hf = f >= 25 & f <= 45;
for l = {'Oz', 'O1', 'Pz', 'Cz', 'C3', 'C4', 'AF4'}
    p = Pxx(ci(l{1}), :);  [pk, k] = max(p(a));
    fprintf('[psd] %-3s alpha peak %4.1f Hz, %.2f uV^2/Hz (%+.1f dB); 25-45 Hz %+.1f dB\n', ...
            l{1}, fa(k), pk, 10*log10(pk), 10*log10(mean(p(hf))));
end
alpha = mean(Pxx(:, f >= 8 & f <= 12), 2);  [~, s] = sort(alpha, 'descend');
fprintf('[psd] strongest 8-12 Hz: %s\n', strjoin(lab(s(1:6)), ' '));
fprintf('[psd] median over channels 25-45 Hz: %+.1f dB\n', median(10*log10(mean(Pxx(:, hf), 2))));
g = f >= 2 & f <= 40 & ~(f >= 7 & f <= 14);
pp = polyfit(log10(f(g)), log10(Pxx(ci('Pz'), g))', 1);
fprintf('[psd] Pz log-log slope 2-40 Hz (7-14 Hz left out): %.2f; alpha %.1f dB above the fit\n', ...
        pp(1), 10*log10(Pxx(ci('Pz'), f == 10) / 10^polyval(pp, 1)));
figure; pop_spectopo(AE, 1, [0 AE.xmax*1000], 'EEG', 'freq', [6 10 20], ...
                     'freqrange', P.psd_freqs, 'electrodes', 'off');
clear AE

%% A3. Target epochs for time-frequency (Lesson 2, step 4)
T = pop_epoch(A, {'go'}, P.tf_epoch);
T = pop_rmbase(T, []);                                            % whole-epoch mean
T = pop_eegthresh(T, 1, eeg, -P.tf_reject, P.tf_reject, T.xmin, T.xmax, 0, 1);
fprintf('[tf] target epochs kept: %d\n', T.trials);
clear A

%% A4. ERSP, ITC, and evoked vs induced (Lessons 2 and 3)
opt = {'freqs', P.tf_freqs, 'nfreqs', P.tf_nfreqs, 'timesout', 200, 'baseline', P.tf_base, ...
       'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off'};
for l = {'Cz', 'FCz', 'Pz', 'C3', 'C4', 'Oz'}
    x  = double(squeeze(T.data(strcmp({T.chanlocs.labels}, l{1}), :, :)));   % time x trials
    [ersp, itc, ~, tms, frq] = newtimef(x, T.pnts, [T.xmin T.xmax]*1000, T.srate, P.tf_cycles, opt{:});
    erspi = newtimef(x - mean(x, 2), T.pnts, [T.xmin T.xmax]*1000, T.srate, P.tf_cycles, opt{:});
    itc = abs(itc);
    th = frq >= 4 & frq <= 7;  al = frq >= 8 & frq <= 12;  be = frq >= 15 & frq <= 25;
    w1 = tms >= 100 & tms <= 300;  w2 = tms >= 300 & tms <= 600;  w3 = tms >= 600 & tms <= 1000;
    fprintf('[tf] %-3s theta 100-300: %+.2f dB (induced %+.2f), ITC %.2f | alpha 300-600: %+.2f (induced %+.2f), 600-1000: %+.2f | beta 300-600: %+.2f dB\n', ...
        l{1}, mean(ersp(th, w1), 'all'), mean(erspi(th, w1), 'all'), mean(itc(th, w1), 'all'), ...
        mean(ersp(al, w2), 'all'), mean(erspi(al, w2), 'all'), mean(ersp(al, w3), 'all'), mean(ersp(be, w2), 'all'));
    wi = tms > 0 & tms < 500;  sub = itc(:, wi);  tw = tms(wi);
    [m, k] = max(sub(:));  [fi, ti] = ind2sub(size(sub), k);
    fprintf('[itc] %-3s max %.2f at %.0f Hz, %.0f ms\n', l{1}, m, frq(fi), tw(ti));
end
fprintf('[tf] output %.0f to %.0f ms; ITC chance %.2f, Rayleigh p<0.01 threshold %.2f\n', ...
        tms(1), tms(end), sqrt(pi / (4 * T.trials)), sqrt(-log(0.01) / T.trials));
cz = find(strcmp({T.chanlocs.labels}, 'Cz'));
figure; pop_newtimef(T, 1, cz, [T.xmin T.xmax]*1000, P.tf_cycles, 'freqs', P.tf_freqs, 'nfreqs', P.tf_nfreqs, ...
    'baseline', P.tf_base, 'topovec', cz, 'elocs', T.chanlocs, 'chaninfo', T.chaninfo, ...
    'caption', 'Cz, target', 'plotphase', 'off', 'padratio', 1);
clear T

%% B1. Reading finger-tapping data: band power per person (Lesson 4)
dd = fullfile(d2, 'data', 'EEG_finger_tapping_data');             % download: Course 3, Lesson 4
if ~isfolder(dd), unzip(fullfile(d2, 'EEG_finger_tapping_data.zip'), fullfile(d2, 'data')); end
cn = {'tap_right', 'rest', 'tap_left'};  chs = {'C3', 'Cz', 'C4'};  nP = 14;
for p = 1:nP
    E = c3_reading2eeglab(fullfile(dd, sprintf('Participant%d.mat', p)));
    E = pop_resample(E, P.rd_srate);
    for c = 1:3
        ix = find(strcmp({E.epoch.eventtype}, cn{c}));
        for h = 1:3
            x = double(squeeze(E.data(strcmp({E.chanlocs.labels}, chs{h}), :, ix)));
            [Pw, ~, ~, tr, fq] = newtimef(x, E.pnts, [E.xmin E.xmax]*1000, E.srate, P.tf_cycles, ...
                'freqs', P.tf_freqs, 'nfreqs', P.tf_nfreqs, 'timesout', 300, 'baseline', NaN, 'scale', 'abs', ...
                'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off');
            if p == 1 && c == 1 && h == 1, POW = nan(numel(fq), numel(tr), 3, 3, nP); end
            POW(:, :, h, c, p) = Pw;                              % absolute power, no baseline
        end
    end
    fprintf('[rd] P%d done\n', p);
end
clear E
fprintf('[rd] output %.0f to %.0f ms\n', tr(1), tr(end));

%% B2. ERD % and tests across people (Lesson 4, step 3)
ref = tr >= P.rd_ref(1) & tr <= P.rd_ref(2);
bands = {'mu', fq >= P.mu(1) & fq <= P.mu(2); 'beta', fq >= P.beta(1) & fq <= P.beta(2)};
erd = @(bd, h, c, w) squeeze(100 * (mean(POW(bd, w, h, c, :), [1 2]) ./ mean(POW(bd, ref, h, c, :), [1 2]) - 1));
for k = 1:2
    for win = {[-1500 -500], [-500 500], [1000 2500]}
        w = tr >= win{1}(1) & tr <= win{1}(2);
        for c = [1 3 2]
            for h = [1 3]
                e = erd(bands{k, 2}, h, c, w);  [~, pv, ~, st] = ttest(e);
                fprintf('[erd] %-4s %5d..%5d ms %-9s %s %+5.1f%% (SE %4.1f) t(13) %+5.2f p %.3f, %2d/14 negative\n', ...
                    bands{k, 1}, win{1}, cn{c}, chs{h}, mean(e), std(e) / sqrt(nP), st.tstat, pv, sum(e < 0));
            end
        end
    end
end

%% B3. Lateralization and the choice of reference (Lesson 4, step 4)
w = tr >= -500 & tr <= 500;
for k = 1:2
    bd = bands{k, 2};
    d = ((erd(bd, 1, 1, w) - erd(bd, 3, 1, w)) + (erd(bd, 3, 3, w) - erd(bd, 1, 3, w))) / 2;   % contra - ipsi
    [~, pv, ~, st] = ttest(d);
    fprintf('[lat] %-4s contra - ipsi, -500..500 ms: %+.1f%% (SE %.1f), t(13) %+.2f, p %.2f\n', ...
            bands{k, 1}, mean(d), std(d) / sqrt(nP), st.tstat, pv);
end
for k = 1:2
    bd = bands{k, 2};
    restP = squeeze(mean(POW(bd, :, :, 2, :), [1 2]));            % channel x person: whole rest trials
    for win = {P.rd_ref, [-500 500]}
        w = tr >= win{1}(1) & tr <= win{1}(2);
        v = [];
        for h = [1 3], for c = [1 3]
            v(end+1) = mean(100 * (squeeze(mean(POW(bd, w, h, c, :), [1 2])) ./ restP(h, :)' - 1)); %#ok<SAGROW>
        end, end
        fprintf('[ref] %-4s against rest trials, %5d..%5d ms: C3 right %+.1f, C3 left %+.1f, C4 right %+.1f, C4 left %+.1f %%\n', ...
                bands{k, 1}, win{1}, v);
    end
end
save(fullfile(out, 'c4_reading_power.mat'), 'POW', 'tr', 'fq', 'chs', 'cn', '-v7');
disp('[done] course 4');
