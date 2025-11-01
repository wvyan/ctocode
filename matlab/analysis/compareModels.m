% compareModels - 电波传播模型比较分析脚本
%
% 详细说明：
%   本脚本对多种电波传播模型进行比较分析，生成可视化图表，
%   帮助理解不同模型在相同条件下的预测差异。
%
% 输出：
%   - 生成模型对比图表
%   - 保存结果数据到 docs/results/
%   - 保存图表到 docs/figures/
%
% 使用方法：
%   直接运行此脚本：compareModels
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

clear; close all; clc;

fprintf('==============================================\n');
fprintf('电波传播模型比较分析\n');
fprintf('==============================================\n\n');

%% 设置仿真参数

% 场景1：城市环境，900 MHz
scenario1.name = '城市环境 900 MHz';
scenario1.frequency = 900;        % MHz
scenario1.txHeight = 30;          % m
scenario1.rxHeight = 1.5;         % m
scenario1.distances = 0.1:0.1:10; % km
scenario1.environment = 'urban';

% 场景2：郊区环境，1800 MHz
scenario2.name = '郊区环境 1800 MHz';
scenario2.frequency = 1800;       % MHz
scenario2.txHeight = 40;          % m
scenario2.rxHeight = 1.5;         % m
scenario2.distances = 0.1:0.1:15; % km
scenario2.environment = 'suburban';

%% 场景1分析

fprintf('分析场景1：%s\n', scenario1.name);
fprintf('频率：%d MHz\n', scenario1.frequency);
fprintf('基站高度：%.1f m，移动台高度：%.1f m\n', ...
        scenario1.txHeight, scenario1.rxHeight);

% 计算各模型路径损耗
d1 = scenario1.distances;

% 自由空间模型
loss1_fs = freeSpacePathLoss(d1, scenario1.frequency);

% 双射线模型
loss1_2ray = twoRayModel(d1, scenario1.frequency, ...
                         scenario1.txHeight, scenario1.rxHeight);

% Okumura-Hata模型（城市）
loss1_hata = okumuraHataModel(d1, scenario1.frequency, ...
                              scenario1.txHeight, scenario1.rxHeight, ...
                              scenario1.environment);

% Log-Distance模型（n=3.0，典型城市环境）
L0 = freeSpacePathLoss(0.001, scenario1.frequency);  % 参考距离1m处的损耗
loss1_logdist = logDistanceModel(d1, 3.0, 0.001, L0);

