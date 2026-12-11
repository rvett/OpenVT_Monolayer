function optimize_parameters_multistart

% exact solution
T = readtable('relaxation_exact.csv');

% default/initial parameters
gam = 87.46837875077440572;
ka = 1856.56675860902078057;
kl = 114.68410642286458767;
cv = 2.44432256770277023;
p0 = [gam, ka, kl, cv];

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
range = logspace(-0.3,0.3,5);
gam = gam * range;
ka = ka * range;
kl = kl * range;
cv = cv * range;

e = NaN(numel(gam)*numel(ka)*numel(kl)*numel(cv),1);
p = NaN(numel(gam)*numel(ka)*numel(kl)*numel(cv),numel(p0));
opt = optimset('MaxFunEvals', 200);

N = numel(e);
tic
parfor i = 1:N
    i
    [i1,i2,i3,i4] = ind2sub([numel(gam),numel(ka),numel(kl),numel(cv)], i);
    p0 = [gam(i1), ka(i2), kl(i3), cv(i4)];
    p(i,1:4) = p0;
    e(i) = l2error(p0, T);
    [p(i,1:4), e(i)] = fminsearch(@(p) l2error(p, T), p0, opt);
    %[t, w] = solve(p(i,1:4));
    %plot(t, w);
    %drawnow
end
toc

[e,i] = min(e);
p = p(i,:);
params = sprintf("%.17f %.17f %.17f %.17f", p(:))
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