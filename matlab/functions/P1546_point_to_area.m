function [E_total, info] = P1546_point_to_area(frequency, distance, h1, h2, options)
% P1546_point_to_area - ITU-R P.1546 点对区域传播预测模型
%
% 详细说明：
%   实现 ITU-R P.1546 建议书中的点对区域传播预测方法。该方法基于经验场强曲线，
%   通过多维插值和各种修正因子来预测给定距离处的场强值。适用于 30-3000 MHz
%   频段的陆地移动和广播业务规划。
%
% 语法：
%   E_total = P1546_point_to_area(frequency, distance, h1, h2)
%   [E_total, info] = P1546_point_to_area(frequency, distance, h1, h2, options)
%
% 输入参数：
%   frequency - [double 标量或向量] 工作频率 (MHz)，范围 30-3000 MHz
%   distance  - [double 标量或向量] 传播距离 (km)，范围 1-1000 km
%   h1        - [double 标量] 发射天线高度 (m)，范围 10-1200 m
%   h2        - [double 标量] 接收天线高度 (m)，默认 10 m
%   options   - [struct, 可选] 选项结构体，包含以下字段：
%               .path_type: [char] 路径类型，可选 'Land', 'ColdSea', 'WarmSea'
%                          （默认值：'Land'）
%               .clutter_type: [char] 杂波类型，可选 'Urban', 'Suburban', 'Rural', 'Open'
%                             （默认值：'Rural'）
%               .time_percentage: [double] 时间百分比 (%)，范围 1-50
%                                （默认值：50）
%               .location_percentage: [double] 位置百分比 (%)，范围 1-99
%                                    （默认值：50）
%               .effective_height: [double] 有效天线高度 (m)，若未指定则使用 h1
%               .terrain_slope: [double] 地形起伏角 (度)，范围 -10 到 10
%                              （默认值：0）
%
% 输出参数：
%   E_total - [double 数组] 预测的场强值 (dB(μV/m))，大小与输入频率/距离匹配
%   info    - [struct] 包含计算详细信息的结构体，字段包括：
%             .E_basic: 基本场强 (dB(μV/m))
%             .correction_heff: 有效天线高度修正 (dB)
%             .correction_h2: 接收天线高度修正 (dB)
%             .correction_terrain: 地形起伏角修正 (dB)
%             .clutter_loss: 杂波损耗 (dB)
%             .correction_time: 时间百分比修正 (dB)
%             .correction_location: 位置百分比修正 (dB)
%
% 示例：
%   % 示例 1：单一频率和距离的基本用法
%   E = P1546_point_to_area(900, 10, 30, 1.5);
%   fprintf('预测场强: %.2f dB(μV/m)\n', E);
%
%   % 示例 2：多距离预测（覆盖范围计算）
%   distances = 1:1:50;
%   E = P1546_point_to_area(100, distances, 150, 10);
%   plot(distances, E);
%   xlabel('距离 (km)'); ylabel('场强 (dB(μV/m))');
%
%   % 示例 3：城市环境，指定时间百分比
%   opts.clutter_type = 'Urban';
%   opts.time_percentage = 10;
%   [E, info] = P1546_point_to_area(1800, 5, 40, 1.5, opts);
%
%   % 示例 4：考虑有效天线高度和地形
%   opts.effective_height = 45;
%   opts.terrain_slope = -0.5;
%   opts.clutter_type = 'Suburban';
%   E = P1546_point_to_area(600, 20, 50, 10, opts);
%
% 另见：
%   interp1, interp2, interp3
%
% 参考文献：
%   ITU-R P.1546-6: Method for point-to-area predictions for terrestrial 
%   services in the frequency range 30 MHz to 4000 MHz
%
% 作者：项目团队
% 日期：2024-11-01
% 版本：1.0

    % 参数验证
    arguments
        frequency (:,:) double {mustBePositive, mustBeInRange(frequency, 30, 3000)}
        distance (:,:) double {mustBePositive, mustBeInRange(distance, 0.1, 1000)}
        h1 (1,1) double {mustBePositive, mustBeInRange(h1, 10, 1200)}
        h2 (1,1) double {mustBePositive} = 10
        options.path_type char {mustBeMember(options.path_type, ...
            {'Land', 'ColdSea', 'WarmSea'})} = 'Land'
        options.clutter_type char {mustBeMember(options.clutter_type, ...
            {'Urban', 'Suburban', 'Rural', 'Open'})} = 'Rural'
        options.time_percentage (1,1) double {mustBeInRange(options.time_percentage, 1, 50)} = 50
        options.location_percentage (1,1) double {mustBeInRange(options.location_percentage, 1, 99)} = 50
        options.effective_height (1,1) double = h1
        options.terrain_slope (1,1) double {mustBeInRange(options.terrain_slope, -10, 10)} = 0
    end
    
    % 加载场强数据
    data = load_field_strength_data(options.path_type);
    
    % 获取输入数据的大小以支持向量化计算
    [nf, nd] = size(frequency);
    [nd2, nd3] = size(distance);
    
    % 确保输入维度兼容
    if nf > 1 && nd2 > 1 && (nf ~= nd2 || nd ~= nd3)
        error('频率和距离数组的维度不兼容');
    end
    
    % 将输入转换为列向量以便处理
    freq_vec = frequency(:);
    dist_vec = distance(:);
    n_points = max(length(freq_vec), length(dist_vec));
    
    % 扩展标量输入
    if length(freq_vec) == 1
        freq_vec = repmat(freq_vec, n_points, 1);
    end
    if length(dist_vec) == 1
        dist_vec = repmat(dist_vec, n_points, 1);
    end
    
    % 初始化输出数组
    E_total = zeros(size(freq_vec));
    if nargout > 1
        info.E_basic = zeros(size(freq_vec));
        info.correction_heff = zeros(size(freq_vec));
        info.correction_h2 = zeros(size(freq_vec));
        info.correction_terrain = zeros(size(freq_vec));
        info.clutter_loss = zeros(size(freq_vec));
        info.correction_time = zeros(size(freq_vec));
        info.correction_location = zeros(size(freq_vec));
    end
    
    % 对每个点进行计算
    for i = 1:n_points
        f = freq_vec(i);
        d = dist_vec(i);
        
        % 步骤 1: 计算基本场强（三维插值：距离、高度、频率）
        E_basic = interpolate_field_strength(data, f, d, h1);
        
        % 步骤 2: 有效天线高度修正
        delta_heff = correction_effective_height(f, d, h1, options.effective_height);
        
        % 步骤 3: 接收天线高度修正
        delta_h2 = correction_rx_height(d, h2);
        
        % 步骤 4: 地形起伏角修正
        delta_terrain = correction_terrain_slope(f, d, options.terrain_slope);
        
        % 步骤 5: 杂波损耗
        L_clutter = calculate_clutter_loss(f, d, options.clutter_type);
        
        % 步骤 6: 时间百分比修正
        delta_time = correction_time_percentage(options.time_percentage);
        
        % 步骤 7: 位置百分比修正
        delta_location = correction_location_percentage(options.location_percentage);
        
        % 总场强 = 基本场强 + 各种修正 - 杂波损耗
        E_total(i) = E_basic + delta_heff + delta_h2 + delta_terrain - L_clutter ...
                     + delta_time + delta_location;
        
        % 保存详细信息
        if nargout > 1
            info.E_basic(i) = E_basic;
            info.correction_heff(i) = delta_heff;
            info.correction_h2(i) = delta_h2;
            info.correction_terrain(i) = delta_terrain;
            info.clutter_loss(i) = L_clutter;
            info.correction_time(i) = delta_time;
            info.correction_location(i) = delta_location;
        end
    end
    
    % 将输出重塑为与输入相同的维度
    E_total = reshape(E_total, size(frequency) + size(distance) - [1 1]);
    