% 绘制场景1对比图
figure('Name', 'Scene 1 Comparison', 'Position', [100, 100, 800, 600]);
plot(d1, loss1_fs, 'b-', 'LineWidth', 1.5, 'DisplayName', '自由空间');
hold on;
plot(d1, loss1_2ray, 'r--', 'LineWidth', 1.5, 'DisplayName', '双射线');
plot(d1, loss1_hata, 'g-.', 'LineWidth', 2, 'DisplayName', 'Okumura-Hata');
plot(d1, loss1_logdist, 'm:', 'LineWidth', 1.5, 'DisplayName', 'Log-Distance (n=3.0)');
grid on;
xlabel('距离 (km)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title(['电波传播模型对比 - ', scenario1.name], 'FontSize', 14);
legend('Location', 'northwest', 'FontSize', 10);

% 保存场景1图表
figPath1 = '../../docs/figures/urban_900MHz_comparison.png';
if ~exist('../../docs/figures', 'dir')
    mkdir('../../docs/figures');
end
saveas(gcf, figPath1);
fprintf('场景1图表已保存：%s\n\n', figPath1);

%% 场景2分析

fprintf('分析场景2：%s\n', scenario2.name);
fprintf('频率：%d MHz\n', scenario2.frequency);
fprintf('基站高度：%.1f m，移动台高度：%.1f m\n', ...
        scenario2.txHeight, scenario2.rxHeight);

% 计算各模型路径损耗
d2 = scenario2.distances;

% 自由空间模型
loss2_fs = freeSpacePathLoss(d2, scenario2.frequency);

% 双射线模型
loss2_2ray = twoRayModel(d2, scenario2.frequency, ...
                         scenario2.txHeight, scenario2.rxHeight);

% COST 231-Hata模型（郊区）
loss2_cost231 = cost231HataModel(d2, scenario2.frequency, ...
                                 scenario2.txHeight, scenario2.rxHeight, ...
                                 scenario2.environment);

% Okumura-Hata模型（郊区，用于比较）
loss2_hata = okumuraHataModel(d2, scenario2.frequency, ...
                              scenario2.txHeight, scenario2.rxHeight, ...
                              scenario2.environment);

% Log-Distance模型（n=3.2，典型郊区环境）
L0 = freeSpacePathLoss(0.001, scenario2.frequency);
loss2_logdist = logDistanceModel(d2, 3.2, 0.001, L0);

% 绘制场景2对比图
figure('Name', 'Scene 2 Comparison', 'Position', [150, 150, 800, 600]);
plot(d2, loss2_fs, 'b-', 'LineWidth', 1.5, 'DisplayName', '自由空间');
hold on;
plot(d2, loss2_2ray, 'r--', 'LineWidth', 1.5, 'DisplayName', '双射线');
plot(d2, loss2_cost231, 'g-.', 'LineWidth', 2, 'DisplayName', 'COST 231-Hata');
plot(d2, loss2_hata, 'k:', 'LineWidth', 1.5, 'DisplayName', 'Okumura-Hata');
plot(d2, loss2_logdist, 'm:', 'LineWidth', 1.5, 'DisplayName', 'Log-Distance (n=3.2)');
grid on;
xlabel('距离 (km)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title(['电波传播模型对比 - ', scenario2.name], 'FontSize', 14);
legend('Location', 'northwest', 'FontSize', 10);

% 保存场景2图表
figPath2 = '../../docs/figures/suburban_1800MHz_comparison.png';
saveas(gcf, figPath2);
fprintf('场景2图表已保存：%s\n\n', figPath2);

%% 环境类型对比分析

fprintf('分析不同环境类型的影响\n');

d_env = 1:0.5:15;  % km
freq_env = 900;    % MHz

% 计算不同环境的损耗
loss_urban = okumuraHataModel(d_env, freq_env, 30, 1.5, 'urban');
loss_suburban = okumuraHataModel(d_env, freq_env, 30, 1.5, 'suburban');
loss_rural = okumuraHataModel(d_env, freq_env, 30, 1.5, 'rural');

% 绘制环境对比图
figure('Name', 'Environment Comparison', 'Position', [200, 200, 800, 600]);
plot(d_env, loss_urban, 'r-', 'LineWidth', 2, 'DisplayName', '城市');
hold on;
plot(d_env, loss_suburban, 'g--', 'LineWidth', 2, 'DisplayName', '郊区');
plot(d_env, loss_rural, 'b-.', 'LineWidth', 2, 'DisplayName', '农村');
grid on;
xlabel('距离 (km)', 'FontSize', 12);
ylabel('路径损耗 (dB)', 'FontSize', 12);
title('Okumura-Hata模型 - 不同环境对比 (900 MHz)', 'FontSize', 14);
legend('Location', 'northwest', 'FontSize', 11);

% 保存环境对比图
figPath3 = '../../docs/figures/environment_comparison.png';
saveas(gcf, figPath3);
fprintf('环境对比图已保存：%s\n\n', figPath3);

%% 保存分析结果数据

results.scenario1 = struct('distances', d1, ...
                           'freeSpace', loss1_fs, ...
                           'twoRay', loss1_2ray, ...
                           'hata', loss1_hata, ...
                           'logDistance', loss1_logdist);

results.scenario2 = struct('distances', d2, ...
                           'freeSpace', loss2_fs, ...
                           'twoRay', loss2_2ray, ...
                           'cost231', loss2_cost231, ...
                           'hata', loss2_hata, ...
                           'logDistance', loss2_logdist);

results.environment = struct('distances', d_env, ...
                            'urban', loss_urban, ...
                            'suburban', loss_suburban, ...
                            'rural', loss_rural);

% 保存结果到MAT文件
resultsPath = '../../docs/results/comparison_results.mat';
if ~exist('../../docs/results', 'dir')
    mkdir('../../docs/results');
end
save(resultsPath, 'results');
fprintf('分析结果已保存：%s\n\n', resultsPath);

%% 统计分析

fprintf('==============================================\n');
fprintf('统计分析结果\n');
fprintf('==============================================\n\n');

% 场景1：在5km处各模型的差异
idx_5km = find(abs(d1 - 5) < 0.01);
fprintf('场景1 - 5km处的路径损耗：\n');
fprintf('  自由空间：%.2f dB\n', loss1_fs(idx_5km));
fprintf('  双射线：%.2f dB\n', loss1_2ray(idx_5km));
fprintf('  Okumura-Hata：%.2f dB\n', loss1_hata(idx_5km));
fprintf('  Log-Distance：%.2f dB\n\n', loss1_logdist(idx_5km));

% 场景2：在10km处各模型的差异
idx_10km = find(abs(d2 - 10) < 0.01);
fprintf('场景2 - 10km处的路径损耗：\n');
fprintf('  自由空间：%.2f dB\n', loss2_fs(idx_10km));
fprintf('  双射线：%.2f dB\n', loss2_2ray(idx_10km));
fprintf('  COST 231-Hata：%.2f dB\n', loss2_cost231(idx_10km));
fprintf('  Okumura-Hata：%.2f dB\n', loss2_hata(idx_10km));
fprintf('  Log-Distance：%.2f dB\n\n', loss2_logdist(idx_10km));

fprintf('==============================================\n');
fprintf('分析完成！\n');
fprintf('==============================================\n');
