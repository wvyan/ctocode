function [path_loss, mode, diagnostics] = itm_longley_rice(params)
% ITM_LONGLEY_RICE Longley-Rice 不规则地形模型（ITM）
%
% 功能描述：
%   实现 ITM 传播损耗预测模型，支持视距、绕射和散射传播模式
%
% 输入参数：
%   params - 结构体，包含以下字段：
%     .frequency       - 频率 (MHz)，范围 20-20000
%     .tx_height       - 发射天线高度 (m)，相对于地面
%     .rx_height       - 接收天线高度 (m)，相对于地面
%     .elevations      - 地形剖面高程数组 (m)
%     .delta_dist      - 采样间隔 (m)
%     .climate         - 气候类型 (1-7)
%     .polarization    - 极化方式: 0=水平, 1=垂直
%     .epsilon         - 地介电常数，默认 15
%     .sigma           - 地电导率 (S/m)，默认 0.005
%     .time_pct        - 时间可用度 (%)，默认 50
%     .location_pct    - 位置可用度 (%)，默认 50
%     .confidence_pct  - 置信度 (%)，默认 50
%     .k_factor        - 有效地球半径系数，默认 4/3
%
% 输出参数：
%   path_loss    - 路径损耗 (dB)
%   mode         - 传播模式: 'LOS', 'Diffraction', 'Scatter'
%   diagnostics  - 诊断信息结构体
%
% 作者：ITM 实现团队
% 日期：2024

    % 参数验证
    validateInputs(params);
    
    % 设置默认值
    params = setDefaults(params);
    
    % 初始化诊断信息
    diagnostics = struct();
    
    % 基本常数
    EARTH_RADIUS = 6371000;  % 地球半径 (m)
    SPEED_OF_LIGHT = 299792458;  % 光速 (m/s)
    
    % 计算波长
    wavelength = SPEED_OF_LIGHT / (params.frequency * 1e6);  % 波长 (m)
    diagnostics.wavelength = wavelength;
    
    % 计算有效地球半径
    effective_earth_radius = params.k_factor * EARTH_RADIUS;
    diagnostics.effective_earth_radius = effective_earth_radius;
    
    % 计算路径总长度
    num_points = length(params.elevations);
    total_distance = (num_points - 1) * params.delta_dist;  % 总距离 (m)
    diagnostics.total_distance_km = total_distance / 1000;
    
    % 计算地形不规则度
    terrain_irregularity = calculateTerrainIrregularity(params.elevations);
    diagnostics.terrain_irregularity = terrain_irregularity;
    
    % 确定地平线距离和角度
    [horizon_distances, horizon_angles, horizon_elevations] = ...
        determineHorizons(params.elevations, params.delta_dist, ...
                         params.tx_height, params.rx_height, ...
                         effective_earth_radius);
    
    diagnostics.tx_horizon_distance = horizon_distances(1);
    diagnostics.rx_horizon_distance = horizon_distances(2);
    diagnostics.tx_horizon_angle = horizon_angles(1);
    diagnostics.rx_horizon_angle = horizon_angles(2);
    
    % 视线判定
    [is_los, max_obstruction] = checkLineOfSight(params.elevations, ...
                                                  params.delta_dist, ...
                                                  params.tx_height, ...
                                                  params.rx_height, ...
                                                  effective_earth_radius);
    
    diagnostics.is_los = is_los;
    diagnostics.max_obstruction = max_obstruction;
    
    % 计算自由空间损耗
    free_space_loss = calculateFreeSpaceLoss(params.frequency, ...
                                             total_distance / 1000);
    diagnostics.free_space_loss = free_space_loss;
    
    % 根据路径特征确定传播模式并计算损耗
    horizon_distance_sum = horizon_distances(1) + horizon_distances(2);
    
    if is_los
        % 视距模式
        mode = 'LOS';
        basic_loss = calculateLOSLoss(params, wavelength, ...
                                      total_distance, ...
                                      effective_earth_radius, ...
                                      diagnostics);
        
    elseif total_distance < horizon_distance_sum * 1.5
        % 绕射模式
        mode = 'Diffraction';
        basic_loss = calculateDiffractionLoss(params, wavelength, ...
                                               total_distance, ...
                                               max_obstruction, ...
                                               horizon_distances, ...
                                               effective_earth_radius, ...
                                               diagnostics);
        
    else
        % 散射模式
        mode = 'Scatter';
        basic_loss = calculateScatterLoss(params, wavelength, ...
                                          total_distance, ...
                                          horizon_distances, ...
                                          horizon_angles, ...
                                          terrain_irregularity, ...
                                          diagnostics);
    end
    
    diagnostics.basic_loss = basic_loss;
    diagnostics.mode = mode;
    
    % 应用气候修正
    climate_correction = applyClimateCorrection(params.climate, ...
                                                params.frequency, ...
                                                total_distance / 1000);
    diagnostics.climate_correction = climate_correction;
    
    % 应用统计变化修正
    variability_correction = applyVariabilityCorrection(params.time_pct, ...
                                                        params.location_pct, ...
                                                        params.confidence_pct);
    diagnostics.variability_correction = variability_correction;
    
    % 计算总路径损耗
    path_loss = basic_loss + climate_correction + variability_correction;
    
