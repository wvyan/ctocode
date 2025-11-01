%% P618_link_budget_example - ITU-R P.618 卫星链路预算计算示例
%
% 详细说明:
%   本示例演示如何使用P618_earth_space函数进行端到端的卫星通信
%   链路预算计算。展示了不同频段、气候条件和系统配置下的链路性能
%   分析,包括链路余量计算、可用性评估和衰减统计分布。
%
% 示例场景:
%   1. Ku波段直播卫星(DBS)链路 - 北京接收站
%   2. Ka波段宽带卫星通信 - 热带海洋环境
%   3. 链路余量分析和可用性评估
%   4. 衰减统计分布曲线
%
% 运行方法:
%   直接在MATLAB中运行本脚本
%
% 作者: ITU-R模型应用示例
% 日期: 2024-11-01
% 版本: 1.0

clear; close all; clc;

fprintf('========================================\n');
fprintf('ITU-R P.618 卫星链路预算计算示例\n');
fprintf('========================================\n\n');

%% 场景1: Ku波段直播卫星(DBS)链路 - 北京接收站
fprintf('场景1: Ku波段直播卫星(DBS)链路\n');
fprintf('----------------------------------------\n');

% 地球站参数
station1.name = '北京接收站';
station1.latitude = 39.9;      % 北纬39.9度
station1.longitude = 116.4;    % 东经116.4度
station1.height = 50;          % 海拔50米

% 链路参数
link1.frequency = 12.25;       % Ku波段下行频率 (GHz)
link1.elevation = 42;          % 仰角 (度)
link1.polarization = 'C';      % 圆极化

% 发射端参数
tx1.EIRP = 55;                 % 等效全向辐射功率 (dBW)
tx1.satelliteLon = 110.5;      % 卫星位置: 东经110.5度

% 接收端参数
rx1.antennaGain = 38.5;        % 天线增益 (dBi)
rx1.antennaDiameter = 0.6;     % 天线直径 (米)
rx1.systemNoise = 1.2;         % 系统噪声系数 (dB)
rx1.systemTemp = 150;          % 系统噪声温度 (K)

% 所需信噪比
required1.CNR = 10.5;          % 所需载噪比 (dB)
required1.availability = 99.7; % 所需可用性 (%)
required1.timePercent = 100 - required1.availability; % 时间百分比

% 气象参数(使用典型值,也可以使用默认值)
meteo1.temperature = 288;      % 地表温度 (K)
meteo1.pressure = 1013;        % 大气压 (hPa)
meteo1.waterVapor = 7.5;       % 水汽密度 (g/m³)

% 计算自由空间损耗
c = 2.998e8;  % 光速 (m/s)
distance1 = 38000;  % 地球静止轨道距离约38000 km (简化)
FSL1 = 20*log10(distance1*1e3) + 20*log10(link1.frequency*1e9) + 20*log10(4*pi/c);

fprintf('链路参数:\n');
fprintf('  频率: %.2f GHz\n', link1.frequency);
fprintf('  仰角: %.1f 度\n', link1.elevation);
fprintf('  极化: %s\n', link1.polarization);
fprintf('  自由空间损耗: %.2f dB\n', FSL1);
fprintf('\n');

% 计算大气衰减
opts1 = struct('temperature', meteo1.temperature, ...
               'pressure', meteo1.pressure, ...
               'waterVapor', meteo1.waterVapor, ...
               'polarization', link1.polarization);

[A_total1, comp1] = P618_earth_space(link1.frequency, link1.elevation, ...
                                     station1.latitude, station1.longitude, ...
                                     station1.height, required1.timePercent, opts1);

fprintf('大气衰减分量 (%.2f%% 时间百分比):\n', required1.timePercent);
fprintf('  气体衰减: %.2f dB\n', comp1.gaseous);
fprintf('  云雾衰减: %.2f dB\n', comp1.cloud);
fprintf('  降雨衰减: %.2f dB\n', comp1.rain);
fprintf('  闪烁衰减: %.2f dB\n', comp1.scintillation);
fprintf('  总衰减:   %.2f dB\n', A_total1);
fprintf('\n');

