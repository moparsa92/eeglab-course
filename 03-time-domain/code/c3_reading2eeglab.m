function EEG = c3_reading2eeglab(matfile)
% C3_READING2EEGLAB  Turn one participant of the Reading finger-tapping data
% (Wairagkar, 2017) into an epoched EEGLAB dataset.
%   The .mat file holds a cell array {21 channels x 3 conditions x 40 trials};
%   each cell is one 6 s trial at 1024 Hz with the tap at sample 3073 in MATLAB counting (t = 0).
%   Channels 1-19 are EEG (reference FCz), 20 and 21 mark right and left taps.
%   Conditions: 1 right tap, 2 rest, 3 left tap.
S = load(matfile); f = fieldnames(S); C = S.(f{1});
labels = {'Fp1' 'Fp2' 'F7' 'F3' 'Fz' 'F4' 'F8' 'T7' 'C3' 'Cz' 'C4' 'T8' 'P7' 'P3' 'Pz' 'P4' 'P8' 'O1' 'O2'};
% T3/T4/T5/T6 in the README are the old names of T7/T8/P7/P8
names = {'tap_right', 'rest', 'tap_left'};
fs = 1024; data = []; ev = struct('type', {}, 'latency', {}, 'epoch', {}); n = 0;
for cond = 1:3
    for tr = 1:size(C, 3)
        if isempty(C{1, cond, tr}), continue; end        % participant 2 has 35 trials
        x = cell2mat(C(:, cond, tr)')';                   % 21 x 6144
        n = n + 1; data(:, :, n) = double(x(1:19, :));   %#ok<AGROW>
        ev(n).type = names{cond}; ev(n).latency = (n - 1) * size(x, 2) + 3073; ev(n).epoch = n;
    end
end
EEG = pop_importdata('dataformat', 'array', 'data', data, 'srate', fs, 'xmin', -3, 'nbchan', 19);
for k = 1:19, EEG.chanlocs(k).labels = labels{k}; end
EEG.event = ev; EEG = eeg_checkset(EEG, 'eventconsistency');
EEG = pop_chanedit(EEG, 'lookup', fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc'));
% the recording reference FCz is not in the file: add it back as a channel of zeros
% while re-referencing to the average, so FCz gets its true average-referenced signal
tpl = readlocs(fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc'));
fcz = tpl(strcmpi({tpl.labels}, 'FCz')); fcz.type = 'EEG';
fcz = convertlocs(fcz, 'cart2all');
fcz = rmfield(fcz, setdiff(fieldnames(fcz), fieldnames(EEG.chanlocs)));
for fn = setdiff(fieldnames(EEG.chanlocs), fieldnames(fcz))', fcz.(fn{1}) = []; end
EEG.data(end + 1, :, :) = 0;                       % FCz relative to itself is zero
EEG.chanlocs(end + 1) = orderfields(fcz, EEG.chanlocs(1)); EEG.nbchan = EEG.nbchan + 1;
EEG = eeg_checkset(EEG);
EEG = pop_reref(EEG, []);                           % average of 20 channels, FCz included
[~, nm] = fileparts(matfile); EEG.setname = nm; EEG = eeg_checkset(EEG);
end
