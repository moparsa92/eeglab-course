function [area, dist] = c5_dipole_area(pos)
% C5_DIPOLE_AREA  Desikan-Killiany area of the cortex point closest to each dipole.
%   [area, dist] = c5_dipole_area(pos) takes dipole positions in MNI coordinates (mm),
%   one per row, and returns the atlas label of the nearest vertex of EEGLAB's Colin27
%   cortex mesh (5003 vertices) and the distance to it in mm.
%   It does what eeg_compatlas is meant to do. In EEGLAB 2026.1.0 (DIPFIT 5.x),
%   eeg_compatlas uses the electrode transform stored in EEG.dipfit.coord_transform
%   instead of the head model's own transform when that field is set, so its labels are
%   wrong for datasets coregistered with a transform. See Course 5, Lesson 2.
p  = fileparts(which('eeglab'));
hm = load(fullfile(p, 'functions', 'supportfiles', 'head_modelColin27_5003_Standard-10-5-Cap339.mat'));
T  = traditionaldipfit([0 -26.6046230000 -46 0.1234625600 0 -1.5707963000 1000 1000 1000]);  % mesh -> MNI (mm)
v  = [hm.cortex.vertices ones(size(hm.cortex.vertices, 1), 1)] * T';  v = v(:, 1:3);
n  = size(pos, 1);  area = cell(n, 1);  dist = nan(n, 1);
for i = 1:n
    if any(isnan(pos(i, :))), area{i} = ''; continue; end
    [dist(i), k] = min(sqrt(sum((v - pos(i, :)).^2, 2)));
    a = hm.atlas.colorTable(k);
    if a > 0, area{i} = hm.atlas.label{a}; else, area{i} = 'no area'; end
end
end
