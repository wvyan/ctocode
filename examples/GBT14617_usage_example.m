%% GB/T 14617 短波传播预测示例
% 本脚本演示如何使用 gbt14617_shortwave 函数进行短波传播预测
%
% 包含以下示例：
% 1. 基本预测：单个频率的传播特性
% 2. 频率扫描：找出最佳工作频率
% 3. 时间变化：分析一天中的传播特性变化
% 4. 太阳活动影响：比较不同太阳活动水平的影响
% 5. 长距离传播：跨洲际链路预测
%
% 作者：项目团队
% 日期：2024-01-15
% 版本：1.0

clear; close all; clc;

%% 示例 1：基本预测 - 北京到上海链路

fprintf('========================================\n');
fprintf('示例 1：基本短波传播预测\n');
fprintf('========================================\n\n');

% 定义发射点（北京）
tx.lat = 39.9;
tx.lon = 116.4;
fprintf('发射点：北京 (%.1f°N, %.1f°E)\n', tx.lat, tx.lon);

% 定义接收点（上海）
rx.lat = 31.2;
rx.lon = 121.5;
fprintf('接收点：上海 (%.1f°N, %.1f°E)\n', rx.lat, rx.lon);

% 定义时间（2024年1月15日，UTC 04:00，即北京时间 12:00）
dt.year = 2024;
dt.month = 1;
dt.day = 15;
dt.hour = 4;
fprintf('时间：%04d-%02d-%02d %02d:00 UTC\n', dt.year, dt.month, dt.day, dt.hour);

% 定义太阳活动参数（中等太阳活动）
solar.SSN = 80;
fprintf('太阳黑子数（SSN）：%d\n', solar.SSN);

% 定义工作频率
freq = 10.0;  % MHz
fprintf('工作频率：%.1f MHz\n\n', freq);

% 执行预测
results = gbt14617_shortwave(tx, rx, freq, dt, solar);

% 显示结果
fprintf('--- 路径信息 ---\n');
fprintf('大圆距离：%.1f km\n', results.pathInfo.distance);
fprintf('发射方位角：%.1f 度\n', results.pathInfo.azimuth);
fprintf('预测跳数：%d 跳\n', results.pathInfo.hops);
fprintf('路径中点：(%.2f°N, %.2f°E)\n\n', ...
    results.pathInfo.midpoint.lat, results.pathInfo.midpoint.lon);

fprintf('--- 电离层参数 ---\n');
fprintf('F2 层临界频率（f0F2）：%.2f MHz\n', results.ionospheric.f0F2);
fprintf('虚高：%.0f km\n', results.ionospheric.virtualHeight);
fprintf('最高可用频率（MUF）：%.2f MHz\n', results.ionospheric.MUF);
fprintf('最佳工作频率（FOT）：%.2f MHz\n', results.ionospheric.FOT);
fprintf('最低可用频率（LOF）：%.2f MHz\n', results.ionospheric.LOF);
fprintf('白天/夜间：%s\n\n', iif(results.ionospheric.isDaytime, '白天', '夜间'));

fprintf('--- 传播损耗 ---\n');
fprintf('自由空间损耗：%.1f dB\n', results.propagation.freeSpaceLoss);
fprintf('电离层吸收损耗：%.1f dB\n', results.propagation.absorptionLoss);
fprintf('总传播损耗：%.1f dB\n\n', results.propagation.totalLoss);

fprintf('--- 性能指标 ---\n');
fprintf('接收功率：%.1f dBW\n', results.performance.rxPower);
fprintf('场强：%.1f dBµV/m\n', results.performance.fieldStrength);
fprintf('信噪比：%.1f dB\n', results.performance.SNR);
fprintf('链路可用度：%.1f%%\n', results.performance.availability * 100);
fprintf('频率可用性：%s\n\n', iif(results.performance.usable, '可用', '不可用'));

% 显示警告信息
if ~isempty(results.warnings)
    fprintf('--- 警告信息 ---\n');
    for i = 1:length(results.warnings)
        fprintf('%s\n', results.warnings{i});
    end
    fprintf('\n');
