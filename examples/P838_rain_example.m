%% ITU-R P.838 降雨衰减模型示例脚本
% 
% 详细说明：
%   本脚本演示如何使用P838_rain_attenuation函数计算降雨引起的无线电波衰减。
%   包括以下示例：
%   1. 基本用法：计算特定条件下的衰减
%   2. 衰减随降雨率的变化
%   3. 衰减随频率的变化
%   4. 不同极化方式的比较
%   5. 二维衰减图（频率和降雨率）
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

clear; close all; clc;

%% 示例 1: 基本用法
fprintf('========================================\n');
fprintf('示例 1: 基本用法\n');
fprintf('========================================\n\n');

% 定义参数
frequency = 12;           % 频率 (GHz) - Ku波段典型频率
polarization = 'H';       % 水平极化
rain_rate = 50;          % 降雨率 (mm/h) - 强降雨
path_length = 10;        % 路径长度 (km)

% 计算衰减
[gamma_R, A, k, alpha] = P838_rain_attenuation(frequency, polarization, rain_rate, path_length);

% 显示结果
fprintf('输入参数：\n');
fprintf('  频率: %.1f GHz\n', frequency);
fprintf('  极化方式: %s (水平极化)\n', polarization);
fprintf('  降雨率: %.1f mm/h\n', rain_rate);
fprintf('  路径长度: %.1f km\n\n', path_length);

fprintf('计算结果：\n');
fprintf('  系数 k: %.6f\n', k);
fprintf('  指数 α: %.4f\n', alpha);
fprintf('  特定衰减 γ_R: %.4f dB/km\n', gamma_R);
fprintf('  路径总衰减 A: %.4f dB\n\n', A);

%% 示例 2: 衰减随降雨率的变化曲线
fprintf('========================================\n');
fprintf('示例 2: 衰减随降雨率的变化\n');
fprintf('========================================\n\n');

% 定义降雨率范围
R = 1:1:150;  % 1 到 150 mm/h

% 计算不同频率下的衰减
freq_list = [12, 20, 30, 40];  % GHz
colors = {'b', 'r', 'g', 'm'};
legends = cell(size(freq_list));

figure('Name', '衰减随降雨率的变化', 'Position', [100, 100, 800, 600]);
hold on; grid on;

for i = 1:length(freq_list)
    gamma = P838_rain_attenuation(freq_list(i), 'H', R, 1);
    plot(R, gamma, colors{i}, 'LineWidth', 2);
    legends{i} = sprintf('%d GHz', freq_list(i));
end

xlabel('降雨率 R (mm/h)', 'FontSize', 12);
ylabel('特定衰减 γ_R (dB/km)', 'FontSize', 12);
title('ITU-R P.838: 降雨特定衰减随降雨率的变化（水平极化）', 'FontSize', 14);
legend(legends, 'Location', 'northwest', 'FontSize', 11);
set(gca, 'FontSize', 11);
xlim([0, 150]);

fprintf('图表已生成：衰减随降雨率的变化\n\n');

%% 示例 3: 衰减随频率的变化曲线
fprintf('========================================\n');
fprintf('示例 3: 衰减随频率的变化\n');
fprintf('========================================\n\n');

% 定义频率范围（对数刻度）
f = logspace(0, 2.5, 100);  % 1 到 ~316 GHz

% 计算不同降雨率下的衰减
R_list = [5, 10, 25, 50, 100];  % mm/h
colors2 = {'b', 'g', 'r', 'c', 'm'};
legends2 = cell(size(R_list));

figure('Name', '衰减随频率的变化', 'Position', [150, 150, 800, 600]);
hold on; grid on;

for i = 1:length(R_list)
    gamma = P838_rain_attenuation(f, 'H', R_list(i), 1);
    semilogx(f, gamma, colors2{i}, 'LineWidth', 2);
    legends2{i} = sprintf('%d mm/h', R_list(i));
end

xlabel('频率 f (GHz)', 'FontSize', 12);
ylabel('特定衰减 γ_R (dB/km)', 'FontSize', 12);
title('ITU-R P.838: 降雨特定衰减随频率的变化（水平极化）', 'FontSize', 14);
legend(legends2, 'Location', 'northwest', 'FontSize', 11);
set(gca, 'FontSize', 11);
xlim([1, 300]);

fprintf('图表已生成：衰减随频率的变化\n\n');

%% 示例 4: 不同极化方式的比较
fprintf('========================================\n');
fprintf('示例 4: 不同极化方式的比较\n');
fprintf('========================================\n\n');

% 定义参数
f_compare = 20;  % GHz
R_compare = 1:1:100;  % mm/h

