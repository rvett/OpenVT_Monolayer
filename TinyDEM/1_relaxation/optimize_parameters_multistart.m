function optimize_parameters_multistart

% exact solution
T = readtable('relaxation_exact.csv');

% default/initial parameters
E = 1791690;
eta = 2432.9;
p0 = [E eta];

close all
plot(T.t, T.w, 'k-', 'LineWidth', 2);
hold on
[t, w] = solve(p0);
plot(t, w, 'r-', 'LineWidth', 2);
box on
xline(1, 'k:')
yline(9, 'k:')
ylim([5 11])
xlabel('Time [T]')
ylabel('Tissue width w_{11} [CD]')
set(gca, 'FontSize', 16)
drawnow

% default/initial parameters
range = logspace(-0.5,0.5,11);
E = E * range;
eta = eta * range;

e = NaN(numel(E)*numel(eta),1);
p = NaN(numel(E)*numel(eta),numel(p0));
opt = optimset('MaxFunEvals', 200);

N = numel(e);
tic
parfor i = 1:N
    [i2,i4] = ind2sub([numel(E),numel(eta)], i);
    p0 = [E(i2), eta(i4)];
    p(i,1:2) = p0;
    e(i) = l2error(p0, T);
    [p(i,1:2), e(i)] = fminsearch(@(p) l2error(p, T), p0, opt);
    %[t, w] = solve(p(i,1:4));
    %plot(t, w);
    %drawnow
end
toc

[e,i] = min(e);
p = p(i,:);
params = sprintf("1e3 %.17f 1 %.17f", p(:))
e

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