end

%% 示例 2：频率扫描 - 寻找最佳工作频率

fprintf('========================================\n');
fprintf('示例 2：频率扫描分析\n');
fprintf('========================================\n\n');

% 定义频率扫描范围
freqs = 5:0.5:25;  % 5-25 MHz，步进 0.5 MHz
fprintf('扫描频率范围：%.1f - %.1f MHz（步进 %.1f MHz）\n\n', ...
    min(freqs), max(freqs), freqs(2) - freqs(1));

% 执行频率扫描
fprintf('正在执行频率扫描...\n');
resultsScan = gbt14617_shortwave(tx, rx, freqs, dt, solar);
fprintf('扫描完成！\n\n');

% 提取结果用于绘图
nFreqs = length(freqs);
freeSpaceLoss = zeros(nFreqs, 1);
absorptionLoss = zeros(nFreqs, 1);
totalLoss = zeros(nFreqs, 1);
SNR = zeros(nFreqs, 1);
availability = zeros(nFreqs, 1);
usable = false(nFreqs, 1);

for i = 1:nFreqs
    freeSpaceLoss(i) = resultsScan.propagation{i}.freeSpaceLoss;
    absorptionLoss(i) = resultsScan.propagation{i}.absorptionLoss;
    totalLoss(i) = resultsScan.propagation{i}.totalLoss;
    SNR(i) = resultsScan.performance{i}.SNR;
    availability(i) = resultsScan.performance{i}.availability;
    usable(i) = resultsScan.performance{i}.usable;
end

% 绘制频率扫描结果
figure('Name', '频率扫描结果', 'Position', [100, 100, 1200, 800]);

% 子图 1：传播损耗
subplot(2, 2, 1);
plot(freqs, freeSpaceLoss, 'b-', 'LineWidth', 1.5, 'DisplayName', '自由空间损耗');
hold on;
plot(freqs, absorptionLoss, 'r-', 'LineWidth', 1.5, 'DisplayName', '吸收损耗');
plot(freqs, totalLoss, 'k-', 'LineWidth', 2, 'DisplayName', '总损耗');
hold off;
grid on;
xlabel('频率 (MHz)');
ylabel('损耗 (dB)');
title('传播损耗随频率变化');
legend('Location', 'best');
set(gca, 'FontSize', 10);

% 子图 2：信噪比
subplot(2, 2, 2);
plot(freqs, SNR, 'g-', 'LineWidth', 2);
hold on;
plot([min(freqs), max(freqs)], [10, 10], 'r--', 'LineWidth', 1, ...
    'DisplayName', '最低要求 (10 dB)');
hold off;
grid on;
xlabel('频率 (MHz)');
ylabel('信噪比 (dB)');
title('信噪比随频率变化');
legend('SNR', '最低要求', 'Location', 'best');
set(gca, 'FontSize', 10);

% 子图 3：可用度
subplot(2, 2, 3);
plot(freqs, availability * 100, 'b-', 'LineWidth', 2);
hold on;
% 标记 LOF、FOT、MUF
LOF = resultsScan.ionospheric.LOF;
FOT = resultsScan.ionospheric.FOT;
MUF = resultsScan.ionospheric.MUF;
plot([LOF, LOF], [0, 100], 'r--', 'LineWidth', 1.5, 'DisplayName', 'LOF');
plot([FOT, FOT], [0, 100], 'g--', 'LineWidth', 1.5, 'DisplayName', 'FOT');
plot([MUF, MUF], [0, 100], 'm--', 'LineWidth', 1.5, 'DisplayName', 'MUF');
hold off;
grid on;
xlabel('频率 (MHz)');
ylabel('可用度 (%)');
title('链路可用度随频率变化');
legend('可用度', sprintf('LOF = %.1f MHz', LOF), ...
    sprintf('FOT = %.1f MHz', FOT), sprintf('MUF = %.1f MHz', MUF), ...
    'Location', 'best');
ylim([0, 105]);
set(gca, 'FontSize', 10);

