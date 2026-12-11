function optimize_parameters 

% exact solution
T = readtable('relaxation_exact.csv');

% default/initial parameters
gam = 87.46837875077440572;
ka = 1856.56675860902078057;
kl = 114.68410642286458767;
cv = 2.44432256770277023;
p = [gam ka kl cv];
e = l2error(p, T) % e = 0.306197999669372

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
params = sprintf("%.17f %.17f %.17f %.17f", p(:))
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