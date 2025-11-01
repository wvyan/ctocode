%% ITU-R P.1546 点对区域预测模型使用示例
% 
% 本脚本演示如何使用 P1546_point_to_area 函数进行传播预测
% 包括城市和郊区环境的覆盖预测、多频率对比、参数影响分析等
%
% 作者：项目团队
% 日期：2024-11-01
% 版本：1.0

%% 清理环境
clear;
close all;
clc;

% 添加函数路径
addpath('../matlab/functions');

%% 示例 1: 城市环境 GSM 900 MHz 基站覆盖预测

fprintf('====== 示例 1: 城市环境 GSM 900 MHz 基站覆盖预测 ======\n\n');

% 系统参数
frequency_gsm = 900;      % MHz
h1_gsm = 30;              % 发射天线高度 (m)
h2_mobile = 1.5;          % 移动台天线高度 (m)
distances_gsm = 0.5:0.5:20;  % 距离范围 (km)

% 城市环境配置
opts_urban.clutter_type = 'Urban';
opts_urban.time_percentage = 50;
opts_urban.location_percentage = 50;

% 计算场强
fprintf('正在计算城市环境 GSM 场强...\n');
[E_urban_50, info_urban] = P1546_point_to_area(frequency_gsm, distances_gsm, ...
                                                 h1_gsm, h2_mobile, opts_urban);

% 计算不同覆盖可靠性的场强
opts_urban_90.clutter_type = 'Urban';
opts_urban_90.time_percentage = 10;
opts_urban_90.location_percentage = 90;

E_urban_90 = P1546_point_to_area(frequency_gsm, distances_gsm, ...
                                  h1_gsm, h2_mobile, opts_urban_90);

% 绘制结果
figure('Name', '示例1: 城市GSM覆盖', 'Position', [100, 100, 900, 600]);

subplot(2, 2, 1);
plot(distances_gsm, E_urban_50, 'b-', 'LineWidth', 2);
hold on;
plot(distances_gsm, E_urban_90, 'r--', 'LineWidth', 2);
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title('城市环境场强随距离变化', 'FontSize', 12, 'FontWeight', 'bold');
legend('50% 时间/50% 位置', '10% 时间/90% 位置', 'Location', 'best');

% 计算覆盖范围（假设接收机灵敏度为 20 dB(μV/m)）
sensitivity = 20;  % dB(μV/m)
coverage_idx_50 = find(E_urban_50 >= sensitivity, 1, 'last');
coverage_idx_90 = find(E_urban_90 >= sensitivity, 1, 'last');

if ~isempty(coverage_idx_50)
    coverage_range_50 = distances_gsm(coverage_idx_50);
    fprintf('50%%/50%% 覆盖范围: %.2f km\n', coverage_range_50);
else
    fprintf('50%%/50%% 覆盖范围: 超出计算范围\n');
end

if ~isempty(coverage_idx_90)
    coverage_range_90 = distances_gsm(coverage_idx_90);
    fprintf('10%%/90%% 覆盖范围: %.2f km\n', coverage_range_90);
else
    fprintf('10%%/90%% 覆盖范围: 超出计算范围\n');
end

% 绘制修正因子分析
subplot(2, 2, 2);
corrections = [mean(info_urban.correction_heff), ...
               mean(info_urban.correction_h2), ...
               mean(info_urban.correction_terrain), ...
               -mean(info_urban.clutter_loss), ...
               mean(info_urban.correction_time), ...
               mean(info_urban.correction_location)];