% 子图 4：可用频率范围
subplot(2, 2, 4);
usableIdx = find(usable);
if ~isempty(usableIdx)
    plot(freqs(usableIdx), ones(size(usableIdx)), 'go', ...
        'MarkerSize', 8, 'MarkerFaceColor', 'g', 'DisplayName', '可用');
    hold on;
end
notUsableIdx = find(~usable);
if ~isempty(notUsableIdx)
    plot(freqs(notUsableIdx), ones(size(notUsableIdx)), 'rx', ...
        'MarkerSize', 8, 'LineWidth', 2, 'DisplayName', '不可用');
end
hold off;
grid on;
xlabel('频率 (MHz)');
ylim([0.5, 1.5]);
set(gca, 'YTick', []);
title('频率可用性分布');
legend('Location', 'best');
set(gca, 'FontSize', 10);

% 保存图形
saveas(gcf, '../docs/figures/GBT14617_frequency_scan.png');
fprintf('频率扫描图已保存至 docs/figures/GBT14617_frequency_scan.png\n\n');

% 找出最佳频率
[maxAvailability, bestIdx] = max(availability);
bestFreq = freqs(bestIdx);
fprintf('推荐工作频率：%.1f MHz（可用度 %.1f%%）\n\n', ...
    bestFreq, maxAvailability * 100);

%% 示例 3：24小时传播特性变化

fprintf('========================================\n');
fprintf('示例 3：24小时传播特性变化\n');
fprintf('========================================\n\n');

% 定义时间序列（每小时一个点）
hours = 0:23;
nHours = length(hours);

% 初始化结果数组
MUF_24h = zeros(nHours, 1);
LOF_24h = zeros(nHours, 1);
FOT_24h = zeros(nHours, 1);
totalLoss_24h = zeros(nHours, 1);
SNR_24h = zeros(nHours, 1);

% 固定频率
freq_fixed = 12.0;  % MHz

fprintf('计算 24 小时传播特性（频率：%.1f MHz）...\n', freq_fixed);

% 循环计算每个小时
for i = 1:nHours
    dt_hour = dt;
    dt_hour.hour = hours(i);
    
    results_hour = gbt14617_shortwave(tx, rx, freq_fixed, dt_hour, solar);
    
    MUF_24h(i) = results_hour.ionospheric.MUF;
    LOF_24h(i) = results_hour.ionospheric.LOF;
    FOT_24h(i) = results_hour.ionospheric.FOT;
    totalLoss_24h(i) = results_hour.propagation.totalLoss;
    SNR_24h(i) = results_hour.performance.SNR;
end

fprintf('计算完成！\n\n');

% 绘制 24 小时变化图
figure('Name', '24小时传播特性变化', 'Position', [150, 150, 1200, 800]);

% 子图 1：MUF/LOF/FOT 变化
subplot(3, 1, 1);
plot(hours, MUF_24h, 'r-', 'LineWidth', 2, 'DisplayName', 'MUF');
hold on;
plot(hours, FOT_24h, 'g-', 'LineWidth', 2, 'DisplayName', 'FOT');
plot(hours, LOF_24h, 'b-', 'LineWidth', 2, 'DisplayName', 'LOF');
plot(hours, ones(size(hours)) * freq_fixed, 'k--', 'LineWidth', 1.5, ...
    'DisplayName', sprintf('工作频率 (%.1f MHz)', freq_fixed));
hold off;
grid on;
xlabel('UTC 时间 (小时)');
ylabel('频率 (MHz)');
title('电离层参数 24 小时变化');
legend('Location', 'best');
set(gca, 'FontSize', 10);
xlim([0, 23]);

% 子图 2：传播损耗变化
subplot(3, 1, 2);
plot(hours, totalLoss_24h, 'b-', 'LineWidth', 2);
grid on;
xlabel('UTC 时间 (小时)');
ylabel('总损耗 (dB)');
title('传播损耗 24 小时变化');
set(gca, 'FontSize', 10);
xlim([0, 23]);