end

%% ========================================================================
%  子函数：输入参数验证
%  ========================================================================

function validateInputs(params)
    % 验证必需字段
    required_fields = {'frequency', 'tx_height', 'rx_height', ...
                      'elevations', 'delta_dist', 'climate', 'polarization'};
    
    for i = 1:length(required_fields)
        if ~isfield(params, required_fields{i})
            error('缺少必需参数: %s', required_fields{i});
        end
    end
    
    % 验证频率范围
    if params.frequency < 20 || params.frequency > 20000
        error('频率必须在 20-20000 MHz 范围内');
    end
    
    % 验证天线高度
    if params.tx_height <= 0 || params.rx_height <= 0
        error('天线高度必须为正值');
    end
    
    % 验证气候类型
    if params.climate < 1 || params.climate > 7
        error('气候类型必须在 1-7 范围内');
    end
    
    % 验证极化方式
    if ~ismember(params.polarization, [0, 1])
        error('极化方式必须为 0（水平）或 1（垂直）');
    end
    
    % 验证地形剖面
    if length(params.elevations) < 2
        error('地形剖面至少需要 2 个点');
    end
    
    if params.delta_dist <= 0
        error('采样间隔必须为正值');
    end
end

%% ========================================================================
%  子函数：设置默认参数值
%  ========================================================================

function params = setDefaults(params)
    % 设置可选参数的默认值
    
    if ~isfield(params, 'epsilon')
        params.epsilon = 15;  % 典型地面介电常数
    end
    
    if ~isfield(params, 'sigma')
        params.sigma = 0.005;  % 典型地电导率 (S/m)
    end
    
    if ~isfield(params, 'time_pct')
        params.time_pct = 50;
    end
    
    if ~isfield(params, 'location_pct')
        params.location_pct = 50;
    end
    
    if ~isfield(params, 'confidence_pct')
        params.confidence_pct = 50;
    end
    
    if ~isfield(params, 'k_factor')
        params.k_factor = 4/3;  % 标准大气折射系数
    end
end

%% ========================================================================
%  子函数：计算地形不规则度
%  ========================================================================

function delta_h = calculateTerrainIrregularity(elevations)
    % 计算地形高程的标准偏差作为不规则度指标
    
    % 使用地形剖面中间 90% 的数据，避免端点效应
    n = length(elevations);
    start_idx = max(1, floor(n * 0.05));
    end_idx = min(n, ceil(n * 0.95));
    
    profile_section = elevations(start_idx:end_idx);
    delta_h = std(profile_section);
    
    % 限制最小值，避免除零
    delta_h = max(delta_h, 1.0);
end

%% ========================================================================
%  子函数：确定地平线距离和角度
%  ========================================================================

