function optimize_parameters

% exact solution
T = readtable('relaxation_exact.csv');

% default/initial parameters
E = 1791690;
eta = 2432.9;
p = [E eta];
e = l2error(p, T)

close all
plot(T.t, T.w, 'k-', 'LineWidth', 2);
hold on
[t, w] = solve(p);
plot(t, w, 'r-', 'LineWidth', 2);
box on
xline(1, 'k:')
yline(9, 'k:')
ylim([5 11])
xlabel('Time [T]')
ylabel('Tissue width w_{11} [CD]')
set(gca, 'FontSize', 16)
drawnow

opt = optimset('Display', 'iter');
tic
[p, e] = fminsearch(@(p) l2error(p, T), p, opt);
params = sprintf("1e3 %.17f 1 %.17f", p(:))
e
toc

[t, w] = solve(p);
plot(t, w, 'b-', 'LineWidth', 2);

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

cmd = sprintf("./tinydem '' initial_11cells.csv '' 1e3 %.17f 1 %.17f", p(:));
[status, cmdout] = system(cmd);

if status == 0
    tw = str2num(cmdout);
else
    tw = NaN(51,2);
end

t = tw(:,1);
w = tw(:,2);

end