% 子图 3：信噪比变化
subplot(3, 1, 3);
plot(hours, SNR_24h, 'g-', 'LineWidth', 2);
hold on;
plot([0, 23], [10, 10], 'r--', 'LineWidth', 1, 'DisplayName', '最低要求');
hold off;
grid on;
xlabel('UTC 时间 (小时)');
ylabel('信噪比 (dB)');
title('信噪比 24 小时变化');
legend('SNR', '最低要求 (10 dB)', 'Location', 'best');
set(gca, 'FontSize', 10);
xlim([0, 23]);

% 保存图形
saveas(gcf, '../docs/figures/GBT14617_24hour_variation.png');
fprintf('24小时变化图已保存至 docs/figures/GBT14617_24hour_variation.png\n\n');

%% 示例 4：太阳活动影响对比

fprintf('========================================\n');
fprintf('示例 4：太阳活动影响分析\n');
fprintf('========================================\n\n');

% 定义不同的太阳活动水平
solar_low.SSN = 20;
solar_med.SSN = 80;
solar_high.SSN = 150;

fprintf('比较不同太阳活动水平的影响：\n');
fprintf('  低太阳活动：SSN = %d\n', solar_low.SSN);
fprintf('  中等太阳活动：SSN = %d\n', solar_med.SSN);
fprintf('  高太阳活动：SSN = %d\n\n', solar_high.SSN);

% 频率扫描
freqs_solar = 5:1:25;
nFreqs_solar = length(freqs_solar);

% 计算三种情况
fprintf('正在计算...\n');
results_low = gbt14617_shortwave(tx, rx, freqs_solar, dt, solar_low);
results_med = gbt14617_shortwave(tx, rx, freqs_solar, dt, solar_med);
results_high = gbt14617_shortwave(tx, rx, freqs_solar, dt, solar_high);
fprintf('计算完成！\n\n');

% 提取可用度数据
avail_low = zeros(nFreqs_solar, 1);
avail_med = zeros(nFreqs_solar, 1);
avail_high = zeros(nFreqs_solar, 1);

for i = 1:nFreqs_solar
    avail_low(i) = results_low.performance{i}.availability;
    avail_med(i) = results_med.performance{i}.availability;
    avail_high(i) = results_high.performance{i}.availability;
end

% 绘图
figure('Name', '太阳活动影响', 'Position', [200, 200, 1000, 600]);

% 可用度对比
subplot(1, 2, 1);
plot(freqs_solar, avail_low * 100, 'b-', 'LineWidth', 2, ...
    'DisplayName', sprintf('低活动 (SSN=%d)', solar_low.SSN));
hold on;
plot(freqs_solar, avail_med * 100, 'g-', 'LineWidth', 2, ...
    'DisplayName', sprintf('中等活动 (SSN=%d)', solar_med.SSN));
plot(freqs_solar, avail_high * 100, 'r-', 'LineWidth', 2, ...
    'DisplayName', sprintf('高活动 (SSN=%d)', solar_high.SSN));
hold off;
grid on;
xlabel('频率 (MHz)');
ylabel('可用度 (%)');
title('不同太阳活动水平下的链路可用度');
legend('Location', 'best');
set(gca, 'FontSize', 10);
ylim([0, 105]);

% MUF 对比
subplot(1, 2, 2);
MUF_values = [results_low.ionospheric.MUF, ...
              results_med.ionospheric.MUF, ...
              results_high.ionospheric.MUF];
SSN_values = [solar_low.SSN, solar_med.SSN, solar_high.SSN];
bar(SSN_values, MUF_values);
grid on;
xlabel('太阳黑子数（SSN）');
ylabel('MUF (MHz)');
title('MUF 随太阳活动的变化');
set(gca, 'FontSize', 10);

% 保存图形
saveas(gcf, '../docs/figures/GBT14617_solar_activity_effect.png');
fprintf('太阳活动影响图已保存至 docs/figures/GBT14617_solar_activity_effect.png\n\n');

% 显示 MUF 变化
fprintf('MUF 随太阳活动的变化：\n');
fprintf('  低太阳活动 (SSN=%d): MUF = %.2f MHz\n', ...
    solar_low.SSN, results_low.ionospheric.MUF);