function [distances, angles, elevations] = determineHorizons(profile, ...
                                                              delta_dist, ...
                                                              tx_height, ...
                                                              rx_height, ...
                                                              earth_radius)
    % 确定从发射端和接收端的地平线距离和角度
    
    n = length(profile);
    
    % 发射端绝对高程
    tx_elev = profile(1) + tx_height;
    
    % 接收端绝对高程
    rx_elev = profile(n) + rx_height;
    
    % 从发射端查找地平线
    max_angle_tx = -inf;
    horizon_dist_tx = 0;
    horizon_elev_tx = profile(1);
    
    for i = 2:n
        dist = (i - 1) * delta_dist;
        
        % 考虑地球曲率的视线高程
        curvature_correction = dist^2 / (2 * earth_radius);
        apparent_elev = profile(i) - curvature_correction;
        
        % 计算从发射点看该点的仰角
        angle = atan((apparent_elev - tx_elev) / dist);
        
        if angle > max_angle_tx
            max_angle_tx = angle;
            horizon_dist_tx = dist;
            horizon_elev_tx = profile(i);
        end
    end
    
    % 从接收端查找地平线（反向）
    max_angle_rx = -inf;
    horizon_dist_rx = 0;
    horizon_elev_rx = profile(n);
    
    for i = n-1:-1:1
        dist = (n - i) * delta_dist;
        
        % 考虑地球曲率的视线高程
        curvature_correction = dist^2 / (2 * earth_radius);
        apparent_elev = profile(i) - curvature_correction;
        
        % 计算从接收点看该点的仰角
        angle = atan((apparent_elev - rx_elev) / dist);
        
        if angle > max_angle_rx
            max_angle_rx = angle;
            horizon_dist_rx = dist;
            horizon_elev_rx = profile(i);
        end
    end
    
    distances = [horizon_dist_tx, horizon_dist_rx];
    angles = [max_angle_tx, max_angle_rx];  % 弧度
    elevations = [horizon_elev_tx, horizon_elev_rx];
end

%% ========================================================================
%  子函数：检查视线通畅性
%  ========================================================================

function [is_los, max_obstruction] = checkLineOfSight(profile, ...
                                                       delta_dist, ...
                                                       tx_height, ...
                                                       rx_height, ...
                                                       earth_radius)
    % 检查发射端和接收端之间是否存在视线通畅
    
    n = length(profile);
    total_dist = (n - 1) * delta_dist;
    
    tx_elev = profile(1) + tx_height;
    rx_elev = profile(n) + rx_height;
    
    max_obstruction = 0;
    is_los = true;
    
    % 检查每个中间点
    for i = 2:n-1
        dist_from_tx = (i - 1) * delta_dist;
        dist_from_rx = total_dist - dist_from_tx;
        
        % 考虑地球曲率修正
        curvature = dist_from_tx * dist_from_rx / (2 * earth_radius);
        
        % 计算视线在该点的高度
        los_height = tx_elev + (rx_elev - tx_elev) * dist_from_tx / total_dist - curvature;
        
        % 计算障碍高度（正值表示阻挡视线）
        obstruction = profile(i) - los_height;
        
        if obstruction > max_obstruction
            max_obstruction = obstruction;
        end
        
        % 如果有任何点阻挡视线（加上小余量），则不是视距
        if obstruction > -10  % 10米的第一菲涅尔区余量
            is_los = false;
        end
    end
end

%% ========================================================================
%  子函数：计算自由空间损耗
%  ========================================================================

function loss = calculateFreeSpaceLoss(frequency_mhz, distance_km)
    % 计算自由空间传播损耗
    % Lfs = 32.45 + 20*log10(f) + 20*log10(d)
    
    loss = 32.45 + 20 * log10(frequency_mhz) + 20 * log10(distance_km);
end

%% ========================================================================
%  子函数：计算视距损耗
%  ========================================================================

