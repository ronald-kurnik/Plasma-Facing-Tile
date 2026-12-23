% Plasma-facing tile: radiation from plasma + rear-side cooling
% Steady 2-D conduction
clear; clc; close all;

% Tile geometry
L = 0.05;          % length (poloidal/toroidal) [m]
t = 0.010;         % thickness [m]
nx = 100; ny = 40;
x = linspace(0, L, nx);
y = linspace(0, t, ny);   % y=0 is cooled rear face, y=t is plasma face
[X, Y] = meshgrid(x, y);
dx = x(2)-x(1); dy = y(2)-y(1);

% Material (tungsten or steel-like)
k = 100;           % W/m·K (tungsten is higher; use 15-50 for steel/RAFM)

% Plasma-side radiation
epsilon = 0.4;                     % emissivity of plasma-facing surface
sigma   = 5.670374419e-8;
T_plasma_rad = 800;                % effective radiating temperature seen by wall [K]
% or simply impose a high heat flux instead:
q_plasma = 0.5e6;                  % 0.5 MW/m² (typical first-wall / divertor local load)
use_radiation = false;             % set true to use epsilon*sigma*(T_rad^4 - T^4)

% Rear-side cooling
h_cool = 5000;                     % W/m²·K (water or high-pressure helium)
T_cool = 400;                      % K coolant temperature (or 350-500 K for divertor)

% T_cool = 600;     % K (~327 °C) – more typical for He-cooled divertor
% h_cool = 1500;    % W/m²·K – representative He value

% Initialize
T = T_cool * ones(ny, nx);

for iter = 1:15000
    Tnew = T;
    
    % Interior conduction (Jacobi)
    for j = 2:ny-1
        for i = 2:nx-1
            Tnew(j,i) = 0.25*(T(j,i+1)+T(j,i-1)+T(j+1,i)+T(j-1,i));
        end
    end
    
    % Side walls: insulated
    Tnew(:,1)   = Tnew(:,2);
    Tnew(:,end) = Tnew(:,end-1);
    
    % Rear face (y=0): convective cooling
    % -k dT/dy = h (T - T_cool)   (dy is positive upward)
    Tnew(1,:) = (k/dy * Tnew(2,:) + h_cool * T_cool) / (k/dy + h_cool);
    
    % Plasma face (y=t): radiation or imposed flux
    for i = 1:nx
        if use_radiation
            q_net = epsilon * sigma * (T_plasma_rad^4 - T(end,i)^4);
        else
            q_net = q_plasma;   % fixed high heat flux from plasma
        end
        % k dT/dy = q_net
        Tnew(end,i) = Tnew(end-1,i) + (dy/k) * q_net;
    end
    
    err = max(abs(Tnew(:)-T(:)));
    T = Tnew;
    
    if mod(iter,2000)==0
        fprintf('Iter %5d  max|dT|=%.2e  T_plasma_face=%.1f K\n', ...
                iter, err, max(T(end,:)));
    end
    if err < 1e-6
        fprintf('Converged at iter %d\n', iter);
        break;
    end
end

% Plot
figure;
contourf(X*1000, Y*1000, T, 40, 'LineColor','none');
colorbar; colormap(hot); axis equal tight;
xlabel('x [mm]'); ylabel('thickness y [mm]');
title(sprintf('Plasma-facing tile  T [K]   q=%.2f MW/m², k=%g', q_plasma/1e6, k));
clim([min(T(:)) max(T(:))]);

fprintf('\nPlasma-face max temperature = %.1f K\n', max(T(end,:)));
fprintf('Rear-face temperature       = %.1f K\n', mean(T(1,:)));
fprintf('Through-thickness ΔT        = %.1f K\n', max(T(end,:))-mean(T(1,:)));