fprintf('  中等太阳活动 (SSN=%d): MUF = %.2f MHz\n', ...
    solar_med.SSN, results_med.ionospheric.MUF);
fprintf('  高太阳活动 (SSN=%d): MUF = %.2f MHz\n\n', ...
    solar_high.SSN, results_high.ionospheric.MUF);

%% 示例 5：长距离传播（北京到纽约）

fprintf('========================================\n');
fprintf('示例 5：长距离传播预测\n');
fprintf('========================================\n\n');

% 定义远距离接收点（纽约）
rx_ny.lat = 40.7;
rx_ny.lon = -74.0;
fprintf('发射点：北京 (%.1f°N, %.1f°E)\n', tx.lat, tx.lon);
fprintf('接收点：纽约 (%.1f°N, %.1f°W)\n', rx_ny.lat, abs(rx_ny.lon));

% 使用高太阳活动和较高频率
freq_long = 18.0;  % MHz
fprintf('工作频率：%.1f MHz\n', freq_long);
fprintf('太阳活动：SSN = %d（高）\n\n', solar_high.SSN);

% 执行预测
fprintf('正在计算长距离传播...\n');
results_long = gbt14617_shortwave(tx, rx_ny, freq_long, dt, solar_high);
fprintf('计算完成！\n\n');

% 显示结果
fprintf('--- 路径信息 ---\n');
fprintf('大圆距离：%.0f km\n', results_long.pathInfo.distance);
fprintf('预测跳数：%d 跳\n', results_long.pathInfo.hops);
fprintf('平均单跳距离：%.0f km\n\n', ...
    results_long.pathInfo.distance / results_long.pathInfo.hops);

fprintf('--- 电离层参数 ---\n');
fprintf('MUF：%.2f MHz\n', results_long.ionospheric.MUF);
fprintf('FOT：%.2f MHz\n', results_long.ionospheric.FOT);
fprintf('LOF：%.2f MHz\n\n', results_long.ionospheric.LOF);

fprintf('--- 传播损耗 ---\n');
fprintf('自由空间损耗：%.1f dB\n', results_long.propagation.freeSpaceLoss);
fprintf('吸收损耗：%.1f dB\n', results_long.propagation.absorptionLoss);
fprintf('地面反射损耗：%.1f dB\n', results_long.propagation.groundReflectionLoss);
fprintf('总损耗：%.1f dB\n\n', results_long.propagation.totalLoss);

fprintf('--- 链路性能 ---\n');
fprintf('信噪比：%.1f dB\n', results_long.performance.SNR);
fprintf('可用度：%.1f%%\n', results_long.performance.availability * 100);
fprintf('频率可用性：%s\n\n', iif(results_long.performance.usable, '可用', '不可用'));

% 显示警告
if ~isempty(results_long.warnings)
    fprintf('--- 警告信息 ---\n');
    for i = 1:length(results_long.warnings)
        fprintf('%s\n', results_long.warnings{i});
    end
    fprintf('\n');
end

%% 总结

fprintf('========================================\n');
fprintf('示例演示完成\n');
fprintf('========================================\n\n');

fprintf('本示例演示了 GB/T 14617 短波传播预测模型的主要功能：\n');
fprintf('1. 单频率传播预测\n');
fprintf('2. 多频率扫描分析\n');
fprintf('3. 时间变化特性分析\n');
fprintf('4. 太阳活动影响评估\n');
fprintf('5. 长距离传播预测\n\n');

fprintf('所有图形已保存至 docs/figures/ 目录\n\n');

fprintf('如需了解更多信息，请参考：\n');
fprintf('  - 文档：docs/models/GBT14617_短波传播标准.md\n');
fprintf('  - 函数：matlab/functions/gbt14617_shortwave.m\n');
fprintf('  - 测试：matlab/tests/test_gbt14617_shortwave.m\n\n');

%% 辅助函数

function result = iif(condition, trueValue, falseValue)
% iif - 简单的条件表达式（类似三元运算符）
    if condition
        result = trueValue;
    else
        result = falseValue;
    end
end
