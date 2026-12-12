function [A, info] = c6_prepare(sub, rawdir, P)
% C6_PREPARE  Download (if needed), import and clean one ds003690 participant, simple RT task.
%   [EEG, info] = c6_prepare('sub-AB4', rawdir, P) reads both simpleRT runs of one
%   participant from rawdir\<sub>\eeg (downloading them from OpenNeuro if they are not
%   there), names the events, looks up template channel positions, merges the runs and
%   cleans them with c3_preprocess (Course 2 pipeline: filters, Zapline-plus, bad
%   channels, average reference, ICA, ICLabel, removal of eye and muscle components,
%   interpolation). P is the c3_preprocess settings struct.
d = fullfile(rawdir, sub, 'eeg');  if ~isfolder(d), mkdir(d); end
elc = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');
codes = {1, 'cue'; 2, 'go'; 5, 'press'; 3, 'slow_feedback'; 9, 'task_start'; 10, 'task_end'};
R = cell(1, 2);
for run = 1:2
    f = sprintf('%s_task-simpleRT_run-%d_eeg.set', sub, run);
    if ~isfile(fullfile(d, f))
        websave(fullfile(d, f), sprintf('https://s3.amazonaws.com/openneuro.org/ds003690/%s/eeg/%s', sub, f));
    end
    E = pop_loadset('filename', f, 'filepath', d);
    x = intersect({E.chanlocs.labels}, {'EKG', 'R-Dia-X-(mm)', 'R-Dia-Y-(mm)'});
    if ~isempty(x), E = pop_select(E, 'rmchannel', x); end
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
[A, info] = c3_preprocess(raw, P);
A.subject = sub;
end
