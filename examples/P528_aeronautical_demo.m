%% ITU-R P.528 航空传播模型演示脚本
%
% 脚本说明：
%   演示 ITU-R P.528 航空传播模型的使用方法和典型应用场景。
%   包括 ADS-B 监视、VHF 通信、不同飞行剖面的路径损耗分析，
%   以及频率、高度、距离等参数对传播特性的影响。
%
% 使用方法：
%   直接运行整个脚本或使用分段运行查看不同演示场景
%
% 依赖：
%   需要 P528_aeronautical_propagation.m 函数
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

%% 清理环境
clear; close all; clc;

fprintf('========================================\n');
fprintf('ITU-R P.528 航空传播模型演示\n');
fprintf('========================================\n\n');

% 添加函数路径
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'matlab', 'functions'));

%% 场景 1: ADS-B 广播式自动相关监视
fprintf('场景 1: ADS-B 监视系统分析\n');
fprintf('----------------------------------------\n');

% ADS-B 系统参数
freq_adsb = 1090;           % MHz，ADS-B 下行链路频率
h_ground = 0.010;           % 10米地面接收站高度
h_aircraft = 10.0;          % 10000米巡航高度
distances_adsb = 0:10:400;  % 0-400公里距离范围

% 计算路径损耗
fprintf('正在计算 ADS-B 路径损耗...\n');
[pathLoss_adsb, modes_adsb, results_adsb] = P528_aeronautical_propagation(...
    freq_adsb, h_ground, h_aircraft, distances_adsb);

fprintf('视距距离: %.2f km\n', results_adsb.losDistance);
fprintf('在视距距离处的路径损耗: %.2f dB\n', ...
        pathLoss_adsb(find(distances_adsb >= results_adsb.losDistance, 1)));
fprintf('场景 1 完成！\n\n');

% 绘制 ADS-B 路径损耗曲线
figure('Name', 'ADS-B 路径损耗分析', 'Position', [100, 100, 900, 600]);

subplot(2, 2, 1);
plot(distances_adsb, pathLoss_adsb, 'b-', 'LineWidth', 2);
hold on;
xline(results_adsb.losDistance, 'r--', '视距边界', 'LineWidth', 1.5);
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('ADS-B 路径损耗 vs 距离 (1090 MHz)');
grid on;
legend('路径损耗', '视距边界', 'Location', 'northwest');

% 自由空间损耗对比
L_fs_adsb = 32.45 + 20*log10(freq_adsb) + 20*log10(distances_adsb + 0.1);
subplot(2, 2, 2);
plot(distances_adsb, pathLoss_adsb, 'b-', 'LineWidth', 2);
hold on;
plot(distances_adsb, L_fs_adsb, 'r--', 'LineWidth', 1.5);
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('ADS-B 实际损耗 vs 自由空间损耗');
grid on;
legend('P.528 模型', '自由空间', 'Location', 'northwest');

%% 场景 2: VHF 航空通信
fprintf('场景 2: VHF 航空通信分析\n');
fprintf('----------------------------------------\n');

% VHF 通信参数
freq_vhf = 130;             % MHz，VHF 航空通信频率
h_tower = 0.030;            % 30米控制塔高度
h_cruise = 10.0;            % 10000米巡航高度
distances_vhf = 0:5:350;    % 0-350公里距离范围

% 计算路径损耗
fprintf('正在计算 VHF 路径损耗...\n');
[pathLoss_vhf, modes_vhf, results_vhf] = P528_aeronautical_propagation(...
    freq_vhf, h_tower, h_cruise, distances_vhf);

fprintf('视距距离: %.2f km\n', results_vhf.losDistance);
fprintf('场景 2 完成！\n\n');

% 绘制 VHF 路径损耗曲线
subplot(2, 2, 3);
plot(distances_vhf, pathLoss_vhf, 'g-', 'LineWidth', 2);
hold on;
xline(results_vhf.losDistance, 'r--', '视距边界', 'LineWidth', 1.5);
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('VHF 通信路径损耗 vs 距离 (130 MHz)');
grid on;
legend('路径损耗', '视距边界', 'Location', 'northwest');