% 计算不同极化方式的衰减
gamma_H = P838_rain_attenuation(f_compare, 'H', R_compare, 1);
gamma_V = P838_rain_attenuation(f_compare, 'V', R_compare, 1);
gamma_C = P838_rain_attenuation(f_compare, 'C', R_compare, 1);

% 计算几个倾斜角度
gamma_30 = P838_rain_attenuation(f_compare, 30, R_compare, 1);
gamma_60 = P838_rain_attenuation(f_compare, 60, R_compare, 1);

figure('Name', '不同极化方式的比较', 'Position', [200, 200, 800, 600]);
hold on; grid on;

plot(R_compare, gamma_H, 'b-', 'LineWidth', 2);
plot(R_compare, gamma_V, 'r-', 'LineWidth', 2);
plot(R_compare, gamma_C, 'g--', 'LineWidth', 2);
plot(R_compare, gamma_30, 'm:', 'LineWidth', 2);
plot(R_compare, gamma_60, 'c:', 'LineWidth', 2);

xlabel('降雨率 R (mm/h)', 'FontSize', 12);
ylabel('特定衰减 γ_R (dB/km)', 'FontSize', 12);
title(sprintf('ITU-R P.838: 不同极化方式的衰减比较 (%d GHz)', f_compare), 'FontSize', 14);
legend('水平极化 (H)', '垂直极化 (V)', '圆极化 (C)', ...
       '30° 倾斜', '60° 倾斜', ...
       'Location', 'northwest', 'FontSize', 11);
set(gca, 'FontSize', 11);

fprintf('图表已生成：不同极化方式的比较\n\n');

%% 示例 5: 二维衰减图（频率和降雨率）
fprintf('========================================\n');
fprintf('示例 5: 二维衰减图（频率和降雨率）\n');
fprintf('========================================\n\n');

% 创建频率和降雨率的网格
f_2d = logspace(0, 2, 50);      % 1 到 100 GHz
R_2d = linspace(1, 100, 50);    % 1 到 100 mm/h
[F_grid, R_grid] = meshgrid(f_2d, R_2d);

% 计算衰减矩阵
gamma_grid = P838_rain_attenuation(F_grid, 'H', R_grid, 1);

% 绘制等高线图
figure('Name', '二维衰减图', 'Position', [250, 250, 900, 600]);

% 子图1：填充等高线图
subplot(1, 2, 1);
contourf(F_grid, R_grid, gamma_grid, 20, 'LineStyle', 'none');
colorbar;
xlabel('频率 (GHz)', 'FontSize', 11);
ylabel('降雨率 (mm/h)', 'FontSize', 11);
title('特定衰减 (dB/km) - 填充等高线', 'FontSize', 12);
set(gca, 'XScale', 'log');
set(gca, 'FontSize', 10);

% 子图2：等高线图
subplot(1, 2, 2);
contour(F_grid, R_grid, gamma_grid, [0.5, 1, 2, 5, 10, 20, 30, 40], 'ShowText', 'on');
colorbar;
xlabel('频率 (GHz)', 'FontSize', 11);
ylabel('降雨率 (mm/h)', 'FontSize', 11);
title('特定衰减 (dB/km) - 等高线', 'FontSize', 12);
set(gca, 'XScale', 'log');
set(gca, 'FontSize', 10);
grid on;

fprintf('图表已生成：二维衰减图\n\n');

%% 示例 6: 实际链路预算计算
fprintf('========================================\n');
fprintf('示例 6: 实际链路预算计算\n');
fprintf('========================================\n\n');

% 卫星通信链路参数
sat_freq = 12.5;          % GHz - Ku波段下行链路
sat_pol = 'V';            % 垂直极化
sat_path_length = 5;      % km - 有效雨胞路径长度

% 不同降雨率对应的时间百分比和衰减
rain_rates_scenario = [5, 10, 25, 50, 100];  % mm/h
time_percentages = [1.0, 0.5, 0.1, 0.01, 0.001];  % % - 超过该降雨率的时间百分比

fprintf('卫星链路降雨衰减分析：\n');
fprintf('频率: %.1f GHz, 极化: %s, 有效路径长度: %.1f km\n\n', ...
        sat_freq, sat_pol, sat_path_length);
fprintf('降雨率 (mm/h) | 时间%% | 特定衰减 (dB/km) | 总衰减 (dB)\n');
fprintf('----------------------------------------------------------\n');

for i = 1:length(rain_rates_scenario)
    [gamma_R_sat, A_sat] = P838_rain_attenuation(sat_freq, sat_pol, ...
                                                  rain_rates_scenario(i), sat_path_length);
    fprintf('%12.1f | %6.3f | %14.4f | %12.2f\n', ...
            rain_rates_scenario(i), time_percentages(i), gamma_R_sat, A_sat);
end

fprintf('\n注：时间百分比是示例值，实际值应根据ITU-R P.837和当地气象数据确定\n\n');

