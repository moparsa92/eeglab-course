function tl = c6_epochtype(E)
% C6_EPOCHTYPE  The type of the event at time 0 of every epoch.
%   tl = c6_epochtype(EEG) returns a cell array with one event type per epoch, e.g.
%   'cue' or 'go'. An epoch can contain other events too (a press, the next cue); only
%   the one it was cut around, at latency 0, is returned.
tl = cell(1, E.trials);
for k = 1:E.trials
    et = E.epoch(k).eventtype; el = E.epoch(k).eventlatency;
    if ~iscell(et), et = {et}; el = {el}; end
    tl{k} = et{find(abs(cell2mat(el)) < 1e-6, 1)};
end
end
