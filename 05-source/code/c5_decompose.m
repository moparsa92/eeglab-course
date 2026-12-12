function [A, info] = c5_decompose(A, P)
% C5_DECOMPOSE  The Course 3 cleaning up to ICA and ICLabel, keeping every component.
%   [EEG, info] = c5_decompose(EEG, P) takes continuous data with channel types set
%   ('EEG' and 'EOG') and returns average-referenced continuous data with an ICA
%   decomposition and ICLabel classes for ALL components. Nothing is removed and bad
%   channels are not interpolated, so the components can be localized with DIPFIT.
%   P.srate, P.hp_analysis, P.hp_ica, P.srate_ica as in c3_preprocess.
% Every step is explained in Course 2; the differences from c3_preprocess are explained
% in Course 5, Lesson 2.

if ~isempty(P.srate) && A.srate ~= P.srate
    A = pop_resample(A, P.srate);                                 % step 3
end
I = pop_eegfiltnew(A, 'locutoff', P.hp_ica);                      % step 4, ICA copy
A = pop_eegfiltnew(A, 'locutoff', P.hp_analysis);                 % step 4, analysis copy
zcfg = struct('plotResults', 0);
A = clean_data_with_zapline_plus_eeglab_wrapper(A, zcfg);         % step 5
I = clean_data_with_zapline_plus_eeglab_wrapper(I, zcfg);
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
C = A.etc.ic_classification.ICLabel.classifications;
info = struct('bad', {bad}, 'rank', r, 'classes', {A.etc.ic_classification.ICLabel.classes}, 'prob', C);
