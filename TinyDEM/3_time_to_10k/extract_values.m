clear all
close all

warning('off', 'curvefit:fit:noStartPoint')

Tbeta  = readtable('time_to_10k_beta.csv');
Tgamma = readtable('time_to_10k_gamma.csv');
Tbeta.t = Tbeta.t / 5;
Tgamma.t = Tgamma.t / 5;

Nfits = 1e2;
tbase = 13.57;
tmult = [1.1 2 5 10 20 40];
t = tbase * tmult % t = 14.927, 27.14, 67.85, 135.7, 271.4, 542.8

figure
loglog(1-Tbeta.beta, Tbeta.t, 'k.')
hold on

best_rmse = inf;
for i = 1:Nfits
    [f,gof] = fit(log10(1-Tbeta.beta), log10(Tbeta.t), 'rat44');
    if gof.rmse < best_rmse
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

% f = 
%      General model Rat44:
%      f(x) = (p1*x^4 + p2*x^3 + p3*x^2 + p4*x + p5) /
%                (x^4 + q1*x^3 + q2*x^2 + q3*x + q4)
%      Coefficients (with 95% confidence bounds):
%        p1 =       436.6  (-1.725e+04, 1.812e+04)
%        p2 =        2309  (-9.086e+04, 9.548e+04)
%        p3 =        2532  (-9.725e+04, 1.023e+05)
%        p4 =        3730  (-1.406e+05, 1.481e+05)
%        p5 =   2.259e+04  (-8.87e+05, 9.322e+05)
%        q1 =        -593  (-2.524e+04, 2.406e+04)
%        q2 =       -2566  (-1.098e+05, 1.046e+05)
%        q3 =        3092  (-1.156e+05, 1.218e+05)
%        q4 =   1.979e+04  (-7.772e+05, 8.168e+05)
% beta = 0.596060520152635 0.951651014008294 0.995419575986603 0.99938775723527 0.999807200196434 0.999916421992386

figure
loglog(1-Tgamma.gamma, Tgamma.t, 'k.')
hold on

best_rmse = inf;
for i = 1:Nfits
    [f,gof] = fit(log10(1-Tgamma.gamma), log10(Tgamma.t), 'rat44');
    if gof.rmse < best_rmse
        best_rmse = gof.rmse;
        best_f = f;
    end
end
f = best_f
x = logspace(-2,0,501).';
plot(x, 10.^(f(log10(x))), 'LineWidth', 2)
xlabel('1-\gamma')
ylabel('Time to 10k cells (5T)')

gamma = pchip(10.^(f(log10(x))), 1-x, t)
plot(1-gamma, t, 'b*')

% f = 
%      General model Rat44:
%      f(x) = (p1*x^4 + p2*x^3 + p3*x^2 + p4*x + p5) /
%                (x^4 + q1*x^3 + q2*x^2 + q3*x + q4)
%      Coefficients (with 95% confidence bounds):
%        p1 =   1.425e+05  (-9.869e+08, 9.872e+08)
%        p2 =   2.629e+05  (-1.821e+09, 1.822e+09)
%        p3 =   -1.97e+05  (-1.365e+09, 1.365e+09)
%        p4 =  -5.079e+05  (-3.52e+09, 3.519e+09)
%        p5 =      -216.4  (-1.499e+06, 1.499e+06)
%        q1 =  -1.402e+05  (-9.713e+08, 9.711e+08)
%        q2 =  -4.599e+05  (-3.187e+09, 3.186e+09)
%        q3 =   -4.14e+05  (-2.869e+09, 2.868e+09)
%        q4 =      -188.1  (-1.303e+06, 1.303e+06)
% gamma = 0.000947846974069807 0.420151537293425 0.8156367537543 0.928493313855872 0.961702117630276 0.973201568899112