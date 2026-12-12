% COURSE1_LOAD_CREATE_VISUALIZE  Every step of Course 1 as one script.
%
% Run it section by section (Ctrl+Enter on each %% block) the first time, so you can look
% at every figure. Tested with EEGLAB 2026.1.0 and MATLAB R2023b.
%
% Needs the Biosig and bva-io plugins (Lesson 1) and an internet connection for the
% PhysioNet file. Everything it writes goes into a folder called "data" next to this file.

%% 0. Start EEGLAB and set up folders
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
here = fileparts(mfilename('fullpath'));
out  = fullfile(here, 'data'); if ~isfolder(out), mkdir(out); end
sd   = fullfile(fileparts(which('eeglab')), 'sample_data');
td   = fullfile(sd, 'test_data');
elc  = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');

%% Lesson 2. Load the tutorial dataset and look inside
EEG = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0); eeglab redraw
fprintf('\n[L2] %d channels, %d samples, %g Hz, %.1f s, %d events\n', ...
        EEG.nbchan, EEG.pnts, EEG.srate, EEG.pnts/EEG.srate, numel(EEG.event));
types = {EEG.event.type};
fprintf('[L2] square: %d, rt: %d\n', sum(strcmp(types, 'square')), sum(strcmp(types, 'rt')));
fprintf('[L2] first event: %s at sample %.3f = %.4f s\n', EEG.event(1).type, ...
        EEG.event(1).latency, (EEG.event(1).latency - 1) / EEG.srate);

%% Lesson 3a. EDF+ from PhysioNet
edf = fullfile(out, 'S001R04.edf');
if ~isfile(edf)
    websave(edf, 'https://physionet.org/files/eegmmidb/1.0.0/S001/S001R04.edf');
end
E = pop_biosig(edf);
for k = 1:E.nbchan
    E.chanlocs(k).labels = strrep(E.chanlocs(k).labels, '.', '');    % 'C3..' -> 'C3'
end
E = pop_chanedit(E, 'lookup', elc);
E.setname = 'PhysioNet S001R04 (EDF+)';
ty = cellfun(@num2str, {E.event.type}, 'uni', 0); u = unique(ty);
fprintf('\n[L3] EDF: %d channels, %g Hz, %.2f s, %d events (%s)\n', E.nbchan, E.srate, ...
        E.xmax, numel(E.event), strjoin(cellfun(@(x) sprintf('%s x%d', x, sum(strcmp(ty, x))), u, 'uni', 0), ', '));
missing = cellfun(@isempty, {E.chanlocs.X});
fprintf('[L3] EDF channels without a position after lookup: %d %s\n', sum(missing), strjoin({E.chanlocs(missing).labels}, ' '));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, E, 0); eeglab redraw
pop_eegplot(EEG, 1, 1, 1);