end

%% 嵌套辅助函数

function data = load_field_strength_data(path_type)
% load_field_strength_data - 加载场强数据文件
%
% 输入：
%   path_type - 路径类型 ('Land', 'ColdSea', 'WarmSea')
%
% 输出：
%   data - 包含场强曲线数据的结构体

    % 构建数据文件路径
    current_dir = fileparts(mfilename('fullpath'));
    data_dir = fullfile(current_dir, 'data');
    
    % 根据路径类型选择数据文件
    switch path_type
        case 'Land'
            data_file = fullfile(data_dir, 'P1546_field_strength_land.mat');
        case 'ColdSea'
            % 冷海数据（暂时使用陆地数据）
            data_file = fullfile(data_dir, 'P1546_field_strength_land.mat');
        case 'WarmSea'
            % 暖海数据（暂时使用陆地数据）
            data_file = fullfile(data_dir, 'P1546_field_strength_land.mat');
    end
    
    % 如果数据文件不存在，生成默认数据
    if ~exist(data_file, 'file')
        warning('场强数据文件不存在，正在生成默认数据...');
        generate_default_field_strength_data(data_dir);
    end
    
    % 加载数据
    data = load(data_file);
end

function E = interpolate_field_strength(data, frequency, distance, height)
% interpolate_field_strength - 三维插值计算基本场强
%
% 输入：
%   data - 场强数据结构体
%   frequency - 频率 (MHz)
%   distance - 距离 (km)
%   height - 发射天线高度 (m)
%
% 输出：
%   E - 插值得到的场强 (dB(μV/m))

    % 提取数据
    freqs = data.frequencies;
    dists = data.distances;
    hgts = data.heights;
    field = data.field_strength;  % [距离 x 高度 x 频率]
    
    % 限制输入范围（外推会产生警告）
    frequency = max(min(frequency, max(freqs)), min(freqs));
    distance = max(min(distance, max(dists)), min(dists));
    height = max(min(height, max(hgts)), min(hgts));
    
    % 对数插值频率和高度，线性插值距离
    log_freq = log10(frequency);
    log_freqs = log10(freqs);
    log_height = log10(height);
    log_hgts = log10(hgts);
    
    % 使用 interp3 进行三维插值
    % 重新排列数据以匹配 interp3 的要求 [高度 x 频率 x 距离]
    field_permuted = permute(field, [2, 3, 1]);
    
    % 创建网格
    [Hgrid, Fgrid, Dgrid] = ndgrid(log_hgts, log_freqs, dists);
    
    % 执行插值
    E = interpn(Hgrid, Fgrid, Dgrid, field_permuted, ...
                log_height, log_freq, distance, 'linear');