function loss = calculateLOSLoss(params, wavelength, distance, ...
                                 earth_radius, diagnostics)
    % 计算视距传播损耗，考虑地面反射
    
    distance_km = distance / 1000;
    
    % 基础自由空间损耗
    loss = calculateFreeSpaceLoss(params.frequency, distance_km);
    
    % 计算地面反射修正因子
    % 使用简化的双射线模型
    
    % 计算反射系数
    grazing_angle = atan((params.tx_height + params.rx_height) / distance);
    
    if params.polarization == 0  % 水平极化
        reflection_coef = calculateReflectionCoefficient(...
            grazing_angle, params.epsilon, params.sigma, ...
            params.frequency, 0);
    else  % 垂直极化
        reflection_coef = calculateReflectionCoefficient(...
            grazing_angle, params.epsilon, params.sigma, ...
            params.frequency, 1);
    end
    
    % 计算路径差
    path_diff = 2 * params.tx_height * params.rx_height / distance;
    phase_diff = 2 * pi * path_diff / wavelength;
    
    % 考虑地面反射的场强因子
    field_factor = abs(1 + reflection_coef * exp(-1i * phase_diff));
    
    % 转换为损耗修正
    if field_factor > 0
        loss = loss - 20 * log10(field_factor);
    end
    
    % 添加额外的衰减（基于经验模型）
    if distance_km > 1
        extra_loss = 0.1 * (distance_km - 1);  % 每公里额外衰减
        loss = loss + extra_loss;
    end
end

%% ========================================================================
%  子函数：计算反射系数
%  ========================================================================

function gamma = calculateReflectionCoefficient(grazing_angle, epsilon, ...
                                                 sigma, freq_mhz, pol)
    % 计算地面反射系数
    
    % 复相对介电常数
    omega = 2 * pi * freq_mhz * 1e6;
    epsilon_0 = 8.854e-12;
    epsilon_complex = epsilon - 1i * sigma / (omega * epsilon_0);
    
    sin_angle = sin(grazing_angle);
    cos_angle = cos(grazing_angle);
    
    if pol == 0  % 水平极化
        numerator = sin_angle - sqrt(epsilon_complex - cos_angle^2);
        denominator = sin_angle + sqrt(epsilon_complex - cos_angle^2);
    else  % 垂直极化
        numerator = epsilon_complex * sin_angle - sqrt(epsilon_complex - cos_angle^2);
        denominator = epsilon_complex * sin_angle + sqrt(epsilon_complex - cos_angle^2);
    end
    
    gamma = numerator / denominator;
end

%% ========================================================================
%  子函数：计算绕射损耗
%  ========================================================================

function loss = calculateDiffractionLoss(params, wavelength, distance, ...
                                         max_obstruction, horizon_distances, ...
                                         earth_radius, diagnostics)
    % 计算绕射传播损耗
    
    distance_km = distance / 1000;
    
    % 基础损耗
    loss = calculateFreeSpaceLoss(params.frequency, distance_km);
    
    % 计算绕射参数 v
    d1 = horizon_distances(1);
    d2 = horizon_distances(2);
    
    if d1 > 0 && d2 > 0 && max_obstruction > 0
        % 刀刃绕射参数
        v = max_obstruction * sqrt(2 / wavelength * (1/d1 + 1/d2));
        
        % 根据 v 值计算绕射损耗
        if v <= -0.8
            diffraction_loss = 0;
        elseif v <= 0
            diffraction_loss = 6.02 + 9.11*v - 1.27*v^2;
        elseif v <= 2.4
            diffraction_loss = 6.02 + 9.11*v + 1.27*v^2;
        else
            diffraction_loss = 13 + 20*log10(v);
        end
        
        loss = loss + diffraction_loss;
    else
        % 如果无法计算精确绕射，使用经验公式
        diffraction_loss = 20 * log10(1 + max_obstruction / 10);
        loss = loss + diffraction_loss;
    end
    
    % 添加额外的地形损耗
    terrain_loss = 10 * log10(1 + distance_km / 100);
    loss = loss + terrain_loss;
end

%% ========================================================================
%  子函数：计算散射损耗
%  ========================================================================

