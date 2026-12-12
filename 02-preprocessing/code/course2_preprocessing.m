% COURSE2_PREPROCESSING  The 17-step preprocessing pipeline of Course 2, as one script.
%
% Run it section by section the first time. Tested with EEGLAB 2026.1.0 and MATLAB R2023b.
% Plugins: firfilt, clean_rawdata, ICLabel (included with EEGLAB) and Zapline-plus
% (install it from File > Manage EEGLAB extensions, or with the line below).
% Output goes to a folder called "derivatives" next to this file.

%% 0. Setup
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
if ~exist('clean_data_with_zapline_plus_eeglab_wrapper', 'file')
    plugin_askinstall('zapline-plus', 'clean_data_with_zapline_plus', true);
end
here = fileparts(mfilename('fullpath'));
out  = fullfile(here, 'derivatives'); if ~isfolder(out), mkdir(out); end
sd   = fullfile(fileparts(which('eeglab')), 'sample_data');

% every choice made in this pipeline, in one place
P = struct();
P.hp_analysis = 0.1;          % Hz, high-pass for the data we analyse
P.hp_ica      = 1;            % Hz, high-pass for the copy ICA learns from
P.flat_s      = 5;            % s, a channel flat for longer than this is bad
P.hf_noise_sd = 4;            % high-frequency noise criterion (std)
P.min_corr    = 0.8;          % minimum correlation with neighbouring channels
P.ic_thresh   = 0.9;          % ICLabel probability to remove an Eye or Muscle IC
P.epoch_event = {'square'};
P.epoch_win   = [-1 2];       % s
P.baseline    = [-200 0];     % ms
P.reject_uv   = 100;          % µV, epochs beyond +/- this are removed

%% Step 1. Inspect the raw data
raw = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
pop_eegplot(raw, 1, 1, 1);
figure; pop_spectopo(raw, 1, [0 raw.xmax*1000], 'EEG', 'percent', 100, 'freq', [10 60], ...
                     'freqrange', [1 64], 'electrodes', 'off');

%% Step 2. Check events and channels
raw = pop_chanedit(raw, 'settype', {'2 6', 'EOG'}, 'settype', {'1 3:5 7:32', 'EEG'});
types = {raw.event.type}; u = unique(types);
for k = 1:numel(u), fprintf('[2] event %-7s %d\n', u{k}, sum(strcmp(types, u{k}))); end
fprintf('[2] EOG channels: %s\n', strjoin({raw.chanlocs(strcmp({raw.chanlocs.type}, 'EOG')).labels}, ' '));
fprintf('[2] channels without a position: %d\n', sum(cellfun(@isempty, {raw.chanlocs.X})));

%% Step 3. Resample if needed
% This recording is already at 128 Hz, so we keep it. For data recorded at 500 Hz or
% more, an ERP analysis rarely needs more than 250 Hz:
%   raw = pop_resample(raw, 250);
fprintf('[3] sampling rate %g Hz, kept\n', raw.srate);

%% Step 4. High-pass filter: two copies
[A, ~, bA] = pop_eegfiltnew(raw, 'locutoff', P.hp_analysis);   % for analysis
[I, ~, bI] = pop_eegfiltnew(raw, 'locutoff', P.hp_ica);        % for ICA only
fprintf('[4] filter orders: %d (%.1f s) and %d (%.1f s)\n', numel(bA)-1, (numel(bA)-1)/raw.srate, numel(bI)-1, (numel(bI)-1)/raw.srate);