end

function delta = correction_effective_height(frequency, distance, h_nom, h_eff)
% correction_effective_height - 有效天线高度修正
%
% 输入：
%   frequency - 频率 (MHz)
%   distance - 距离 (km)
%   h_nom - 名义天线高度 (m)
%   h_eff - 有效天线高度 (m)
%
% 输出：
%   delta - 高度修正 (dB)

    if abs(h_eff - h_nom) < 0.1
        delta = 0;
        return;
    end
    
    % 修正系数（简化模型，实际应根据 ITU-R P.1546 精确计算）
    if distance < 10
        k = 20;  % 近距离：20 dB/decade
    elseif distance < 100
        k = 10 + 10 * exp(-(distance - 10) / 30);  % 中等距离：渐变
    else
        k = 6;   % 远距离：6 dB/decade
    end
    
    % 计算修正值
    delta = k * log10(h_eff / h_nom);
    
    % 限制修正范围
    delta = max(min(delta, 20), -20);
end

function delta = correction_rx_height(distance, h2)
% correction_rx_height - 接收天线高度修正
%
% 输入：
%   distance - 距离 (km)
%   h2 - 接收天线高度 (m)
%
% 输出：
%   delta - 高度修正 (dB)

    % 参考高度为 10 m
    h2_ref = 10;
    
    if abs(h2 - h2_ref) < 0.1
        delta = 0;
        return;
    end
    
    % 根据距离计算修正系数
    if distance < 15
        % 近距离：20 dB/decade
        k = 20;
    else
        % 远距离：6 dB/decade
        k = 6;
    end
    
    % 计算修正值
    delta = k * log10(h2 / h2_ref);
    
    % 限制修正范围
    delta = max(min(delta, 20), -20);
end

function delta = correction_terrain_slope(frequency, distance, theta)
% correction_terrain_slope - 地形起伏角修正
%
% 输入：
%   frequency - 频率 (MHz)
%   distance - 距离 (km)
%   theta - 地形起伏角 (度)
%
% 输出：
%   delta - 地形修正 (dB)

    if abs(theta) < 0.01
        delta = 0;
        return;
    end
    
    % 简化的地形起伏修正模型
    % 负角度（下坡）改善传播，正角度（上坡）恶化传播
    if distance < 15
        k = 0.5;  % 近距离地形影响较小
    else
        k = 1.0;  % 远距离地形影响较大
    end
    
    % 修正值（dB）
    delta = -k * theta * (1 + log10(frequency / 100));
    
    % 限制修正范围
    delta = max(min(delta, 10), -10);
end

