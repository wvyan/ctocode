%% ITM Longley-Rice 模型使用示例
% 
% 本示例演示如何使用 ITM 模型进行路径损耗预测，包括：
% 1. 生成地形剖面
% 2. 设置传播参数
% 3. 运行 ITM 模型
% 4. 可视化结果
% 5. 参数敏感性分析
%
% 作者：ITM 实现团队
% 日期：2024

clear;
close all;
clc;

%% ========================================================================
%  示例 1: 基本使用 - 平坦地形
%  ========================================================================

fprintf('========================================\n');
fprintf('示例 1: 基本使用 - 平坦地形\n');
fprintf('========================================\n\n');

% 添加函数路径
addpath('../matlab/functions');

% 生成平坦地形剖面
distance_km = 15;
spacing = 100;  % 采样间隔 100m

terrain_params = struct();
terrain_params.base_elevation = 100;
terrain_params.roughness = 5;

profile1 = terrain_profile_utils('synthetic', 'flat', distance_km, ...
                                 spacing, terrain_params);

% 设置传播参数
params1 = struct();
params1.frequency = 900;           % 频率 900 MHz
params1.tx_height = 30;            % 发射天线高度 30m
params1.rx_height = 2;             % 接收天线高度 2m
params1.elevations = profile1.elevations;
params1.delta_dist = profile1.delta_dist;
params1.climate = 5;               % 大陆温带气候
params1.polarization = 1;          % 垂直极化
params1.epsilon = 15;
params1.sigma = 0.005;

% 运行 ITM 模型
[path_loss1, mode1, diagnostics1] = itm_longley_rice(params1);

% 显示结果
fprintf('传播距离: %.1f km\n', distance_km);
fprintf('频率: %.1f MHz\n', params1.frequency);
fprintf('传播模式: %s\n', mode1);
fprintf('预测路径损耗: %.2f dB\n', path_loss1);
fprintf('自由空间损耗: %.2f dB\n', diagnostics1.free_space_loss);
fprintf('视线状态: %s\n\n', iif(diagnostics1.is_los, '通畅', '阻挡'));

% 绘制地形剖面
terrain_profile_utils('plot', profile1, params1.tx_height, params1.rx_height);

%% ========================================================================
%  示例 2: 山地地形绕射
%  ========================================================================

fprintf('========================================\n');
fprintf('示例 2: 山地地形绕射\n');
fprintf('========================================\n\n');

% 生成山地地形剖面
distance_km = 30;
spacing = 200;

terrain_params2 = struct();
terrain_params2.base_elevation = 300;
terrain_params2.peak_height = 800;
terrain_params2.roughness = 25;

profile2 = terrain_profile_utils('synthetic', 'mountain', distance_km, ...
                                 spacing, terrain_params2);

% 设置传播参数
params2 = struct();
params2.frequency = 1800;          % 频率 1800 MHz
params2.tx_height = 40;            % 发射天线高度 40m
params2.rx_height = 1.5;           % 接收天线高度 1.5m
params2.elevations = profile2.elevations;
params2.delta_dist = profile2.delta_dist;
params2.climate = 6;               % 海洋温带气候（陆地）
params2.polarization = 1;
params2.epsilon = 20;
params2.sigma = 0.01;

% 运行 ITM 模型
[path_loss2, mode2, diagnostics2] = itm_longley_rice(params2);

% 显示结果
fprintf('传播距离: %.1f km\n', distance_km);
fprintf('频率: %.1f MHz\n', params2.frequency);
fprintf('传播模式: %s\n', mode2);
fprintf('预测路径损耗: %.2f dB\n', path_loss2);
fprintf('最大障碍高度: %.2f m\n', diagnostics2.max_obstruction);
fprintf('地形不规则度: %.2f m\n\n', diagnostics2.terrain_irregularity);

% 绘制地形剖面
terrain_profile_utils('plot', profile2, params2.tx_height, params2.rx_height);

%% ========================================================================
%  示例 3: 频率敏感性分析
%  ========================================================================

fprintf('========================================\n');
fprintf('示例 3: 频率敏感性分析\n');
fprintf('========================================\n\n');

% 使用示例 2 的地形剖面
% 测试不同频率下的路径损耗

frequencies = [450, 900, 1800, 2400, 3500, 5800];  % MHz
num_freq = length(frequencies);
losses_by_freq = zeros(1, num_freq);
modes_by_freq = cell(1, num_freq);

fprintf('计算不同频率下的路径损耗...\n');