correction_labels = {'有效高度', '接收高度', '地形', '杂波损耗', '时间%', '位置%'};
bar(corrections);
set(gca, 'XTickLabel', correction_labels, 'XTickLabelRotation', 45);
ylabel('修正量 (dB)', 'FontSize', 11);
title('平均修正因子', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

% 杂波损耗随距离变化
subplot(2, 2, 3);
plot(distances_gsm, info_urban.clutter_loss, 'g-', 'LineWidth', 2);
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('杂波损耗 (dB)', 'FontSize', 11);
title('城市杂波损耗随距离变化', 'FontSize', 12, 'FontWeight', 'bold');

fprintf('\n');

%% 示例 2: 郊区环境 FM 广播覆盖预测

fprintf('====== 示例 2: 郊区环境 FM 广播覆盖预测 ======\n\n');

% FM 广播参数
frequency_fm = 100;       % MHz
h1_fm = 150;              % 发射天线高度 (m)
h2_receiver = 10;         % 接收天线高度 (m)
distances_fm = 1:2:100;   % 距离范围 (km)

% 郊区环境配置
opts_suburban.clutter_type = 'Suburban';
opts_suburban.time_percentage = 50;
opts_suburban.location_percentage = 50;

% 农村环境配置（对比）
opts_rural.clutter_type = 'Rural';
opts_rural.time_percentage = 50;
opts_rural.location_percentage = 50;

% 计算场强
fprintf('正在计算郊区和农村环境 FM 场强...\n');
E_suburban = P1546_point_to_area(frequency_fm, distances_fm, ...
                                  h1_fm, h2_receiver, opts_suburban);
E_rural = P1546_point_to_area(frequency_fm, distances_fm, ...
                               h1_fm, h2_receiver, opts_rural);

% 绘制结果
subplot(2, 2, 4);
plot(distances_fm, E_suburban, 'b-', 'LineWidth', 2);
hold on;
plot(distances_fm, E_rural, 'g-', 'LineWidth', 2);
% 添加服务区边界线（假设最小可用场强为 48 dB(μV/m)）
yline(48, 'r--', 'LineWidth', 1.5, 'Label', '服务边界');
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title('FM 广播不同环境对比', 'FontSize', 12, 'FontWeight', 'bold');
legend('郊区', '农村', 'Location', 'best');

% 计算服务范围
service_threshold = 48;  % dB(μV/m)
service_idx_suburban = find(E_suburban >= service_threshold, 1, 'last');
service_idx_rural = find(E_rural >= service_threshold, 1, 'last');

fprintf('郊区环境服务范围: %.2f km\n', distances_fm(service_idx_suburban));
fprintf('农村环境服务范围: %.2f km\n', distances_fm(service_idx_rural));

fprintf('\n');

%% 示例 3: 多频率对比分析

fprintf('====== 示例 3: 多频率对比分析 ======\n\n');

% 定义频率点
frequencies = [100, 600, 900, 1800, 2000];  % MHz
distances_multi = 1:1:50;  % km

% 系统参数
h1_multi = 75;
h2_multi = 10;

% 计算每个频率的场强
figure('Name', '示例3: 多频率对比', 'Position', [150, 150, 900, 600]);

E_multi = zeros(length(frequencies), length(distances_multi));

fprintf('正在计算多频率场强...\n');
for i = 1:length(frequencies)
    E_multi(i, :) = P1546_point_to_area(frequencies(i), distances_multi, ...
                                         h1_multi, h2_multi);
    fprintf('频率 %d MHz: 完成\n', frequencies(i));
end

% 绘制多频率曲线
subplot(2, 2, 1);
colors = lines(length(frequencies));
for i = 1:length(frequencies)
    plot(distances_multi, E_multi(i, :), 'LineWidth', 2, ...
         'Color', colors(i, :), 'DisplayName', sprintf('%d MHz', frequencies(i)));
    hold on;
end
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title('不同频率的场强对比', 'FontSize', 12, 'FontWeight', 'bold');
legend('Location', 'best');

% 绘制特定距离处的频率响应
subplot(2, 2, 2);
test_distances = [5, 10, 20, 50];
for i = 1:length(test_distances)
    d_idx = find(distances_multi == test_distances(i));
    plot(frequencies, E_multi(:, d_idx), '-o', 'LineWidth', 2, ...
         'MarkerSize', 8, 'DisplayName', sprintf('%d km', test_distances(i)));
    hold on;
end
grid on;
xlabel('频率 (MHz)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title('不同距离的频率响应', 'FontSize', 12, 'FontWeight', 'bold');
legend('Location', 'best');

fprintf('\n');

%% 示例 4: 天线高度影响分析

fprintf('====== 示例 4: 天线高度影响分析 ======\n\n');

% 定义天线高度
antenna_heights = [10, 20, 50, 75, 150, 300];  % m
frequency_height = 900;  % MHz
distances_height = 1:1:40;  % km

% 计算不同天线高度的场强
E_heights = zeros(length(antenna_heights), length(distances_height));

fprintf('正在计算不同天线高度的场强...\n');
for i = 1:length(antenna_heights)
    E_heights(i, :) = P1546_point_to_area(frequency_height, distances_height, ...
                                           antenna_heights(i), 1.5);
    fprintf('天线高度 %d m: 完成\n', antenna_heights(i));
end

% 绘制结果
subplot(2, 2, 3);
colors_height = parula(length(antenna_heights));
for i = 1:length(antenna_heights)
    plot(distances_height, E_heights(i, :), 'LineWidth', 2, ...
         'Color', colors_height(i, :), ...
         'DisplayName', sprintf('%d m', antenna_heights(i)));
    hold on;
end
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title('天线高度对场强的影响 (900 MHz)', 'FontSize', 12, 'FontWeight', 'bold');
legend('Location', 'best');

% 绘制特定距离处的高度增益
subplot(2, 2, 4);
ref_distance = 10;  % km
d_idx = find(distances_height == ref_distance);
E_at_distance = E_heights(:, d_idx);
plot(antenna_heights, E_at_distance, 'ro-', 'LineWidth', 2, 'MarkerSize', 10);
grid on;
xlabel('天线高度 (m)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title(sprintf('%d km 处场强与天线高度关系', ref_distance), ...
      'FontSize', 12, 'FontWeight', 'bold');

% 计算高度增益
height_gain = E_at_distance - E_at_distance(1);
fprintf('天线高度从 10m 增加到 300m 的增益: %.2f dB (在 %d km 处)\n', ...
        height_gain(end), ref_distance);

fprintf('\n');

%% 示例 5: 地形和杂波影响对比

fprintf('====== 示例 5: 地形和杂波影响对比 ======\n\n');

frequency_terrain = 1800;  % MHz
distances_terrain = 1:1:30;  % km
h1_terrain = 40;
h2_terrain = 1.5;

% 不同场景配置
figure('Name', '示例5: 地形和杂波影响', 'Position', [200, 200, 900, 600]);

% 场景 1: 平坦开阔地
opts_flat.clutter_type = 'Open';
opts_flat.terrain_slope = 0;
E_flat = P1546_point_to_area(frequency_terrain, distances_terrain, ...
                              h1_terrain, h2_terrain, opts_flat);

% 场景 2: 平坦农村
opts_flat_rural.clutter_type = 'Rural';
opts_flat_rural.terrain_slope = 0;
E_flat_rural = P1546_point_to_area(frequency_terrain, distances_terrain, ...
                                    h1_terrain, h2_terrain, opts_flat_rural);

% 场景 3: 下坡农村（有利）
opts_down_rural.clutter_type = 'Rural';
opts_down_rural.terrain_slope = -1;
E_down_rural = P1546_point_to_area(frequency_terrain, distances_terrain, ...
                                    h1_terrain, h2_terrain, opts_down_rural);

% 场景 4: 上坡城市（不利）
opts_up_urban.clutter_type = 'Urban';
opts_up_urban.terrain_slope = 1;
E_up_urban = P1546_point_to_area(frequency_terrain, distances_terrain, ...
                                  h1_terrain, h2_terrain, opts_up_urban);

% 绘制对比
subplot(1, 2, 1);
plot(distances_terrain, E_flat, 'g-', 'LineWidth', 2.5, 'DisplayName', '平坦开阔地');
hold on;
plot(distances_terrain, E_flat_rural, 'b-', 'LineWidth', 2, 'DisplayName', '平坦农村');
plot(distances_terrain, E_down_rural, 'c--', 'LineWidth', 2, 'DisplayName', '下坡农村');
plot(distances_terrain, E_up_urban, 'r--', 'LineWidth', 2, 'DisplayName', '上坡城市');
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('场强 (dB(μV/m))', 'FontSize', 11);
title('不同地形和杂波组合的影响', 'FontSize', 12, 'FontWeight', 'bold');
legend('Location', 'best');

% 场强差异分析
subplot(1, 2, 2);
diff_clutter = E_flat - E_flat_rural;
diff_terrain_good = E_down_rural - E_flat_rural;
diff_terrain_bad = E_flat_rural - E_up_urban;

plot(distances_terrain, diff_clutter, 'b-', 'LineWidth', 2, 'DisplayName', '杂波影响');
hold on;
plot(distances_terrain, diff_terrain_good, 'g-', 'LineWidth', 2, 'DisplayName', '下坡增益');
plot(distances_terrain, diff_terrain_bad, 'r-', 'LineWidth', 2, 'DisplayName', '上坡+城市损耗');
grid on;
xlabel('距离 (km)', 'FontSize', 11);
ylabel('场强差异 (dB)', 'FontSize', 11);
title('各因素的影响量化', 'FontSize', 12, 'FontWeight', 'bold');
legend('Location', 'best');

fprintf('在 10 km 处:\n');
idx_10km = find(distances_terrain == 10);
fprintf('  杂波影响: %.2f dB\n', diff_clutter(idx_10km));
fprintf('  下坡增益: %.2f dB\n', diff_terrain_good(idx_10km));
fprintf('  上坡+城市总损耗: %.2f dB\n', diff_terrain_bad(idx_10km));

fprintf('\n');

%% 示例 6: 覆盖图生成（热力图）

fprintf('====== 示例 6: 覆盖区域热力图 ======\n\n');

% 创建极坐标网格用于覆盖图
angles = 0:10:360;  % 方位角（度）
radii = 0.5:0.5:20;  % 径向距离（km）
[Angles, Radii] = meshgrid(deg2rad(angles), radii);

% 系统参数
frequency_coverage = 900;
h1_coverage = 30;
h2_coverage = 1.5;

% 城市环境覆盖
fprintf('正在生成城市环境覆盖图...\n');
opts_coverage.clutter_type = 'Urban';
E_coverage = zeros(size(Radii));

for i = 1:length(radii)
    E_coverage(i, :) = P1546_point_to_area(frequency_coverage, radii(i), ...
                                            h1_coverage, h2_coverage, opts_coverage);
end

% 转换为笛卡尔坐标用于绘图
X = Radii .* cos(Angles);
Y = Radii .* sin(Angles);

figure('Name', '示例6: 覆盖区域热力图', 'Position', [250, 250, 900, 500]);

subplot(1, 2, 1);
surf(X, Y, E_coverage, 'EdgeColor', 'none');
view(2);  % 俯视图
colorbar;
xlabel('东西距离 (km)', 'FontSize', 11);
ylabel('南北距离 (km)', 'FontSize', 11);
title('城市环境场强分布 (900 MHz)', 'FontSize', 12, 'FontWeight', 'bold');
axis equal;
grid on;

% 等高线图
subplot(1, 2, 2);
contourf(X, Y, E_coverage, 20);
hold on;
contour(X, Y, E_coverage, [20, 40, 60, 80], 'k', 'LineWidth', 1.5, 'ShowText', 'on');
colorbar;
xlabel('东西距离 (km)', 'FontSize', 11);
ylabel('南北距离 (km)', 'FontSize', 11);
title('场强等高线图', 'FontSize', 12, 'FontWeight', 'bold');
axis equal;
grid on;

fprintf('覆盖图生成完成\n');
fprintf('\n');

%% 总结输出

fprintf('========================================\n');
fprintf('所有示例计算完成！\n');
fprintf('========================================\n\n');

fprintf('主要结论:\n');
fprintf('1. 城市环境的杂波损耗显著影响覆盖范围\n');
fprintf('2. 天线高度对场强有重要影响，尤其在中短距离\n');
fprintf('3. 频率越高，传播损耗越大\n');
fprintf('4. 地形起伏角对传播有明显影响\n');
fprintf('5. 时间和位置百分比影响覆盖可靠性\n\n');

fprintf('应用建议:\n');
fprintf('- 城市环境建议使用更多基站以提高覆盖\n');
fprintf('- 适当增加天线高度可有效提高覆盖范围\n');
fprintf('- 规划时应考虑地形特征和杂波类型\n');
fprintf('- 根据服务质量要求选择合适的时间/位置百分比\n\n');