%% Step 5. Remove line noise (Zapline-plus finds the frequency by itself)
zcfg = struct('plotResults', 0);
A = clean_data_with_zapline_plus_eeglab_wrapper(A, zcfg);
I = clean_data_with_zapline_plus_eeglab_wrapper(I, zcfg);
eegc = strcmp({A.chanlocs.type}, 'EEG');
[p0, f] = pwelch(double(raw.data(eegc, :))', 512, 256, 512, raw.srate);
p1      = pwelch(double(A.data(eegc, :))', 512, 256, 512, raw.srate);
i60 = abs(f - 60) < 0.2;
fprintf('[5] 60 Hz power, mean of EEG channels: %.1f dB before, %.1f dB after\n', ...
        10*log10(mean(p0(i60, :))), 10*log10(mean(p1(i60, :))));

%% Step 6. Find bad channels on the 1 Hz copy (eye channels left out)
fulllocs = A.chanlocs;                       % kept for interpolation in step 12
rng(0);
tmp = pop_clean_rawdata(I, 'FlatlineCriterion', P.flat_s, 'ChannelCriterion', P.min_corr, ...
      'LineNoiseCriterion', P.hf_noise_sd, 'Highpass', 'off', 'BurstCriterion', 'off', ...
      'WindowCriterion', 'off', 'BurstRejection', 'off', 'Distance', 'Euclidian', ...
      'Channels_ignore', {'EOG1', 'EOG2'});
bad = setdiff({I.chanlocs.labels}, {tmp.chanlocs.labels}, 'stable');
fprintf('[6] bad channels: %s\n', strjoin([bad {'(none)'}], ' '));
if ~isempty(bad)
    A = pop_select(A, 'rmchannel', bad);
    I = pop_select(I, 'rmchannel', bad);
end

%% Step 7. Average reference (scalp channels only)
eog = find(strcmp({A.chanlocs.type}, 'EOG'));
A = pop_reref(A, [], 'exclude', eog);
I = pop_reref(I, [], 'exclude', eog);
r = rank(double(I.data'));
fprintf('[7] %d channels, data rank %d\n', I.nbchan, r);

%% Step 8. ICA on the 1 Hz copy
% runica sets its own random seed, but results can still differ a little between runs
I = pop_runica(I, 'icatype', 'runica', 'extended', 1, 'pca', r);
fprintf('[8] %d components\n', size(I.icaweights, 1));

%% Step 9 + 10. Copy the ICA solution to the 0.1 Hz data and label it
A.icaweights  = I.icaweights;
A.icasphere   = I.icasphere;
A.icawinv     = I.icawinv;
A.icachansind = I.icachansind;
A.icaact = [];
A = eeg_checkset(A, 'ica');
A = pop_iclabel(A, 'default');
cls = A.etc.ic_classification.ICLabel.classifications;   % columns: Brain Muscle Eye Heart LineNoise ChannelNoise Other
A = pop_icflag(A, [NaN NaN; P.ic_thresh 1; P.ic_thresh 1; NaN NaN; NaN NaN; NaN NaN; NaN NaN]);
rej = find(A.reject.gcompreject);
for k = rej(:)'
    fprintf('[9] IC%d: eye %.1f%%, muscle %.1f%%\n', k, 100*cls(k, 3), 100*cls(k, 2));
end
pop_selectcomps(A, 1:20);            % look at them before you trust the labels

%% Step 11. Remove the artifact components
A = pop_subcomp(A, rej, 0);
fprintf('[11] removed ICs %s, data rank now %d\n', mat2str(rej(:)'), rank(double(A.data')));

%% Step 12 + 13. Interpolate bad channels, then average reference again
A = pop_interp(A, fulllocs, 'spherical');
eog = find(strcmp({A.chanlocs.type}, 'EOG'));
A = pop_reref(A, [], 'exclude', eog);
fprintf('[13] %d channels, same order as the raw data: %d\n', A.nbchan, isequal({A.chanlocs.labels}, {fulllocs.labels}));

%% Step 14-16. Epochs, baseline, rejection
E = pop_epoch(A, P.epoch_event, P.epoch_win, 'newname', 'square epochs (clean)', 'epochinfo', 'yes');
E = pop_rmbase(E, P.baseline);
n0 = E.trials;
E = pop_eegthresh(E, 1, 1:E.nbchan, -P.reject_uv, P.reject_uv, E.xmin, E.xmax, 0, 1);
fprintf('[16] %d of %d epochs kept\n', E.trials, n0);

%% Step 17. Save and write the processing report
pop_saveset(E, 'filename', 'sub-sample_task-attention_clean-epo.set', 'filepath', out);
report = table({'sample'}, {strjoin(bad, ' ')}, r, {mat2str(rej(:)')}, E.trials, n0, ...
    'VariableNames', {'subject', 'bad_channels', 'ica_rank', 'ics_removed', 'epochs_kept', 'epochs_total'});
writetable(report, fullfile(out, 'processing_report.csv'));
disp(report)
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, E, 0); eeglab redraw

%% Check. Raw versus clean ERP at Pz
pz = find(strcmp({E.chanlocs.labels}, 'Pz'));
win = E.times > 250 & E.times < 700; t = E.times(win);
U = pop_rmbase(pop_epoch(raw, P.epoch_event, P.epoch_win), P.baseline);
R = pop_rmbase(pop_epoch(pop_reref(raw, [], 'exclude', [2 6]), P.epoch_event, P.epoch_win), P.baseline);
for c = {U, 'raw'; R, 'raw + average reference only'; E, 'clean'}'
    erp = mean(c{1}.data(pz, :, :), 3); [a, i] = max(erp(win));
    fprintf('[check] Pz peak, %-28s %5.1f uV at %3.0f ms\n', c{2}, a, t(i));
end
figure; pop_timtopo(E, [-200 800], NaN, 'Clean ERP');