% 链路预算计算
received1 = tx1.EIRP - FSL1 + rx1.antennaGain - A_total1;
G_T1 = rx1.antennaGain - 10*log10(rx1.systemTemp);
CNR1 = received1 + 228.6 + G_T1 - 10*log10(link1.frequency*1e9);

margin1 = CNR1 - required1.CNR;

fprintf('链路预算结果:\n');
fprintf('  接收功率: %.2f dBW\n', received1);
fprintf('  品质因数(G/T): %.2f dB/K\n', G_T1);
fprintf('  载噪比(C/N): %.2f dB\n', CNR1);
fprintf('  所需C/N: %.2f dB\n', required1.CNR);
fprintf('  链路余量: %.2f dB\n', margin1);
fprintf('\n');

if margin1 > 0
    fprintf('✓ 链路余量为正, 可用性满足要求 (%.1f%%)\n\n', required1.availability);
else
    fprintf('✗ 链路余量不足, 需要调整系统参数\n\n');
end

%% 场景2: Ka波段宽带卫星通信 - 热带海洋环境
fprintf('场景2: Ka波段宽带卫星通信链路\n');
fprintf('----------------------------------------\n');

% 地球站参数(新加坡附近海域)
station2.name = '热带海洋站';
station2.latitude = 1.3;       % 北纬1.3度(接近赤道)
station2.longitude = 103.8;    % 东经103.8度
station2.height = 10;          % 海拔10米

% 链路参数
link2.frequency = 20.2;        % Ka波段下行频率 (GHz)
link2.elevation = 55;          % 较高仰角 (度)
link2.polarization = 'V';      % 垂直极化

% 发射端参数
tx2.EIRP = 58;                 % 等效全向辐射功率 (dBW)

% 接收端参数
rx2.antennaGain = 42.0;        % 天线增益 (dBi)
rx2.antennaDiameter = 1.2;     % 天线直径 (米)
rx2.systemTemp = 200;          % 系统噪声温度 (K)

% 所需信噪比
required2.CNR = 12.0;          % 所需载噪比 (dB)
required2.availability = 99.5; % 所需可用性 (%)
required2.timePercent = 100 - required2.availability;

% 热带高降雨率环境
meteo2.temperature = 300;      % 27°C
meteo2.waterVapor = 18;        % 高湿度
meteo2.rainRate = 60;          % 强降雨 (mm/h)
meteo2.liquidWater = 1.2;      % 较高液态水含量

% 计算自由空间损耗
distance2 = 38000;
FSL2 = 20*log10(distance2*1e3) + 20*log10(link2.frequency*1e9) + 20*log10(4*pi/c);

fprintf('链路参数:\n');
fprintf('  频率: %.2f GHz (Ka波段)\n', link2.frequency);
fprintf('  仰角: %.1f 度\n', link2.elevation);
fprintf('  环境: 热带高降雨\n');
fprintf('  自由空间损耗: %.2f dB\n', FSL2);
fprintf('\n');

% 计算大气衰减
opts2 = struct('temperature', meteo2.temperature, ...
               'waterVapor', meteo2.waterVapor, ...
               'rainRate', meteo2.rainRate, ...
               'liquidWater', meteo2.liquidWater, ...
               'polarization', link2.polarization);

[A_total2, comp2] = P618_earth_space(link2.frequency, link2.elevation, ...
                                     station2.latitude, station2.longitude, ...
                                     station2.height, required2.timePercent, opts2);

fprintf('大气衰减分量 (%.2f%% 时间百分比):\n', required2.timePercent);
fprintf('  气体衰减: %.2f dB\n', comp2.gaseous);
fprintf('  云雾衰减: %.2f dB\n', comp2.cloud);
fprintf('  降雨衰减: %.2f dB (主要分量)\n', comp2.rain);
fprintf('  闪烁衰减: %.2f dB\n', comp2.scintillation);
fprintf('  总衰减:   %.2f dB\n', A_total2);
fprintf('\n');

% 链路预算计算
received2 = tx2.EIRP - FSL2 + rx2.antennaGain - A_total2;
G_T2 = rx2.antennaGain - 10*log10(rx2.systemTemp);
CNR2 = received2 + 228.6 + G_T2 - 10*log10(link2.frequency*1e9);

margin2 = CNR2 - required2.CNR;

