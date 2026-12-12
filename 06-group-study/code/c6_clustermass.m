function [mass, runs] = c6_clustermass(t, thr)
% C6_CLUSTERMASS  Clusters in one t series: runs of neighbouring points with |t| > thr
% and the same sign. mass(k) is the sum of t over run k; runs(k, :) its first and last
% index. Used in Course 6, Lesson 3, to show cluster-based permutation by hand.
t = t(:)'; mass = []; runs = zeros(0, 2); k = 1;
while k <= numel(t)
    if abs(t(k)) > thr
        s = sign(t(k)); j = k;
        while j < numel(t) && sign(t(j+1)) == s && abs(t(j+1)) > thr, j = j + 1; end
        mass(end+1) = sum(t(k:j)); runs(end+1, :) = [k j]; %#ok<AGROW>
        k = j + 1;
    else
        k = k + 1;
    end
end
end
