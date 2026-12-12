function [A, info] = c3_preprocess(A, P)
% C3_PREPROCESS  The Course 2 pipeline, steps 3 to 13, as one function.
%   [EEG, info] = c3_preprocess(EEG, P) takes continuous data with channel types set
%   ('EEG' and 'EOG') and returns clean, average-referenced continuous data.
%   P.srate       resample to this rate (Hz), [] to keep
%   P.hp_analysis high-pass for the data we keep (Hz)
%   P.hp_ica      high-pass for the copy ICA learns from (Hz)
%   P.ic_thresh   ICLabel probability for Eye or Muscle components to be removed
%   P.srate_ica   sampling rate of the ICA copy (Hz), [] to keep
% Every step is explained in Course 2.

if ~isempty(P.srate) && A.srate ~= P.srate
    A = pop_resample(A, P.srate);                                 % step 3
end
I = pop_eegfiltnew(A, 'locutoff', P.hp_ica);                      % step 4, ICA copy
A = pop_eegfiltnew(A, 'locutoff', P.hp_analysis);                 % step 4, analysis copy
zcfg = struct('plotResults', 0);
A = clean_data_with_zapline_plus_eeglab_wrapper(A, zcfg);         % step 5
I = clean_data_with_zapline_plus_eeglab_wrapper(I, zcfg);
fulllocs = A.chanlocs;
eogl = {A.chanlocs(strcmp({A.chanlocs.type}, 'EOG')).labels};
% detect bad channels on a temporary average-referenced copy: channels next to the
% recording reference (here Cz and CPz) look flat and uncorrelated otherwise
T = pop_reref(I, [], 'exclude', find(strcmp({I.chanlocs.type}, 'EOG')));
rng('default'); rng(0);
tmp = pop_clean_rawdata(T, 'FlatlineCriterion', 5, 'ChannelCriterion', 0.8, ...
      'LineNoiseCriterion', 4, 'Highpass', 'off', 'BurstCriterion', 'off', ...
      'WindowCriterion', 'off', 'BurstRejection', 'off', 'Distance', 'Euclidian', ...
      'Channels_ignore', eogl);                                   % step 6
bad = setdiff({T.chanlocs.labels}, {tmp.chanlocs.labels}, 'stable'); clear T tmp
if ~isempty(bad)
    A = pop_select(A, 'rmchannel', bad);
    I = pop_select(I, 'rmchannel', bad);
end
eog = find(strcmp({A.chanlocs.type}, 'EOG'));
A = pop_reref(A, [], 'exclude', eog);                             % step 7
I = pop_reref(I, [], 'exclude', eog);
if ~isempty(P.srate_ica) && I.srate > P.srate_ica
    I = pop_resample(I, P.srate_ica);   % ICA ignores time order; fewer samples, same weights
end
eegi = find(strcmp({I.chanlocs.type}, 'EEG'));   % ICA on scalp channels only
r = rank(double(I.data(eegi, :)'));
fprintf('ICA input: %d channels, rank %d, %d samples (%.0f per weight)\n', I.nbchan, r, I.pnts, I.pnts / r^2);
tic;
I = pop_runica(I, 'icatype', 'picard', 'maxiter', 500, 'mode', 'standard', 'pca', r, 'chanind', eegi);  % step 8
fprintf('ICA (Picard, Infomax) took %.0f s\n', toc);
A.icaweights  = I.icaweights;                                     % step 10
A.icasphere   = I.icasphere;
A.icawinv     = I.icawinv;
A.icachansind = I.icachansind;
A.icaact = []; A = eeg_checkset(A, 'ica');
A = pop_iclabel(A, 'default');                                    % step 9
A = pop_icflag(A, [NaN NaN; P.ic_thresh 1; P.ic_thresh 1; NaN NaN; NaN NaN; NaN NaN; NaN NaN]);
rej = find(A.reject.gcompreject);
C = A.etc.ic_classification.ICLabel.classifications; [~, o] = sort(C(:, 3), 'descend');
fprintf('ICLabel, highest Eye probabilities: '); fprintf('IC%d %.2f  ', [o(1:5)'; C(o(1:5), 3)']); fprintf('\n');
if isfield(P, 'icfig') && ~isempty(P.icfig)
    f = figure('Position', [20 20 1500 900]); cl = A.etc.ic_classification.ICLabel.classes;
    for c = 1:min(24, size(A.icawinv, 2))
        subplot(4, 6, c); topoplot(A.icawinv(:, c), A.chanlocs(A.icachansind), 'electrodes', 'off');
        [p, w] = max(C(c, :)); title(sprintf('IC%d %s %.2f', c, cl{w}, p), 'FontSize', 8);
    end
    exportgraphics(f, P.icfig); close(f);
end
cls = A.etc.ic_classification.ICLabel.classifications(rej, :);
% keep a copy of the full decomposition: the re-reference in step 13 uses interpolated
% channels that ICA never saw, so EEGLAB drops the ICA fields there (hands-on test, Part 5)
A.etc.ica_full = struct('weights', A.icaweights, 'sphere', A.icasphere, 'winv', A.icawinv, ...
    'chanlabels', {{A.chanlocs(A.icachansind).labels}}, 'removed', rej(:)', ...
    'iclabel', A.etc.ic_classification.ICLabel.classifications);
A = pop_subcomp(A, rej, 0);                                       % step 11
A = pop_interp(A, fulllocs, 'spherical');                         % step 12
eog = find(strcmp({A.chanlocs.type}, 'EOG'));
A = pop_reref(A, [], 'exclude', eog);                             % step 13
info = struct('bad', {bad}, 'rank', r, 'ics_removed', rej(:)', 'ic_eye', cls(:, 3)', 'ic_muscle', cls(:, 2)');
end