%% 场景 3: 不同频率对比
fprintf('场景 3: 频率影响分析\n');
fprintf('----------------------------------------\n');

% 测试频率
frequencies = [130, 500, 1090, 5000, 10000];  % MHz
freq_labels = {'130 MHz', '500 MHz', '1.09 GHz', '5 GHz', '10 GHz'};
colors = lines(length(frequencies));
distance_freq = 0:10:300;
h1_freq = 0.010;
h2_freq = 10.0;

% 计算不同频率的路径损耗
pathLosses_freq = zeros(length(frequencies), length(distance_freq));
for i = 1:length(frequencies)
    fprintf('计算频率 %.0f MHz...\n', frequencies(i));
    pathLosses_freq(i, :) = P528_aeronautical_propagation(...
        frequencies(i), h1_freq, h2_freq, distance_freq);
end

fprintf('场景 3 完成！\n\n');

% 绘制频率对比
subplot(2, 2, 4);
hold on;
for i = 1:length(frequencies)
    plot(distance_freq, pathLosses_freq(i, :), ...
         'Color', colors(i,:), 'LineWidth', 2, 'DisplayName', freq_labels{i});
end
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('不同频率的路径损耗对比');
grid on;
legend('Location', 'northwest');

%% 场景 4: 飞行剖面分析（上升和下降）
fprintf('场景 4: 飞行剖面路径损耗分析\n');
fprintf('----------------------------------------\n');

figure('Name', '飞行剖面分析', 'Position', [120, 120, 1000, 700]);

% 上升剖面
distance_profile = 250;  % 固定距离 250 km
altitudes = 0:500:15000;  % 0-15000米高度范围（米）
altitudes_km = altitudes / 1000;  % 转换为公里用于绘图

% 计算不同高度的路径损耗
freq_profile = 1090;  % ADS-B 频率
h_ground_profile = 0.010;
pathLoss_ascent = zeros(size(altitudes_km));
los_distances = zeros(size(altitudes_km));

fprintf('计算上升剖面...\n');
for i = 1:length(altitudes_km)
    [pathLoss_ascent(i), ~, res] = P528_aeronautical_propagation(...
        freq_profile, h_ground_profile, altitudes_km(i), distance_profile);
    los_distances(i) = res.losDistance;
end

fprintf('场景 4 完成！\n\n');

% 绘制上升剖面
subplot(2, 2, 1);
plot(pathLoss_ascent, altitudes, 'b-', 'LineWidth', 2);
xlabel('路径损耗 (dB)');
ylabel('高度 (m)');
title('路径损耗 vs 高度 (固定距离 250 km)');
grid on;
set(gca, 'YDir', 'normal');

subplot(2, 2, 2);
plot(los_distances, altitudes, 'r-', 'LineWidth', 2);
xlabel('视距距离 (km)');
ylabel('高度 (m)');
title('视距距离 vs 高度');
grid on;
xline(distance_profile, 'k--', '实际距离', 'LineWidth', 1.5);
set(gca, 'YDir', 'normal');

%% 场景 5: 时间百分比变化分析
fprintf('场景 5: 时间百分比统计分析\n');
fprintf('----------------------------------------\n');

% 参数设置
freq_time = 1090;
h1_time = 0.010;
h2_time = 10.0;
distances_time = 0:20:400;
time_percentages = [10, 50, 90];  % 10%, 50%, 90% 时间
time_labels = {'10%', '50% (中值)', '90%'};
colors_time = [0.2 0.6 1; 0 0.5 0; 1 0.3 0];

% 计算不同时间百分比的路径损耗
pathLosses_time = zeros(length(time_percentages), length(distances_time));
for i = 1:length(time_percentages)
    fprintf('计算 %d%% 时间百分比...\n', time_percentages(i));
    opts.timePercent = time_percentages(i);
    pathLosses_time(i, :) = P528_aeronautical_propagation(...
        freq_time, h1_time, h2_time, distances_time, opts);
end

fprintf('场景 5 完成！\n\n');

