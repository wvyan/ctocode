% P525_free_space_loss_example.m
% ITU-R P.525 自由空间路径损耗模型使用示例
%
% 描述：
%   本脚本演示如何使用 P525_free_space_loss 函数计算自由空间路径损耗，
%   包括单点计算、批量计算和可视化等典型应用场景。
%
% 运行方式：
%   在 MATLAB 命令窗口中运行此脚本
%
% 作者: ITU-R P.525 示例
% 日期: 2024

% 清空工作空间和命令窗口
clear;
clc;

% 添加函数路径
addpath('../functions');

fprintf('========================================\n');
fprintf('ITU-R P.525 自由空间路径损耗示例\n');
fprintf('========================================\n\n');

%% 示例 1: 基本使用 - 单点计算
fprintf('示例 1: 基本使用 - 单点计算\n');
fprintf('----------------------------------------\n');

% 计算 900 MHz, 10 km 的路径损耗
frequency = 900;  % MHz
distance = 10;    % km
loss = P525_free_space_loss(frequency, distance);

fprintf('频率: %.0f MHz (%.3f GHz)\n', frequency, frequency/1000);
fprintf('距离: %.0f km\n', distance);
fprintf('自由空间路径损耗: %.2f dB\n\n', loss);

%% 示例 2: 不同单位的使用
fprintf('示例 2: 不同单位的使用\n');
fprintf('----------------------------------------\n');

% 使用 GHz 和 m 作为单位
frequency_GHz = 2.4;   % GHz (WiFi)
distance_m = 100;      % m
loss = P525_free_space_loss(frequency_GHz, distance_m, 'GHz', 'm');

fprintf('频率: %.1f GHz\n', frequency_GHz);
fprintf('距离: %.0f m\n', distance_m);
fprintf('自由空间路径损耗: %.2f dB\n\n', loss);

%% 示例 3: 典型无线通信系统的路径损耗
fprintf('示例 3: 典型无线通信系统的路径损耗\n');
fprintf('----------------------------------------\n');

% 定义典型系统参数
systems = {
    'GSM 900',      900,    10;      % 频率 (MHz), 距离 (km)
    'GSM 1800',     1800,   10;
    'UMTS',         2100,   5;
    'WiFi 2.4GHz',  2400,   0.1;
    'WiFi 5GHz',    5000,   0.05;
    'LTE 2.6GHz',   2600,   2;
    '5G 28GHz',     28000,  0.2;
    '卫星 Ku 波段', 12000,  36000
};

fprintf('%-20s %10s %10s %15s\n', '系统', '频率(MHz)', '距离(km)', '路径损耗(dB)');
fprintf('%-20s %10s %10s %15s\n', '----', '---------', '--------', '------------');

for i = 1:size(systems, 1)
    system_name = systems{i, 1};
    freq = systems{i, 2};
    dist = systems{i, 3};
    path_loss = P525_free_space_loss(freq, dist);
    fprintf('%-20s %10.0f %10.3f %15.2f\n', system_name, freq, dist, path_loss);
end
fprintf('\n');

%% 示例 4: 路径损耗随距离变化
fprintf('示例 4: 路径损耗随距离变化\n');
fprintf('----------------------------------------\n');

% 定义参数
freq = 2400;  % MHz (WiFi 2.4 GHz)
distances = logspace(-3, 2, 100);  % 从 1 m 到 100 km

% 计算路径损耗
losses = P525_free_space_loss(freq, distances);

