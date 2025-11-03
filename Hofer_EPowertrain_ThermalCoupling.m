%% Hofer Powertrain Project: Battery–Motor–Inverter Thermal Coupling
% Author: Saurabh Patankar
% Date: 27-Oct-2025
% Goal: Simulate thermal interaction in a shared e-powertrain cooling loop

clc; clear; close all;

%% Physical Parameters
T_amb = 298;               % K (ambient temperature)
Cp_cool = 3600;            % J/kg·K (water-glycol)
rho_cool = 1050;           % kg/m³
v_cool = 0.6;              % m/s coolant velocity
D_pipe = 0.012;            % m pipe diameter
A_pipe = pi*(D_pipe/2)^2;  % m² cross-section
N_loops = 1;
m_dot = rho_cool * A_pipe * v_cool * N_loops;   % kg/s

%% Subsystem Parameters
% Battery
m_batt = 40;               % kg
Cp_batt = 900;             % J/kg·K
Q_gen_batt = 500;          % W

% Motor
m_motor = 25;              % kg
Cp_motor = 850;            % J/kg·K
Q_gen_motor = 800;         % W

% Inverter
m_inv = 15;                % kg
Cp_inv = 870;              % J/kg·K
Q_gen_inv = 400;           % W

%% Simulation Settings
t_end = 600; dt = 1;
time = 0:dt:t_end;

% Initial temps
T_batt = T_amb; T_motor = T_amb; T_inv = T_amb;
T_store = zeros(length(time),3); % [Battery, Motor, Inverter]

%% Time Integration
for k = 1:length(time)
    % Sequential coolant heating: Battery -> Inverter -> Motor
    % Inlet temp for first component
    T_in = T_amb;

    % Battery
    Q_cool_batt = m_dot * Cp_cool * (T_batt - T_in);
    dT_batt = (Q_gen_batt - Q_cool_batt) / (m_batt * Cp_batt);
    T_batt = T_batt + dT_batt * dt;
    T_out_batt = T_in + (Q_gen_batt / (m_dot * Cp_cool));

    % Inverter
    Q_cool_inv = m_dot * Cp_cool * (T_inv - T_out_batt);
    dT_inv = (Q_gen_inv - Q_cool_inv) / (m_inv * Cp_inv);
    T_inv = T_inv + dT_inv * dt;
    T_out_inv = T_out_batt + (Q_gen_inv / (m_dot * Cp_cool));

    % Motor
    Q_cool_motor = m_dot * Cp_cool * (T_motor - T_out_inv);
    dT_motor = (Q_gen_motor - Q_cool_motor) / (m_motor * Cp_motor);
    T_motor = T_motor + dT_motor * dt;
    T_out_motor = T_out_inv + (Q_gen_motor / (m_dot * Cp_cool));

    % Store
    T_store(k,:) = [T_batt, T_inv, T_motor];
end

%% Total System Heat
Q_total = Q_gen_batt + Q_gen_inv + Q_gen_motor;

%% Results
figure('Color','w','Position',[100 100 700 400]);
plot(time, T_store(:,1), 'LineWidth',2);
hold on;
plot(time, T_store(:,2), 'LineWidth',2);
plot(time, T_store(:,3), 'LineWidth',2);
xlabel('Time [s]');
ylabel('Temperature [K]');
title('Subsystem Temperature Evolution in Shared Cooling Circuit');
legend('Battery','Inverter','Motor');
grid on;

%% Thermal Balance Plot
figure('Color','w','Position',[100 100 700 400]);
Q_cool_total = m_dot * Cp_cool * (mean(T_store,2) - T_amb);
plot(time, Q_cool_total, 'LineWidth',2);
xlabel('Time [s]');
ylabel('Total Cooling Power [W]');
title('Total System Heat Dissipation vs Time');
grid on;

%% Print Summary
fprintf('\n--- Hofer Powertrain Thermal Coupling Summary ---\n');
fprintf('Total Heat Generation = %.1f W\n', Q_total);
fprintf('Final Battery Temp: %.1f K\n', T_store(end,1));
fprintf('Final Inverter Temp: %.1f K\n', T_store(end,2));
fprintf('Final Motor Temp: %.1f K\n', T_store(end,3));
fprintf('Final System Heat Rejection: %.1f W\n', Q_cool_total(end));

%% Save Final Plot
exportgraphics(gcf,'Hofer_Thermal_Balance.png','Resolution',300);