% 绘制时间百分比对比
subplot(2, 2, 3);
hold on;
for i = 1:length(time_percentages)
    plot(distances_time, pathLosses_time(i, :), ...
         'Color', colors_time(i,:), 'LineWidth', 2, ...
         'DisplayName', time_labels{i});
end
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('时间百分比对路径损耗的影响');
grid on;
legend('Location', 'northwest');

% 绘制时间百分比导致的损耗变化
subplot(2, 2, 4);
loss_variation_10_90 = pathLosses_time(3, :) - pathLosses_time(1, :);
plot(distances_time, loss_variation_10_90, 'm-', 'LineWidth', 2);
xlabel('距离 (km)');
ylabel('损耗变化 (dB)');
title('90% 与 10% 时间百分比的损耗差');
grid on;

%% 场景 6: 极化影响分析
fprintf('场景 6: 极化方式影响分析\n');
fprintf('----------------------------------------\n');

figure('Name', '极化影响分析', 'Position', [140, 140, 900, 400]);

% 参数设置
freq_pol = 1090;
h1_pol = 0.010;
h2_pol = 10.0;
distances_pol = 0:10:400;

% 计算垂直极化
fprintf('计算垂直极化...\n');
opts_v.polarization = 'V';
pathLoss_v = P528_aeronautical_propagation(...
    freq_pol, h1_pol, h2_pol, distances_pol, opts_v);

% 计算水平极化
fprintf('计算水平极化...\n');
opts_h.polarization = 'H';
pathLoss_h = P528_aeronautical_propagation(...
    freq_pol, h1_pol, h2_pol, distances_pol, opts_h);

fprintf('场景 6 完成！\n\n');

% 绘制极化对比
subplot(1, 2, 1);
plot(distances_pol, pathLoss_v, 'b-', 'LineWidth', 2, 'DisplayName', '垂直极化');
hold on;
plot(distances_pol, pathLoss_h, 'r--', 'LineWidth', 2, 'DisplayName', '水平极化');
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('垂直极化 vs 水平极化');
grid on;
legend('Location', 'northwest');

% 绘制极化差异
subplot(1, 2, 2);
pol_diff = pathLoss_h - pathLoss_v;
plot(distances_pol, pol_diff, 'k-', 'LineWidth', 2);
xlabel('距离 (km)');
ylabel('损耗差异 (dB)');
title('水平极化与垂直极化的损耗差');
grid on;
yline(0, 'r--');

%% 场景 7: 传播模式区域可视化
fprintf('场景 7: 传播模式区域分析\n');
fprintf('----------------------------------------\n');

figure('Name', '传播模式分析', 'Position', [160, 160, 1000, 600]);

% 参数设置
freq_mode = 1090;
h1_mode = 0.010;
altitudes_mode = 1:0.5:15;  % 1-15公里高度
distances_mode = 10:10:600;  % 10-600公里距离

% 创建网格
[D_grid, H_grid] = meshgrid(distances_mode, altitudes_mode);
mode_matrix = zeros(size(D_grid));
loss_matrix = zeros(size(D_grid));

fprintf('计算传播模式矩阵...\n');
for i = 1:length(altitudes_mode)
    for j = 1:length(distances_mode)
        [loss_matrix(i,j), mode] = P528_aeronautical_propagation(...
            freq_mode, h1_mode, altitudes_mode(i), distances_mode(j));
        
        % 编码传播模式：1=LOS, 2=Diffraction, 3=Scatter
        switch mode
            case 'LOS'
                mode_matrix(i,j) = 1;
            case 'Diffraction'
                mode_matrix(i,j) = 2;
            case 'Scatter'
                mode_matrix(i,j) = 3;
            otherwise
                mode_matrix(i,j) = 0;
        end
    end
    if mod(i, 5) == 0
        fprintf('  进度: %d/%d\n', i, length(altitudes_mode));
    end
end

fprintf('场景 7 完成！\n\n');

