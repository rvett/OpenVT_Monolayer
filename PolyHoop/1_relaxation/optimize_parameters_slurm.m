function optimize_parameters_slurm(p0)

T = readtable('relaxation_exact.csv');

opt = optimset('Display', 'off');
[p, e] = fminsearch(@(p) l2error(p, T), p0, opt);
fprintf("%.17f %.17f %.17f %.17f %.17f\n", e, p(:))

end


function err = l2error(p, T)

[t, w] = solve(p);

if any(isnan(w)) || any(isinf(w))
    err = nan;
else
    w = pchip(t, w, T.t);
    err = norm(w - T.w)^2 + 1e3 * (w(11) - 9)^2;
end

end


function [t, w] = solve(p)

cmd = sprintf("./polyhoop_11cells ensemble_11cells.off '' %.17f %.17f %.17f %.17f", p(:));
[status, cmdout] = system(cmd);

if status == 0
    tw = str2num(cmdout);
else
    tw = NaN(51,2);
end

t = tw(:,1);
w = tw(:,2);

end