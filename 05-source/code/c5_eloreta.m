function T = c5_eloreta(L, lambda, nit)
% C5_ELORETA  eLORETA inverse operator (Pascual-Marqui 2007, 2011) for a free-orientation lead field.
%   T = c5_eloreta(L, lambda, nit)
%   L       channels x 3 x points lead field, average referenced
%   lambda  regularization as a fraction of trace(K)/channels (0.05 is FieldTrip's default)
%   nit     number of weight iterations (50 is plenty here)
%   T       (3*points) x channels: j = T * v gives the current at every point, ordered
%           x, y, z of point 1, then point 2, and so on.
% The weights W_i (3 x 3 per point) are found by iterating
%   K   = sum_i L_i W_i^-1 L_i'                      (channels x channels)
%   W_i = ( L_i' (K + a I)^+ L_i )^(1/2),   a = lambda * trace(K) / channels
% which makes the solution localize a single source without error when there is no noise.
% Written to follow FieldTrip's mkfilt_eloreta; see Course 5, Lesson 4.
[m, ~, n] = size(L);
W = repmat(eye(3), 1, 1, n);
for it = 1:nit
    Wi = pageinv(W);
    K  = reshape(pagemtimes(L, Wi), m, []) * reshape(L, m, [])';
    Ki = pinv(K + lambda * trace(K) / m * eye(m));
    M  = pagemtimes(pagemtimes(L, 'transpose', Ki, 'none'), L);    % L_i' Ki L_i, 3 x 3 x n
    for i = 1:n
        [V, D] = eig((M(:, :, i) + M(:, :, i)') / 2);
        W(:, :, i) = V * diag(sqrt(max(diag(D), 1e-30))) * V';
    end
end
Wi = pageinv(W);
K  = reshape(pagemtimes(L, Wi), m, []) * reshape(L, m, [])';
Ki = pinv(K + lambda * trace(K) / m * eye(m));
R  = pagemtimes(pagemtimes(Wi, 'none', L, 'transpose'), Ki);   % W_i^-1 L_i' Ki, 3 x channels x points
T  = reshape(permute(R, [1 3 2]), 3*n, m);                     % rows: x, y, z of point 1, point 2, ...
end