fprintf('链路预算结果:\n');
fprintf('  接收功率: %.2f dBW\n', received2);
fprintf('  品质因数(G/T): %.2f dB/K\n', G_T2);
fprintf('  载噪比(C/N): %.2f dB\n', CNR2);
fprintf('  所需C/N: %.2f dB\n', required2.CNR);
fprintf('  链路余量: %.2f dB\n', margin2);
fprintf('\n');

if margin2 > 0
    fprintf('✓ 链路余量为正, 可用性满足要求 (%.1f%%)\n\n', required2.availability);
else
    fprintf('✗ 链路余量不足, 需要增加功率或天线增益\n\n');
end

%% 场景3: 衰减统计分布分析
fprintf('场景3: 衰减统计分布分析\n');
fprintf('----------------------------------------\n');

% 使用场景1的参数,计算多个时间百分比的衰减
p_array = [0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 20];

fprintf('计算不同时间百分比的衰减分布...\n');

[A_dist, comp_dist] = P618_earth_space(link1.frequency, link1.elevation, ...
                                       station1.latitude, station1.longitude, ...
                                       station1.height, p_array, opts1);

fprintf('\n时间百分比  总衰减  气体  云雾  降雨  闪烁\n');
fprintf('   (%%)      (dB)   (dB)  (dB)  (dB)  (dB)\n');
fprintf('------------------------------------------------\n');
for i = 1:length(p_array)
    fprintf('%7.3f  %7.2f  %5.2f %5.2f %5.2f %5.2f\n', ...
            p_array(i), A_dist(i), comp_dist.gaseous, comp_dist.cloud, ...
            comp_dist.rain(i), comp_dist.scintillation(i));
end
fprintf('\n');

%% 图形绘制
fprintf('生成图形...\n\n');

% 图1: 衰减累积分布曲线
figure('Name', '衰减累积分布', 'Position', [100, 500, 800, 600]);