%% Lesson 3b. BrainVision
B = pop_loadbv(td, 'testbva.vhdr');
B.setname = 'BrainVision test file';
fprintf('\n[L3] BrainVision: %d channels, %g Hz, %.2f s, %d events, types: %s\n', B.nbchan, ...
        B.srate, B.xmax, numel(B.event), strjoin(strcat('''', unique({B.event.type}), ''''), ' '));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, B, 0); eeglab redraw

%% Lesson 3c. BIDS (builds a STUDY in its own folder)
% If other datasets are loaded, EEGLAB may warn that the study is not compatible with the
% datasets in memory. Click Ok: the STUDY is saved in bidsout either way.
bidsout = fullfile(out, 'bids_test_study');
[STUDY, ALLB] = pop_importbids(fullfile(td, 'BIDS_test'), 'outputdir', bidsout);
fprintf('\n[L3] BIDS: %d datasets in the STUDY, saved in %s\n', numel(ALLB), bidsout);
clear ALLB STUDY

%% Lesson 4. Create a dataset from scratch
S = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
eegdata = double(S.data);
save(fullfile(out, 'my_recording.mat'), 'eegdata');
fid = fopen(fullfile(out, 'my_events.txt'), 'w');
fprintf(fid, 'latency\ttype\tposition\n');
for k = 1:numel(S.event)
    fprintf(fid, '%.4f\t%s\t%d\n', (S.event(k).latency - 1) / S.srate, S.event(k).type, S.event(k).position);
end
fclose(fid);
copyfile(fullfile(sd, 'eeglab_chan32.locs'), fullfile(out, 'my_channels.locs'));

EEG = pop_importdata('dataformat', 'matlab', 'data', fullfile(out, 'my_recording.mat'), ...
                     'setname', 'my recording', 'srate', 128, 'nbchan', 0, 'xmin', 0);
EEG = pop_importevent(EEG, 'event', fullfile(out, 'my_events.txt'), ...
                      'fields', {'latency', 'type', 'position'}, 'skipline', 1, 'timeunit', 1);
EEG = pop_chanedit(EEG, 'load', {fullfile(out, 'my_channels.locs'), 'filetype', 'autodetect'});
EEG = pop_chanedit(EEG, 'settype', {'2 6', 'EOG'}, 'settype', {'1 3:5 7:32', 'EEG'});
EEG = pop_saveset(EEG, 'filename', 'my_recording.set', 'filepath', out);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0); eeglab redraw
fprintf('\n[L4] same data: %d, events: %d, largest latency difference: %.4f samples, types: %s\n', ...
        isequal(single(EEG.data), single(S.data)), numel(EEG.event), ...
        max(abs([EEG.event.latency] - [S.event.latency])), strjoin(unique({EEG.chanlocs.type}), ' '));

%% Lesson 5. Continuous data
EEG = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0); eeglab redraw
pop_eegplot(EEG, 1, 1, 1);
figure; topoplot([], EEG.chanlocs, 'style', 'blank', 'electrodes', 'labelpoint', 'chaninfo', EEG.chaninfo);
figure; plotchans3d([[EEG.chanlocs.X]' [EEG.chanlocs.Y]' [EEG.chanlocs.Z]'], {EEG.chanlocs.labels});
figure;
[spec, freqs] = pop_spectopo(EEG, 1, [0 EEG.xmax*1000], 'EEG', 'percent', 100, ...
                             'freq', [6 10 22], 'freqrange', [1 50], 'electrodes', 'on');
[~, i10] = min(abs(freqs - 10)); [~, best] = max(spec(:, i10));
fprintf('\n[L5] most 10 Hz power at %s\n', EEG.chanlocs(best).labels);
pz = find(strcmpi({EEG.chanlocs.labels}, 'Pz'));
pop_prop(EEG, 1, pz, NaN, {'freqrange', [2 50]});

%% Lesson 6. Epochs and ERPs (not cleaned, on purpose)
EEG = pop_epoch(EEG, {'square'}, [-1 2], 'newname', 'square epochs (not cleaned)', 'epochinfo', 'yes');
EEG = pop_rmbase(EEG, [-200 0]);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0); eeglab redraw
fprintf('\n[L6] data size %s, %.3f to %.3f s, %d events\n', mat2str(size(EEG.data)), EEG.xmin, EEG.xmax, numel(EEG.event));
figure; pop_plottopo(EEG, 1:EEG.nbchan, 'square epochs (not cleaned)', 0, 'ydir', 1);
figure; pop_timtopo(EEG, [-200 800], [100 170 380], 'ERP with scalp maps at 100, 170 and 380 ms');
pop_topoplot(EEG, 1, 0:100:700, 'ERP map series', [2 4], 0, 'electrodes', 'on');
erp = mean(EEG.data(pz, :, :), 3);
win = EEG.times > 250 & EEG.times < 700; t = EEG.times(win);
[amp, i] = max(erp(win));
fprintf('[L6] Pz peak %.1f uV at %.0f ms\n', amp, t(i));

%% Lesson 7. ERP image and time-frequency
figure;
pop_erpimage(EEG, 1, pz, [], 'Pz', 10, 1, {'rt'}, [], 'latency', ...
             'yerplabel', '\muV', 'erp', 'on', 'cbar', 'on', 'topo', {pz EEG.chanlocs EEG.chaninfo});
rts = [];
for k = 1:EEG.trials
    ev = EEG.epoch(k).eventtype; lt = EEG.epoch(k).eventlatency;
    if ~iscell(ev), ev = {ev}; lt = {lt}; end
    j = find(strcmp(ev, 'rt') & cellfun(@(x) x > 0, lt), 1);
    if ~isempty(j), rts(end+1) = lt{j}; end %#ok<AGROW>
end
fprintf('\n[L7] %d epochs with a response, median RT %.0f ms (%.0f to %.0f)\n', numel(rts), median(rts), min(rts), max(rts));
figure;
pop_newtimef(EEG, 1, pz, [EEG.xmin EEG.xmax]*1000, [3 0.8], ...
             'topovec', pz, 'elocs', EEG.chanlocs, 'chaninfo', EEG.chaninfo, ...
             'caption', 'Pz', 'baseline', [-500 0], 'freqs', [3 50], 'plotphase', 'off', 'padratio', 1);

%% Lesson 8. History
% Menu actions are written to EEG.history and ALLCOM. Functions called from a script are
% not, so for a scripted analysis the script itself is the record.
disp(EEG.history)
eegh          % the commands of this session that came from the menus
