% example_usage - 电波传播模型使用示例
%
% 详细说明：
%   本脚本演示如何使用电波传播模型库进行实际计算和分析。
%   包含单个模型使用、多模型对比、模型选择等常见场景。
%
% 使用方法：
%   1. 确保已添加项目路径：addpath(genpath('matlab'));
%   2. 直接运行此脚本：example_usage
%   3. 或分段运行各个示例
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

clear; close all; clc;

fprintf('==============================================\n');
fprintf('电波传播模型使用示例\n');
fprintf('==============================================\n\n');

%% 示例 1：计算单个模型的路径损耗

fprintf('示例 1：计算自由空间路径损耗\n');
fprintf('----------------------------------------------\n');

% 定义参数
distances = 0.5:0.5:10;  % 距离范围：0.5到10公里
frequency = 900;         % 频率：900 MHz

% 计算路径损耗
losses = freeSpacePathLoss(distances, frequency);

% 显示部分结果
fprintf('频率：%d MHz\n', frequency);
fprintf('距离 1 km 处的路径损耗：%.2f dB\n', losses(2));
fprintf('距离 5 km 处的路径损耗：%.2f dB\n', losses(10));
fprintf('距离 10 km 处的路径损耗：%.2f dB\n\n', losses(20));

% 绘图
figure('Name', 'Example 1', 'Position', [100, 500, 600, 400]);
plot(distances, losses, 'b-', 'LineWidth', 2);
grid on;
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title(sprintf('自由空间路径损耗 @ %d MHz', frequency));

%% 示例 2：对比不同环境下的Okumura-Hata模型

fprintf('示例 2：对比不同环境的路径损耗\n');
fprintf('----------------------------------------------\n');

% 定义参数
d = 1:0.5:15;     % 距离范围
f = 900;          % 频率 (MHz)
ht = 30;          % 基站高度 (m)
hr = 1.5;         % 移动台高度 (m)

% 计算三种环境的损耗
loss_urban = okumuraHataModel(d, f, ht, hr, 'urban');
loss_suburban = okumuraHataModel(d, f, ht, hr, 'suburban');
loss_rural = okumuraHataModel(d, f, ht, hr, 'rural');

% 显示5公里处的损耗差异
idx_5km = find(abs(d - 5) < 0.01, 1);
fprintf('5 km 处的路径损耗对比：\n');
fprintf('  城市环境：%.2f dB\n', loss_urban(idx_5km));
fprintf('  郊区环境：%.2f dB\n', loss_suburban(idx_5km));
fprintf('  农村环境：%.2f dB\n', loss_rural(idx_5km));
fprintf('  城市与农村差异：%.2f dB\n\n', loss_urban(idx_5km) - loss_rural(idx_5km));

% 绘图
figure('Name', 'Example 2', 'Position', [150, 450, 600, 400]);
plot(d, loss_urban, 'r-', 'LineWidth', 2, 'DisplayName', '城市');
hold on;
plot(d, loss_suburban, 'g--', 'LineWidth', 2, 'DisplayName', '郊区');
plot(d, loss_rural, 'b-.', 'LineWidth', 2, 'DisplayName', '农村');
grid on;
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('Okumura-Hata模型 - 不同环境对比');
legend('Location', 'northwest');

%% 示例 3：计算接收功率

fprintf('示例 3：计算接收功率\n');
fprintf('----------------------------------------------\n');

% 定义系统参数
txPower = 43;      % 发射功率 (dBm) - 约20W
txGain = 15;       % 发射天线增益 (dBi)
rxGain = 0;        % 接收天线增益 (dBi) - 全向天线
frequency = 1800;  % 频率 (MHz)

% 计算不同距离的接收功率
distances_rx = [0.5, 1, 2, 5, 10];  % km
pathLosses = freeSpacePathLoss(distances_rx, frequency);
rxPowers = calculateReceivedPower(txPower, pathLosses, txGain, rxGain);

% 显示结果
fprintf('系统参数：\n');
fprintf('  发射功率：%d dBm (%.2f W)\n', txPower, dBmToWatt(txPower));
fprintf('  发射天线增益：%d dBi\n', txGain);
fprintf('  接收天线增益：%d dBi\n', rxGain);
fprintf('  频率：%d MHz\n\n', frequency);

fprintf('接收功率计算结果：\n');
for i = 1:length(distances_rx)
    fprintf('  %.1f km: 路径损耗 = %.2f dB, 接收功率 = %.2f dBm\n', ...
            distances_rx(i), pathLosses(i), rxPowers(i));
