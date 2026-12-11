clear all
close all

warning('off', 'curvefit:fit:noStartPoint')

Tbeta  = readtable('time_to_10k_beta.csv');
Tgamma = readtable('time_to_10k_gamma.csv');
Tbeta.t = Tbeta.t / 5;
Tgamma.t = Tgamma.t / 5;

Nfits = 1e4;
tbase = 13.57;
tmult = [1.1 2 5 10 20 40];
t = tbase * tmult % t = 14.927, 27.14, 67.85, 135.7, 271.4, 542.8

figure
loglog(1-Tbeta.beta, Tbeta.t, 'k.')
hold on

best_rmse = inf;
for i = 1:Nfits
    [f,gof] = fit(log10(1-Tbeta.beta), log10(Tbeta.t), 'rat44');
    poles = roots([1 f.q1 f.q2 f.q3 f.q4]);
    poles_in_range = poles(real(poles) >= -5 & real(poles) <= 0 & imag(poles) == 0);
    has_pole = ~isempty(poles_in_range);
    if ~has_pole && gof.rmse < best_rmse
        best_rmse = gof.rmse;
        best_f = f;
    end
end
f = best_f
x = logspace(-5,0,501).';
plot(x, 10.^(f(log10(x))), 'LineWidth', 2)
xlabel('1-\beta')
ylabel('Time to 10k cells (5T)')

beta = pchip(10.^(f(log10(x))), 1-x, t)
plot(1-beta, t, 'b*')
ylim([1e1 1e3])

% f = 
%      General model Rat44:
%      f(x) = (p1*x^4 + p2*x^3 + p3*x^2 + p4*x + p5) /
%                (x^4 + q1*x^3 + q2*x^2 + q3*x + q4)
%      Coefficients (with 95% confidence bounds):
%        p1 =         382  (-4.593e+04, 4.669e+04)
%        p2 =        1227  (-1.462e+05, 1.487e+05)
%        p3 =        2569  (-3.045e+05, 3.096e+05)
%        p4 =        8992  (-1.075e+06, 1.093e+06)
%        p5 =   1.304e+04  (-1.565e+06, 1.591e+06)
%        q1 =        -516  (-6.453e+04, 6.35e+04)
%        q2 =      -32.71  (-8386, 8320)
%        q3 =        7175  (-8.567e+05, 8.71e+05)
%        q4 =    1.14e+04  (-1.369e+06, 1.392e+06)
% beta = 0.803394742988582 0.982424143594635 0.998136647273339 0.999604780589803 0.999907406179486 0.999974717727891

figure
loglog(1-Tgamma.gamma, Tgamma.t, 'k.')
hold on

idx = 1-Tgamma.gamma < 0.046 | 1-Tgamma.gamma > 0.057;
best_rmse = inf;
for i = 1:Nfits
    [f,gof] = fit(log10(1-Tgamma.gamma(idx)), log10(Tgamma.t(idx)), 'rat44');
    poles = roots([1 f.q1 f.q2 f.q3 f.q4]);
    poles_in_range = poles(real(poles) >= log10(0.0387) & real(poles) <= 0 & imag(poles) == 0);
    has_pole = ~isempty(poles_in_range);
    if ~has_pole && gof.rmse < best_rmse
        best_rmse = gof.rmse;
        best_f = f;
    end
end
f = best_f
x = logspace(-2,0,501).';
plot(x, 10.^(f(log10(x))), 'LineWidth', 2)
xlabel('1-\gamma')
ylabel('Time to 10k cells (5T)')

x = x(x>0.038);
gamma = pchip(10.^(f(log10(x))), 1-x, t)
plot(1-gamma, t, 'b*')
ylim([1e1 1e3])

% f = 
%      General model Rat44:
%      f(x) = (p1*x^4 + p2*x^3 + p3*x^2 + p4*x + p5) /
%                (x^4 + q1*x^3 + q2*x^2 + q3*x + q4)
%      Coefficients (with 95% confidence bounds):
%        p1 =       2.551  (2.451, 2.651)
%        p2 =       6.004  (5.922, 6.086)
%        p3 =       1.353  (0.8939, 1.813)
%        p4 =      -2.868  (-3.326, -2.41)
%        p5 =     0.01299  (0.004274, 0.02171)
%        q1 =       1.816  (1.656, 1.977)
%        q2 =     -0.9629  (-1.418, -0.5079)
%        q3 =      -2.157  (-2.476, -1.839)
%        q4 =     0.01135  (0.003858, 0.01884)
% gamma = 0.00191846132443498 0.218915264912574 0.778933645401347 0.937227659310151 0.956342587880559 0.959996193418131