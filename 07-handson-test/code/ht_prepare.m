function [A, info] = ht_prepare(sub, rawdir, P)
% HT_PREPARE  Download (if needed), import and clean run 1 of one ds003061 participant.
%   [EEG, info] = ht_prepare('sub-001', rawdir, P) reads
%   rawdir\<sub>\eeg\<sub>_task-P300_run-1_eeg.set (downloading it from OpenNeuro if it
%   is not there), keeps the 64 scalp channels, looks up template positions, measures the
%   50 Hz line noise, and cleans the data with c3_preprocess (Course 2 pipeline).
%   P is the c3_preprocess settings struct.
d = fullfile(rawdir, sub, 'eeg');  if ~isfolder(d), mkdir(d); end
f = sprintf('%s_task-P300_run-1_eeg.set', sub);
if ~isfile(fullfile(d, f))
    websave(fullfile(d, f), sprintf('https://s3.amazonaws.com/openneuro.org/ds003061/%s/eeg/%s', sub, f));
end
E = pop_loadset('filename', f, 'filepath', d);
info.nbchan_raw = E.nbchan; info.srate = E.srate; info.dur = E.pnts / E.srate;
E = pop_select(E, 'channel', find(strcmp({E.chanlocs.type}, 'EEG')));      % 64 scalp channels
elc = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');
E = pop_chanedit(E, 'lookup', elc);
% line noise before cleaning: power at 50 Hz relative to 46-48 and 52-54 Hz, median over channels
T = pop_reref(pop_eegfiltnew(E, 'locutoff', 1), []);
[pw, fq] = pwelch(double(T.data'), hamming(4*T.srate), 2*T.srate, 4*T.srate, T.srate);
side = (fq >= 46 & fq <= 48) | (fq >= 52 & fq <= 54);
info.line_db = median(10*log10(pw(fq == 50, :) ./ mean(pw(side, :), 1)));
clear T pw
[A, ci] = c3_preprocess(E, P);
info.bad = ci.bad; info.rank = ci.rank; info.ics_removed = ci.ics_removed;
C = A.etc.ica_full.iclabel;   % all components; EEGLAB keeps only the classes of the kept ones
info.eye_max = max(C(:, 3)); info.n_eye = sum(C(:, 3) >= P.ic_thresh); info.n_muscle = sum(C(:, 2) >= P.ic_thresh);
info.n_brain = sum(C(:, 1) >= 0.5);
A.subject = sub;
end