end
fprintf('\n');

%% 示例 4：对比不同频率的影响

fprintf('示例 4：频率对路径损耗的影响\n');
fprintf('----------------------------------------------\n');

% 定义距离和多个频率
d_freq = 1:0.5:10;
frequencies = [900, 1800, 2400];  % MHz

% 创建图形
figure('Name', 'Example 4', 'Position', [200, 400, 600, 400]);
colors = {'b', 'r', 'g'};
legendEntries = {};

for i = 1:length(frequencies)
    losses_freq = freeSpacePathLoss(d_freq, frequencies(i));
    plot(d_freq, losses_freq, [colors{i}, '-'], 'LineWidth', 2);
    hold on;
    legendEntries{i} = sprintf('%d MHz', frequencies(i));
end

grid on;
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('不同频率的自由空间路径损耗对比');
legend(legendEntries, 'Location', 'northwest');

% 显示数值对比
fprintf('1 km 处不同频率的路径损耗：\n');
for i = 1:length(frequencies)
    loss = freeSpacePathLoss(1, frequencies(i));
    fprintf('  %d MHz: %.2f dB\n', frequencies(i), loss);
end
fprintf('\n');

%% 示例 5：使用Log-Distance模型模拟不同环境

fprintf('示例 5：Log-Distance模型在不同环境的应用\n');
fprintf('----------------------------------------------\n');

% 定义参数
d_log = 1:5:500;  % 距离 (m)
L0 = 40;          % 参考距离1m处的损耗 (dB)
d0 = 1;           % 参考距离 (m)

% 不同环境的路径损耗指数
n_los = 1.8;      % 室内视距
n_nlos = 4.5;     % 室内非视距
n_urban = 3.2;    % 城市环境

% 计算损耗
loss_los = logDistanceModel(d_log, n_los, d0, L0);
loss_nlos = logDistanceModel(d_log, n_nlos, d0, L0);
loss_urban_log = logDistanceModel(d_log, n_urban, d0, L0);

% 绘图
figure('Name', 'Example 5', 'Position', [250, 350, 600, 400]);
semilogx(d_log, loss_los, 'b-', 'LineWidth', 2, 'DisplayName', sprintf('室内视距 (n=%.1f)', n_los));
hold on;
semilogx(d_log, loss_nlos, 'r-', 'LineWidth', 2, 'DisplayName', sprintf('室内非视距 (n=%.1f)', n_nlos));
semilogx(d_log, loss_urban_log, 'g-', 'LineWidth', 2, 'DisplayName', sprintf('城市 (n=%.1f)', n_urban));
grid on;
xlabel('距离 (m)');
ylabel('路径损耗 (dB)');
title('Log-Distance模型 - 不同环境路径损耗指数对比');
legend('Location', 'northwest');

fprintf('100 m 处不同环境的路径损耗：\n');
fprintf('  室内视距 (n=%.1f): %.2f dB\n', n_los, logDistanceModel(100, n_los, d0, L0));
fprintf('  室内非视距 (n=%.1f): %.2f dB\n', n_nlos, logDistanceModel(100, n_nlos, d0, L0));
fprintf('  城市环境 (n=%.1f): %.2f dB\n\n', n_urban, logDistanceModel(100, n_urban, d0, L0));

%% 示例 6：使用模型选择工具

fprintf('示例 6：智能模型选择\n');
fprintf('----------------------------------------------\n');

% 场景1：城市GSM 900网络
fprintf('场景1：城市GSM 900网络规划\n');
params1.frequency = 900;
params1.distance = 1:10;
params1.environment = 'urban';
params1.txHeight = 30;
params1.rxHeight = 1.5;

rec1 = modelSelectionTool(params1);
fprintf('\n');

% 场景2：室内WiFi 2.4GHz
fprintf('场景2：室内WiFi覆盖设计\n');
params2.frequency = 2400;
params2.distance = 0.01:0.01:0.1;
params2.environment = 'indoor';

rec2 = modelSelectionTool(params2);
fprintf('\n');

%% 总结

fprintf('==============================================\n');
fprintf('示例演示完成！\n');
fprintf('==============================================\n');
fprintf('\n提示：\n');
fprintf('- 所有图形窗口已创建，可以查看可视化结果\n');
fprintf('- 可以修改参数重新运行各个示例\n');
fprintf('- 查看函数文档了解更多选项：help functionName\n');
fprintf('- 运行完整分析：cd matlab/analysis; compareModels\n');
fprintf('==============================================\n');