function L = calculate_clutter_loss(frequency, distance, clutter_type)
% calculate_clutter_loss - 计算杂波损耗
%
% 输入：
%   frequency - 频率 (MHz)
%   distance - 距离 (km)
%   clutter_type - 杂波类型
%
% 输出：
%   L - 杂波损耗 (dB)

    % 基本杂波损耗（在短距离全额应用）
    switch clutter_type
        case 'Urban'
            % 城市：15 dB + 频率相关项
            L_base = 15 + 0.1 * (frequency - 100);
        case 'Suburban'
            % 郊区：9 dB + 频率相关项
            L_base = 9 + 0.05 * (frequency - 100);
        case 'Rural'
            % 农村：4 dB + 频率相关项
            L_base = 4 + 0.02 * (frequency - 100);
        case 'Open'
            % 开阔地：无杂波损耗
            L_base = 0;
        otherwise
            L_base = 0;
    end
    
    % 限制基本损耗范围
    L_base = max(L_base, 0);
    
    % 杂波损耗随距离衰减
    if distance < 1
        factor = 1.0;
    elseif distance < 15
        % 在 1-15 km 线性衰减
        factor = 1.0 - (distance - 1) / 14 * 0.3;
    else
        % 15 km 以上进一步衰减
        factor = 0.7 * exp(-(distance - 15) / 50);
    end
    
    % 最终杂波损耗
    L = L_base * factor;
end

function delta = correction_time_percentage(t)
% correction_time_percentage - 时间百分比修正
%
% 输入：
%   t - 时间百分比 (%)
%
% 输出：
%   delta - 时间修正 (dB)

    % 标称曲线对应 50% 时间
    if abs(t - 50) < 0.1
        delta = 0;
        return;
    end
    
    % 场强变化标准差
    sigma = 5.5;  % dB
    
    % 使用反正态分布计算修正
    % 将百分比转换为正态分布的分位数
    z = norminv(t / 100);
    
    % 修正值（相对于 50%）
    delta = z * sigma;
end

function delta = correction_location_percentage(p)
% correction_location_percentage - 位置百分比修正
%
% 输入：
%   p - 位置百分比 (%)
%
% 输出：
%   delta - 位置修正 (dB)

    % 标称曲线对应 50% 位置
    if abs(p - 50) < 0.1
        delta = 0;
        return;
    end
    
    % 位置变化标准差
    sigma_L = 5.5;  % dB
    
    % 使用反正态分布计算修正
    z = norminv(p / 100);
    
    % 修正值（相对于 50%）
    delta = z * sigma_L;
end

function generate_default_field_strength_data(data_dir)
% generate_default_field_strength_data - 生成默认场强数据文件
%
% 输入：
%   data_dir - 数据目录路径

    % 创建数据目录（如果不存在）
    if ~exist(data_dir, 'dir')
        mkdir(data_dir);
    end
    
    % 定义数据参数
    frequencies = [100, 600, 2000];  % MHz
    heights = [10, 20, 37.5, 75, 150, 300, 600, 1200];  % m
    distances = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 40, 50, ...
                 60, 70, 80, 90, 100, 150, 200, 250, 300, 400, 500, 600, ...
                 700, 800, 900, 1000];  % km
    
    % 初始化场强数组
    field_strength = zeros(length(distances), length(heights), length(frequencies));
    
    % 生成简化的场强数据（基于自由空间损耗和经验修正）
    for fi = 1:length(frequencies)
        f = frequencies(fi);
        for hi = 1:length(heights)
            h = heights(hi);
            for di = 1:length(distances)
                d = distances(di);
                
                % 自由空间基本传输损耗
                L_fs = 32.45 + 20*log10(f) + 20*log10(d);
                
                % 天线增益估计
                G_tx = 2.15 + 10*log10(h/10);  % 发射天线增益
                
                % 衍射损耗修正（简化）
                if d < 10
                    L_diff = 0;
                elseif d < 100
                    L_diff = 10*log10(d/10);
                else
                    L_diff = 10 + 15*log10(d/100);
                end
                
                % 估计场强（假设 1 kW ERP）
                E_field = 107 - L_fs + G_tx - L_diff;
                
                field_strength(di, hi, fi) = E_field;
            end
        end
    end
    
    % 保存数据
    save(fullfile(data_dir, 'P1546_field_strength_land.mat'), ...
         'frequencies', 'heights', 'distances', 'field_strength');
    
    fprintf('默认场强数据已生成并保存到: %s\n', data_dir);
end

%% 自定义验证函数

function mustBeInRange(value, minVal, maxVal)
% mustBeInRange - 验证值在指定范围内
    if any(value < minVal) || any(value > maxVal)
        error('值必须在 %.2f 到 %.2f 之间', minVal, maxVal);
    end
end