%% 示例 7: k和α系数随频率的变化
fprintf('========================================\n');
fprintf('示例 7: k和α系数随频率的变化\n');
fprintf('========================================\n\n');

% 频率范围
f_coef = logspace(0, 2.5, 100);  % 1 到 ~316 GHz

% 计算系数（使用单位降雨率以便提取系数）
[~, ~, k_H, alpha_H] = P838_rain_attenuation(f_coef, 'H', 1, 1);
[~, ~, k_V, alpha_V] = P838_rain_attenuation(f_coef, 'V', 1, 1);

% 绘制k系数
figure('Name', 'k和α系数', 'Position', [300, 300, 1000, 500]);

subplot(1, 2, 1);
loglog(f_coef, k_H, 'b-', 'LineWidth', 2); hold on;
loglog(f_coef, k_V, 'r-', 'LineWidth', 2);
xlabel('频率 (GHz)', 'FontSize', 11);
ylabel('系数 k', 'FontSize', 11);
title('系数 k 随频率的变化', 'FontSize', 12);
legend('水平极化', '垂直极化', 'Location', 'northwest', 'FontSize', 10);
grid on;
set(gca, 'FontSize', 10);

% 绘制α系数
subplot(1, 2, 2);
semilogx(f_coef, alpha_H, 'b-', 'LineWidth', 2); hold on;
semilogx(f_coef, alpha_V, 'r-', 'LineWidth', 2);
xlabel('频率 (GHz)', 'FontSize', 11);
ylabel('指数 α', 'FontSize', 11);
title('指数 α 随频率的变化', 'FontSize', 12);
legend('水平极化', '垂直极化', 'Location', 'best', 'FontSize', 10);
grid on;
set(gca, 'FontSize', 10);

fprintf('图表已生成：k和α系数随频率的变化\n\n');

%% 示例 8: 路径衰减分析
fprintf('========================================\n');
fprintf('示例 8: 路径衰减分析\n');
fprintf('========================================\n\n');

% 参数设置
f_path = 20;             % GHz
R_path = 25;             % mm/h
L_range = 1:0.5:30;      % km - 路径长度范围

% 计算不同路径长度的总衰减
gamma_R_path = P838_rain_attenuation(f_path, 'H', R_path, 1);
A_path = gamma_R_path * L_range;

% 绘图
figure('Name', '路径衰减分析', 'Position', [350, 350, 800, 600]);
plot(L_range, A_path, 'b-', 'LineWidth', 2);
grid on;
xlabel('路径长度 (km)', 'FontSize', 12);
ylabel('总衰减 (dB)', 'FontSize', 12);
title(sprintf('路径总衰减分析 (f=%.0f GHz, R=%.0f mm/h, 水平极化)', ...
              f_path, R_path), 'FontSize', 14);
set(gca, 'FontSize', 11);

% 标注特定点
hold on;
L_points = [5, 10, 20];
for i = 1:length(L_points)
    idx = find(L_range == L_points(i), 1);
    if ~isempty(idx)
        plot(L_points(i), A_path(idx), 'ro', 'MarkerSize', 10, 'LineWidth', 2);
        text(L_points(i), A_path(idx), sprintf('  %.1f dB', A_path(idx)), ...
             'FontSize', 10, 'VerticalAlignment', 'bottom');
    end
end

fprintf('特定衰减: %.4f dB/km\n', gamma_R_path);
fprintf('路径长度对应的总衰减：\n');
for i = 1:length(L_points)
    fprintf('  %d km: %.2f dB\n', L_points(i), gamma_R_path * L_points(i));
end
fprintf('\n');

fprintf('图表已生成：路径衰减分析\n\n');

%% 总结
fprintf('========================================\n');
fprintf('示例脚本执行完成\n');
fprintf('========================================\n\n');

fprintf('本脚本演示了ITU-R P.838降雨衰减模型的多种应用场景：\n');
fprintf('1. 基本计算\n');
fprintf('2. 衰减随降雨率变化的分析\n');
fprintf('3. 衰减随频率变化的分析\n');
fprintf('4. 不同极化方式的比较\n');
fprintf('5. 二维参数空间的可视化\n');
fprintf('6. 实际链路预算应用\n');
fprintf('7. k和α系数的频率依赖性\n');
fprintf('8. 路径长度影响分析\n\n');

fprintf('使用建议：\n');
fprintf('- 根据具体应用场景选择合适的频率和极化方式\n');
fprintf('- 降雨率数据应来自ITU-R P.837或当地气象统计\n');
fprintf('- 对于地对空链路，需要考虑有效路径长度修正（参考ITU-R P.618）\n');
fprintf('- 本模型适用于1-1000 GHz频率范围\n\n');