subplot(2,2,1);
loglog(A_dist, p_array, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
grid on;
xlabel('总衰减 (dB)', 'FontSize', 12);
ylabel('超过时间百分比 (%)', 'FontSize', 12);
title(sprintf('总衰减累积分布 - %s\nf = %.2f GHz, El = %.0f°', ...
      station1.name, link1.frequency, link1.elevation), 'FontSize', 13);
xlim([min(A_dist)*0.8, max(A_dist)*1.2]);
ylim([min(p_array)*0.5, max(p_array)*2]);

% 标注关键点
hold on;
idx_001 = find(p_array == 0.01);
if ~isempty(idx_001)
    plot(A_dist(idx_001), p_array(idx_001), 'ro', 'MarkerSize', 10, 'LineWidth', 2);
    text(A_dist(idx_001)*1.1, p_array(idx_001), ...
         sprintf('  0.01%% = %.2f dB', A_dist(idx_001)), 'FontSize', 10);
end
hold off;

% 图2: 各衰减分量对比
subplot(2,2,2);
bar_data = [comp_dist.gaseous, comp_dist.cloud, comp_dist.rain(idx_001), comp_dist.scintillation(idx_001)];
bar_colors = [0.2 0.6 0.8; 0.6 0.6 0.6; 0.8 0.2 0.2; 0.9 0.7 0.3];
b = bar(bar_data, 'FaceColor', 'flat');
b.CData = bar_colors;
set(gca, 'XTickLabel', {'气体', '云雾', '降雨', '闪烁'});
ylabel('衰减 (dB)', 'FontSize', 12);
title(sprintf('衰减分量组成 (0.01%% 时间)'), 'FontSize', 13);
grid on;

% 在柱子上标注数值
hold on;
for i = 1:length(bar_data)
    text(i, bar_data(i) + 0.1, sprintf('%.2f', bar_data(i)), ...
         'HorizontalAlignment', 'center', 'FontSize', 10, 'FontWeight', 'bold');
end
hold off;

% 图3: 降雨衰减随时间百分比变化
subplot(2,2,3);
semilogx(p_array, comp_dist.rain, 'r-s', 'LineWidth', 2, 'MarkerSize', 6);
grid on;
xlabel('时间百分比 (%)', 'FontSize', 12);
ylabel('降雨衰减 (dB)', 'FontSize', 12);
title('降雨衰减统计分布', 'FontSize', 13);
xlim([min(p_array)*0.8, max(p_array)*1.2]);

% 图4: 链路余量分析
subplot(2,2,4);
CNR_dist = zeros(size(A_dist));
margin_dist = zeros(size(A_dist));
for i = 1:length(A_dist)
    received_i = tx1.EIRP - FSL1 + rx1.antennaGain - A_dist(i);
    CNR_dist(i) = received_i + 228.6 + G_T1 - 10*log10(link1.frequency*1e9);
    margin_dist(i) = CNR_dist(i) - required1.CNR;
end

semilogx(p_array, margin_dist, 'g-^', 'LineWidth', 2, 'MarkerSize', 6);
hold on;
semilogx([min(p_array), max(p_array)], [0, 0], 'r--', 'LineWidth', 1.5);
grid on;
xlabel('时间百分比 (%)', 'FontSize', 12);
ylabel('链路余量 (dB)', 'FontSize', 12);
title(sprintf('链路余量 vs 时间百分比\n(所需C/N = %.1f dB)', required1.CNR), 'FontSize', 13);
xlim([min(p_array)*0.8, max(p_array)*1.2]);
legend('链路余量', '零余量线', 'Location', 'best');
hold off;

% 图5: 两个场景对比
figure('Name', '多场景对比', 'Position', [150, 100, 1000, 500]);

% 场景2的衰减分布
[A_dist2, ~] = P618_earth_space(link2.frequency, link2.elevation, ...
                                 station2.latitude, station2.longitude, ...
                                 station2.height, p_array, opts2);

subplot(1,2,1);
loglog(A_dist, p_array, 'b-o', 'LineWidth', 2.5, 'MarkerSize', 7, 'DisplayName', ...
       sprintf('场景1: Ku波段 (%.1f GHz)', link1.frequency));
hold on;
loglog(A_dist2, p_array, 'r-s', 'LineWidth', 2.5, 'MarkerSize', 7, 'DisplayName', ...
       sprintf('场景2: Ka波段 (%.1f GHz)', link2.frequency));
grid on;
xlabel('总衰减 (dB)', 'FontSize', 12);
ylabel('超过时间百分比 (%)', 'FontSize', 12);
title('不同频段和气候条件的衰减对比', 'FontSize', 13);
legend('Location', 'best', 'FontSize', 11);
xlim([min([A_dist; A_dist2])*0.8, max([A_dist; A_dist2])*1.2]);
hold off;

subplot(1,2,2);
comp_names = {'气体', '云雾', '降雨', '闪烁'};
comp1_values = [comp1.gaseous, comp1.cloud, comp1.rain, comp1.scintillation];
comp2_values = [comp2.gaseous, comp2.cloud, comp2.rain, comp2.scintillation];

x_pos = 1:4;
bar_width = 0.35;
b1 = bar(x_pos - bar_width/2, comp1_values, bar_width, 'DisplayName', '场景1 (Ku, 温带)');
hold on;
b2 = bar(x_pos + bar_width/2, comp2_values, bar_width, 'DisplayName', '场景2 (Ka, 热带)');
set(gca, 'XTickLabel', comp_names);
ylabel('衰减 (dB)', 'FontSize', 12);
title('各衰减分量对比 (设计时间百分比)', 'FontSize', 13);
legend('Location', 'best', 'FontSize', 11);
grid on;
hold off;

fprintf('========================================\n');
fprintf('链路预算计算完成!\n');
fprintf('========================================\n\n');

fprintf('总结:\n');
fprintf('场景1 (Ku波段, 温带): 链路余量 = %.2f dB\n', margin1);
fprintf('场景2 (Ka波段, 热带): 链路余量 = %.2f dB\n', margin2);
fprintf('\n主要观察:\n');
fprintf('1. Ka波段气体衰减 (%.2f dB) 显著大于Ku波段 (%.2f dB)\n', ...
        comp2.gaseous, comp1.gaseous);
fprintf('2. 热带降雨衰减 (%.2f dB) 是温带 (%.2f dB) 的 %.1f 倍\n', ...
        comp2.rain, comp1.rain, comp2.rain/comp1.rain);
fprintf('3. 衰减随时间百分比增加而快速递减,符合统计规律\n');
fprintf('4. 链路设计需根据业务可用性要求选择合适的余量\n');
fprintf('\n');