% 绘制传播模式区域
subplot(1, 2, 1);
contourf(D_grid, H_grid, mode_matrix, [0.5, 1.5, 2.5, 3.5], 'LineWidth', 1);
colormap([0.2 0.6 1; 1 0.8 0.2; 1 0.3 0.3]);
cb = colorbar;
cb.Ticks = [1, 2, 3];
cb.TickLabels = {'视距 (LOS)', '衍射', '散射'};
xlabel('距离 (km)');
ylabel('航空器高度 (km)');
title('传播模式区域分布 (1090 MHz)');
grid on;

% 绘制路径损耗等高线
subplot(1, 2, 2);
contourf(D_grid, H_grid, loss_matrix, 20);
colorbar;
xlabel('距离 (km)');
ylabel('航空器高度 (km)');
title('路径损耗等高线图 (dB)');
grid on;

%% 场景 8: 覆盖范围分析
fprintf('场景 8: 通信覆盖范围分析\n');
fprintf('----------------------------------------\n');

figure('Name', '覆盖范围分析', 'Position', [180, 180, 900, 600]);

% 参数设置
freq_coverage = 1090;
h_ground_coverage = 0.010;
max_acceptable_loss = 160;  % 最大可接受路径损耗 (dB)

% 不同高度下的覆盖范围
test_altitudes = [1, 3, 5, 8, 10, 12];  % km
coverage_ranges = zeros(size(test_altitudes));
colors_coverage = jet(length(test_altitudes));

fprintf('计算不同高度的覆盖范围...\n');
for i = 1:length(test_altitudes)
    distances_test = 0:5:800;
    losses_test = P528_aeronautical_propagation(...
        freq_coverage, h_ground_coverage, test_altitudes(i), distances_test);
    
    % 找到路径损耗超过阈值的距离
    idx = find(losses_test > max_acceptable_loss, 1);
    if isempty(idx)
        coverage_ranges(i) = max(distances_test);
    else
        coverage_ranges(i) = distances_test(idx);
    end
    
    fprintf('  高度 %.0f km: 覆盖范围 %.0f km\n', ...
            test_altitudes(i), coverage_ranges(i));
end

fprintf('场景 8 完成！\n\n');

% 绘制覆盖范围 vs 高度
subplot(2, 1, 1);
plot(test_altitudes, coverage_ranges, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('航空器高度 (km)');
ylabel('最大覆盖距离 (km)');
title(sprintf('通信覆盖范围 vs 高度 (最大损耗 %d dB)', max_acceptable_loss));
grid on;

% 绘制覆盖区域可视化（极坐标）
subplot(2, 1, 2);
hold on;
for i = 1:length(test_altitudes)
    theta = linspace(0, 2*pi, 100);
    r = coverage_ranges(i) * ones(size(theta));
    polarplot(theta, r, 'LineWidth', 2, 'Color', colors_coverage(i,:), ...
              'DisplayName', sprintf('%.0f km 高度', test_altitudes(i)));
end
title('覆盖区域可视化（俯视图）');
legend('Location', 'best');

%% 总结报告
fprintf('========================================\n');
fprintf('演示完成！\n');
fprintf('========================================\n\n');

fprintf('演示场景总结:\n');
fprintf('1. ADS-B 监视系统 - 1090 MHz\n');
fprintf('2. VHF 航空通信 - 130 MHz\n');
fprintf('3. 频率影响分析 - 130 MHz 到 10 GHz\n');
fprintf('4. 飞行剖面分析 - 上升和下降\n');
fprintf('5. 时间百分比统计 - 10%%, 50%%, 90%%\n');
fprintf('6. 极化影响 - 水平 vs 垂直\n');
fprintf('7. 传播模式区域 - LOS/衍射/散射\n');
fprintf('8. 覆盖范围分析 - 不同高度\n\n');

fprintf('关键发现:\n');
fprintf('- 频率越高，路径损耗越大\n');
fprintf('- 高度增加显著扩大覆盖范围\n');
fprintf('- 视距传播提供最佳性能\n');
fprintf('- 时间百分比影响信号可靠性\n\n');

fprintf('模型参数范围:\n');
fprintf('- 频率: 125-15500 MHz\n');
fprintf('- 高度: 0-20000 m\n');
fprintf('- 距离: 0-1800 km\n');
fprintf('- 时间百分比: 1-99%%\n\n');

fprintf('========================================\n');