% 绘图
figure('Name', '自由空间路径损耗 vs 距离', 'Position', [100, 100, 800, 600]);
semilogx(distances, losses, 'b-', 'LineWidth', 2);
grid on;
xlabel('距离 (km)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title(sprintf('自由空间路径损耗 vs 距离 (频率 = %.0f MHz)', freq), 'FontSize', 14);

% 标注一些关键点
key_distances = [0.001, 0.01, 0.1, 1, 10, 100];  % km
for d = key_distances
    if d >= min(distances) && d <= max(distances)
        L = P525_free_space_loss(freq, d);
        text(d, L, sprintf('  %.0f m: %.1f dB', d*1000, L), ...
             'FontSize', 9, 'VerticalAlignment', 'bottom');
    end
end

fprintf('已生成图表: 路径损耗 vs 距离\n\n');

%% 示例 5: 路径损耗随频率变化
fprintf('示例 5: 路径损耗随频率变化\n');
fprintf('----------------------------------------\n');

% 定义参数
dist = 1;  % km
frequencies = logspace(2, 5, 100);  % 从 100 MHz 到 100 GHz

% 计算路径损耗
losses = P525_free_space_loss(frequencies, dist);

% 绘图
figure('Name', '自由空间路径损耗 vs 频率', 'Position', [150, 150, 800, 600]);
semilogx(frequencies/1000, losses, 'r-', 'LineWidth', 2);
grid on;
xlabel('频率 (GHz)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title(sprintf('自由空间路径损耗 vs 频率 (距离 = %.0f km)', dist), 'FontSize', 14);

% 标注典型频段
freq_bands = [0.9, 1.8, 2.4, 5.0, 28.0];  % GHz
band_names = {'GSM 900', 'GSM 1800', 'WiFi 2.4', 'WiFi 5', '5G 28GHz'};
for i = 1:length(freq_bands)
    f = freq_bands(i) * 1000;  % 转换为 MHz
    if f >= min(frequencies) && f <= max(frequencies)
        L = P525_free_space_loss(f, dist);
        text(freq_bands(i), L, sprintf('  %s\n  %.1f dB', band_names{i}, L), ...
             'FontSize', 9, 'VerticalAlignment', 'top');
    end
end

fprintf('已生成图表: 路径损耗 vs 频率\n\n');

%% 示例 6: 多频率多距离的路径损耗热图
fprintf('示例 6: 多频率多距离的路径损耗热图\n');
fprintf('----------------------------------------\n');

% 定义参数范围
frequencies_grid = logspace(2, 4, 50);  % 100 MHz 到 10 GHz
distances_grid = logspace(-2, 2, 50);   % 10 m 到 100 km

% 创建网格
[F, D] = meshgrid(frequencies_grid, distances_grid);

% 计算路径损耗矩阵
L = zeros(size(F));
for i = 1:size(F, 1)
    for j = 1:size(F, 2)
        L(i, j) = P525_free_space_loss(F(i, j), D(i, j));
    end
end

% 绘制热图
figure('Name', '自由空间路径损耗热图', 'Position', [200, 200, 900, 600]);
imagesc(frequencies_grid/1000, distances_grid, L);
set(gca, 'YScale', 'log', 'XScale', 'log');
colorbar;
xlabel('频率 (GHz)', 'FontSize', 12);
ylabel('距离 (km)', 'FontSize', 12);
title('自由空间路径损耗 (dB)', 'FontSize', 14);
colormap(jet);
axis xy;

fprintf('已生成图表: 路径损耗热图\n\n');

%% 示例 7: 链路预算计算
fprintf('示例 7: 链路预算计算示例\n');
fprintf('----------------------------------------\n');

% 定义链路参数
Pt = 30;           % 发射功率 (dBm)
Gt = 15;           % 发射天线增益 (dBi)
Gr = 2;            % 接收天线增益 (dBi)
freq = 2400;       % 频率 (MHz)
dist = 10;         % 距离 (km)

% 计算自由空间路径损耗
L_fs = P525_free_space_loss(freq, dist);

% 计算接收功率 (Friis 公式)
Pr = Pt + Gt + Gr - L_fs;

fprintf('链路参数:\n');
fprintf('  发射功率: %.1f dBm\n', Pt);
fprintf('  发射天线增益: %.1f dBi\n', Gt);
fprintf('  接收天线增益: %.1f dBi\n', Gr);
fprintf('  频率: %.0f MHz\n', freq);
fprintf('  距离: %.0f km\n', dist);
fprintf('\n');
fprintf('计算结果:\n');
fprintf('  自由空间路径损耗: %.2f dB\n', L_fs);
fprintf('  接收功率: %.2f dBm\n', Pr);
fprintf('\n');

% 假设接收机灵敏度
sensitivity = -95;  % dBm
link_margin = Pr - sensitivity;

fprintf('  接收机灵敏度: %.1f dBm\n', sensitivity);
fprintf('  链路余量: %.2f dB\n', link_margin);

if link_margin > 0
    fprintf('  结论: 链路可行 (余量充足)\n');
else
    fprintf('  结论: 链路不可行 (余量不足)\n');
end
fprintf('\n');

%% 示例 8: 最大通信距离计算
fprintf('示例 8: 最大通信距离计算\n');
fprintf('----------------------------------------\n');

% 定义系统参数
Pt = 30;           % 发射功率 (dBm)
Gt = 15;           % 发射天线增益 (dBi)
Gr = 2;            % 接收天线增益 (dBi)
sensitivity = -95; % 接收机灵敏度 (dBm)
margin = 10;       % 所需链路余量 (dB)
freq = 2400;       % 频率 (MHz)

% 计算允许的最大路径损耗
L_max = Pt + Gt + Gr - sensitivity - margin;

% 根据路径损耗公式反推最大距离
% L_bf = 32.45 + 20*log10(f) + 20*log10(d)
% d = 10^((L_bf - 32.45 - 20*log10(f))/20)
d_max = 10^((L_max - 32.45 - 20*log10(freq))/20);

fprintf('系统参数:\n');
fprintf('  发射功率: %.1f dBm\n', Pt);
fprintf('  发射天线增益: %.1f dBi\n', Gt);
fprintf('  接收天线增益: %.1f dBi\n', Gr);
fprintf('  接收机灵敏度: %.1f dBm\n', sensitivity);
fprintf('  所需链路余量: %.1f dB\n', margin);
fprintf('  频率: %.0f MHz\n', freq);
fprintf('\n');
fprintf('计算结果:\n');
fprintf('  允许的最大路径损耗: %.2f dB\n', L_max);
fprintf('  理论最大通信距离: %.2f km (%.0f m)\n', d_max, d_max*1000);
fprintf('\n');

% 验证计算
L_verify = P525_free_space_loss(freq, d_max);
fprintf('验证: 在最大距离处的路径损耗 = %.2f dB (应等于 %.2f dB)\n', L_verify, L_max);
fprintf('\n');

%% 示例 9: 批量距离计算并导出数据
fprintf('示例 9: 批量距离计算并导出数据\n');
fprintf('----------------------------------------\n');

% 定义参数
freq = 1800;  % MHz
distances = [0.1, 0.5, 1, 2, 5, 10, 20, 50, 100];  % km

% 计算路径损耗
losses = P525_free_space_loss(freq, distances);

% 显示结果表格
fprintf('\n频率: %.0f MHz\n\n', freq);
fprintf('%-15s %15s\n', '距离 (km)', '路径损耗 (dB)');
fprintf('%-15s %15s\n', '---------', '-------------');
for i = 1:length(distances)
    fprintf('%-15.1f %15.2f\n', distances(i), losses(i));
end
fprintf('\n');

%% 示例 10: 比较不同频段的路径损耗
fprintf('示例 10: 比较不同频段的路径损耗\n');
fprintf('----------------------------------------\n');

% 定义多个频率
freqs = [900, 1800, 2400, 5000, 28000];  % MHz
freq_labels = {'900 MHz', '1800 MHz', '2.4 GHz', '5 GHz', '28 GHz'};
distances = logspace(-2, 1, 50);  % 10 m 到 10 km

% 绘图
figure('Name', '不同频段的路径损耗比较', 'Position', [250, 250, 900, 600]);
hold on;
colors = {'b', 'r', 'g', 'm', 'c'};

for i = 1:length(freqs)
    losses = P525_free_space_loss(freqs(i), distances);
    semilogx(distances, losses, colors{i}, 'LineWidth', 2, 'DisplayName', freq_labels{i});
end

grid on;
xlabel('距离 (km)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title('不同频段的自由空间路径损耗比较', 'FontSize', 14);
legend('Location', 'northwest', 'FontSize', 10);
hold off;

fprintf('已生成图表: 不同频段的路径损耗比较\n\n');

%% 总结
fprintf('========================================\n');
fprintf('示例运行完成！\n');
fprintf('========================================\n');
fprintf('\n');
fprintf('本示例演示了以下功能:\n');
fprintf('  1. 基本单点计算\n');
fprintf('  2. 不同单位的使用\n');
fprintf('  3. 典型无线通信系统的路径损耗\n');
fprintf('  4. 路径损耗随距离变化曲线\n');
fprintf('  5. 路径损耗随频率变化曲线\n');
fprintf('  6. 多频率多距离的路径损耗热图\n');
fprintf('  7. 链路预算计算\n');
fprintf('  8. 最大通信距离计算\n');
fprintf('  9. 批量距离计算\n');
fprintf(' 10. 不同频段的路径损耗比较\n');
fprintf('\n');
fprintf('请参考文档了解更多详情:\n');
fprintf('  docs/models/P525_自由空间衰减.md\n');
fprintf('\n');