function loss = calculateScatterLoss(params, wavelength, distance, ...
                                     horizon_distances, horizon_angles, ...
                                     terrain_irregularity, diagnostics)
    % 计算对流层散射传播损耗
    
    distance_km = distance / 1000;
    
    % 散射基本方程
    % Ls = 40*log10(d) + 30*log10(f) + F(theta, delta_h) + Hs(ht, hr) - 117.5
    
    % 基础散射损耗
    loss = 40 * log10(distance_km) + 30 * log10(params.frequency);
    
    % 计算散射角
    theta_s = abs(horizon_angles(1)) + abs(horizon_angles(2));
    theta_s_deg = theta_s * 180 / pi;
    
    % 散射角和地形不规则度函数 F(theta, delta_h)
    F_theta = 20 * log10(theta_s_deg + 0.1) + 10 * log10(terrain_irregularity);
    loss = loss + F_theta;
    
    % 天线高度增益函数 Hs(ht, hr)
    h_eff_tx = params.tx_height / sqrt(wavelength * horizon_distances(1));
    h_eff_rx = params.rx_height / sqrt(wavelength * horizon_distances(2));
    
    Hs_tx = -10 * log10(1 + h_eff_tx);
    Hs_rx = -10 * log10(1 + h_eff_rx);
    Hs = Hs_tx + Hs_rx;
    
    loss = loss + Hs;
    
    % 常数项
    loss = loss - 117.5;
    
    % 确保散射损耗不会低于自由空间损耗
    free_space = calculateFreeSpaceLoss(params.frequency, distance_km);
    loss = max(loss, free_space);
end

%% ========================================================================
%  子函数：应用气候修正
%  ========================================================================

function correction = applyClimateCorrection(climate, frequency, distance_km)
    % 根据气候类型应用修正因子
    
    % 气候修正参数（基于 ITM 文献中的经验值）
    climate_params = [
        1, -320, 0.5;   % 赤道
        2, -301, 0.3;   % 大陆亚热带
        3, -361, 0.7;   % 海洋亚热带
        4, -280, 0.1;   % 沙漠
        5, -301, 0.3;   % 大陆温带
        6, -320, 0.5;   % 海洋温带（陆地）
        7, -361, 0.7;   % 海洋温带（海洋）
    ];
    
    climate_idx = climate;
    N_gradient = climate_params(climate_idx, 2);
    humidity_factor = climate_params(climate_idx, 3);
    
    % 计算频率相关的修正
    freq_factor = 0.1 * log10(frequency / 1000);
    
    % 计算距离相关的修正
    dist_factor = 0.05 * log10(distance_km / 10);
    
    % 气候修正
    correction = humidity_factor * (freq_factor + dist_factor);
    
    % 限制修正范围
    correction = max(-10, min(10, correction));
end

%% ========================================================================
%  子函数：应用统计变化修正
%  ========================================================================

function correction = applyVariabilityCorrection(time_pct, location_pct, ...
                                                 confidence_pct)
    % 应用时间和位置变化的统计修正
    
    % 将百分比转换为标准正态分布的分位数
    % 50% 对应 0 标准差，95% 对应约 1.645 标准差
    
    % 时间变化修正
    time_sigma = 5.0;  % 时间变化标准差 (dB)
    time_z = norminv(time_pct / 100);
    time_correction = time_sigma * time_z;
    
    % 位置变化修正
    location_sigma = 8.0;  % 位置变化标准差 (dB)
    location_z = norminv(location_pct / 100);
    location_correction = location_sigma * location_z;
    
    % 置信度修正
    confidence_sigma = 3.0;  % 置信度标准差 (dB)
    confidence_z = norminv(confidence_pct / 100);
    confidence_correction = confidence_sigma * confidence_z;
    
    % 总修正（使用 RSS 方法组合）
    correction = sqrt(time_correction^2 + location_correction^2 + ...
                     confidence_correction^2);
    
    % 根据是否要求更高的可用度，调整符号
    if time_pct > 50 || location_pct > 50
        correction = -correction;  % 更高可用度需要更强信号
    end
end