for i = 1:num_freq
    params_freq = params2;
    params_freq.frequency = frequencies(i);
    
    [loss, mode, ~] = itm_longley_rice(params_freq);
    losses_by_freq(i) = loss;
    modes_by_freq{i} = mode;
    
    fprintf('  %.0f MHz: %.2f dB (%s)\n', frequencies(i), loss, mode);
end

fprintf('\n');

% 绘制频率-损耗曲线
figure('Position', [100, 100, 900, 600]);
plot(frequencies, losses_by_freq, 'b-o', 'LineWidth', 2, 'MarkerSize', 8, ...
     'MarkerFaceColor', 'b');
grid on;
xlabel('频率 (MHz)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title('路径损耗随频率的变化', 'FontSize', 14, 'FontWeight', 'bold');

% 在每个点上标注传播模式
for i = 1:num_freq
    text(frequencies(i), losses_by_freq(i) + 3, modes_by_freq{i}, ...
         'HorizontalAlignment', 'center', 'FontSize', 9);
end

%% ========================================================================
%  示例 4: 距离-损耗曲线
%  ========================================================================

fprintf('========================================\n');
fprintf('示例 4: 距离-损耗曲线\n');
fprintf('========================================\n\n');

% 固定频率，变化距离
test_frequency = 900;  % MHz
test_distances = [5, 10, 15, 20, 30, 40, 60, 80];  % km
num_dist = length(test_distances);
losses_by_dist = zeros(1, num_dist);
modes_by_dist = cell(1, num_dist);

fprintf('计算不同距离下的路径损耗（频率 %.0f MHz）...\n', test_frequency);

for i = 1:num_dist
    % 为每个距离生成地形剖面
    profile_temp = terrain_profile_utils('synthetic', 'rolling', ...
                                         test_distances(i), 200, terrain_params2);
    
    params_dist = params2;
    params_dist.frequency = test_frequency;
    params_dist.elevations = profile_temp.elevations;
    params_dist.delta_dist = profile_temp.delta_dist;
    
    [loss, mode, ~] = itm_longley_rice(params_dist);
    losses_by_dist(i) = loss;
    modes_by_dist{i} = mode;
    
    fprintf('  %.0f km: %.2f dB (%s)\n', test_distances(i), loss, mode);
end

fprintf('\n');

% 绘制距离-损耗曲线
figure('Position', [100, 100, 900, 600]);
plot(test_distances, losses_by_dist, 'r-s', 'LineWidth', 2, 'MarkerSize', 8, ...
     'MarkerFaceColor', 'r');
grid on;
xlabel('距离 (km)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title(sprintf('路径损耗随距离的变化 (%.0f MHz)', test_frequency), ...
      'FontSize', 14, 'FontWeight', 'bold');

% 添加自由空间损耗参考线
free_space_losses = 32.45 + 20*log10(test_frequency) + 20*log10(test_distances);
hold on;
plot(test_distances, free_space_losses, 'k--', 'LineWidth', 1.5, ...
     'DisplayName', '自由空间损耗');
legend('ITM 预测', '自由空间损耗', 'Location', 'northwest');
hold off;

%% ========================================================================
%  示例 5: 气候类型比较
%  ========================================================================

fprintf('========================================\n');
fprintf('示例 5: 气候类型比较\n');
fprintf('========================================\n\n');

% 比较不同气候类型下的路径损耗
climate_types = 1:7;
climate_names = {
    '赤道'
    '大陆亚热带'
    '海洋亚热带'
    '沙漠'
    '大陆温带'
    '海洋温带（陆地）'
    '海洋温带（海洋）'
};

num_climates = length(climate_types);
losses_by_climate = zeros(1, num_climates);

fprintf('计算不同气候类型下的路径损耗...\n');

for i = 1:num_climates
    params_climate = params2;
    params_climate.climate = climate_types(i);
    
    [loss, ~, ~] = itm_longley_rice(params_climate);
    losses_by_climate(i) = loss;
    
    fprintf('  %s: %.2f dB\n', climate_names{i}, loss);
end

fprintf('\n');

% 绘制气候类型比较图
figure('Position', [100, 100, 1000, 600]);
bar(losses_by_climate, 'FaceColor', [0.3, 0.6, 0.8]);
set(gca, 'XTickLabel', climate_names);
xlabel('气候类型', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title('不同气候类型下的路径损耗比较', 'FontSize', 14, 'FontWeight', 'bold');
grid on;
xtickangle(45);

% 添加数值标签
for i = 1:num_climates
    text(i, losses_by_climate(i) + 2, sprintf('%.1f dB', losses_by_climate(i)), ...
         'HorizontalAlignment', 'center', 'FontSize', 9);
end

%% ========================================================================
%  示例 6: 天线高度优化
%  ========================================================================

fprintf('========================================\n');
fprintf('示例 6: 天线高度优化\n');
fprintf('========================================\n\n');

% 固定接收天线高度，变化发射天线高度
rx_height_fixed = 2;  % 接收天线高度固定为 2m
tx_heights = [10, 20, 30, 40, 50, 75, 100];  % 发射天线高度变化
num_heights = length(tx_heights);
losses_by_height = zeros(1, num_heights);

fprintf('计算不同发射天线高度下的路径损耗...\n');
fprintf('（接收天线高度固定为 %.1f m）\n', rx_height_fixed);

for i = 1:num_heights
    params_height = params2;
    params_height.tx_height = tx_heights(i);
    params_height.rx_height = rx_height_fixed;
    
    [loss, ~, ~] = itm_longley_rice(params_height);
    losses_by_height(i) = loss;
    
    fprintf('  Tx 高度 %.0f m: %.2f dB\n', tx_heights(i), loss);
end

fprintf('\n');

% 绘制天线高度-损耗曲线
figure('Position', [100, 100, 900, 600]);
plot(tx_heights, losses_by_height, 'g-^', 'LineWidth', 2, 'MarkerSize', 8, ...
     'MarkerFaceColor', 'g');
grid on;
xlabel('发射天线高度 (m)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title('路径损耗随发射天线高度的变化', 'FontSize', 14, 'FontWeight', 'bold');

% 计算损耗改善
loss_improvement = losses_by_height(1) - losses_by_height(end);
fprintf('从 %.0f m 增加到 %.0f m，损耗改善: %.2f dB\n', ...
        tx_heights(1), tx_heights(end), loss_improvement);

%% ========================================================================
%  示例 7: 地形剖面分析和可视化
%  ========================================================================

fprintf('\n========================================\n');
fprintf('示例 7: 地形剖面分析\n');
fprintf('========================================\n\n');

% 分析不同类型的地形剖面
terrain_types = {'flat', 'single_hill', 'rolling', 'mountain'};
type_names = {'平坦地形', '单山丘', '起伏地形', '山地'};

figure('Position', [100, 100, 1400, 900]);

for i = 1:length(terrain_types)
    % 生成地形剖面
    profile_temp = terrain_profile_utils('synthetic', terrain_types{i}, ...
                                         20, 150, terrain_params2);
    
    % 分析地形特征
    stats = terrain_profile_utils('analyze', profile_temp);
    
    % 显示统计信息
    fprintf('%s:\n', type_names{i});
    fprintf('  平均高程: %.2f m\n', stats.mean_elevation);
    fprintf('  高程范围: %.2f m\n', stats.elevation_range);
    fprintf('  平均坡度: %.2f 度\n', stats.mean_slope_deg);
    fprintf('  崎岖度指数: %.4f\n\n', stats.roughness_index);
    
    % 绘制地形剖面
    subplot(2, 2, i);
    distances = (0:profile_temp.num_points-1) * profile_temp.delta_dist / 1000;
    fill([distances, fliplr(distances)], ...
         [profile_temp.elevations, zeros(size(profile_temp.elevations))], ...
         [0.8, 0.7, 0.6], 'EdgeColor', [0.5, 0.4, 0.3], 'LineWidth', 1.5);
    xlabel('距离 (km)', 'FontSize', 10);
    ylabel('高程 (m)', 'FontSize', 10);
    title(type_names{i}, 'FontSize', 12, 'FontWeight', 'bold');
    grid on;
end

%% ========================================================================
%  示例总结
%  ========================================================================

fprintf('========================================\n');
fprintf('示例运行完成\n');
fprintf('========================================\n\n');

fprintf('本示例演示了以下内容：\n');
fprintf('1. 基本的 ITM 模型调用方法\n');
fprintf('2. 不同地形类型下的传播预测\n');
fprintf('3. 频率对路径损耗的影响\n');
fprintf('4. 距离-损耗关系分析\n');
fprintf('5. 气候类型对传播的影响\n');
fprintf('6. 天线高度优化分析\n');
fprintf('7. 地形剖面特征分析\n\n');

fprintf('所有图形已生成，请查看各个图窗以了解详细结果。\n');

%% ========================================================================
%  辅助函数
%  ========================================================================

function out = iif(condition, true_val, false_val)
    % 简单的三元运算符实现
    if condition
        out = true_val;
    else
        out = false_val;
    end
end
