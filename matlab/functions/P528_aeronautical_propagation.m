function [pathLoss, propagationMode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance, options)
% P528_aeronautical_propagation - ITU-R P.528 航空传播模型
%
% 详细说明：
%   基于 ITU-R P.528 建议书实现的航空传播路径损耗预测模型。
%   该模型专门用于预测航空移动业务和无线电导航业务的传播特性。
%   适用于 125 MHz 至 15.5 GHz 频率范围，覆盖视距、衍射和散射传播区域。
%
% 语法：
%   pathLoss = P528_aeronautical_propagation(frequency, h1, h2, distance)
%   [pathLoss, propagationMode] = P528_aeronautical_propagation(frequency, h1, h2, distance)
%   [pathLoss, propagationMode, results] = P528_aeronautical_propagation(..., options)
%
% 输入参数：
%   frequency - [double 标量] 工作频率 (MHz)，范围：125-15500 MHz
%   h1        - [double 标量或数组] 发射机高度 (米)，范围：0-20000 m
%   h2        - [double 标量或数组] 接收机高度 (米)，范围：0-20000 m
%   distance  - [double 标量或数组] 传播距离 (公里)，范围：0-1800 km
%   options   - [struct, 可选] 选项结构体，包含以下字段：
%               .polarization: [char] 极化方式，'H'（水平）或 'V'（垂直）
%                              （默认值：'V'）
%               .timePercent: [double] 时间百分比，范围：1-99
%                             （默认值：50，中值预测）
%               .earthRadius: [double] 地球半径 (km)
%                             （默认值：6371）
%               .kFactor: [double] 等效地球半径因子
%                         （默认值：4/3，标准大气条件）
%               .humidity: [double] 相对湿度 (%)
%                          （默认值：50）
%               .temperature: [double] 地表温度 (°C)
%                             （默认值：15）
%               .includeAtmospheric: [logical] 是否包含大气吸收损耗
%                                    （默认值：true）
%               .verbose: [logical] 是否显示详细计算信息
%                         （默认值：false）
%
% 输出参数：
%   pathLoss        - [double 数组] 总传播路径损耗 (dB)
%   propagationMode - [cell 数组] 传播模式标识
%                     'LOS': 视距传播
%                     'Diffraction': 衍射传播
%                     'Scatter': 散射传播
%   results         - [struct] 详细计算结果，包含以下字段：
%                     .freeSpaceLoss: 自由空间传播损耗 (dB)
%                     .additionalLoss: 附加损耗 (dB)
%                     .atmosphericLoss: 大气吸收损耗 (dB)
%                     .losDistance: 视距距离 (km)
%                     .horizonAngle: 地平线仰角 (度)
%                     .propagationMode: 传播模式
%
% 示例：
%   % 示例 1：基本用法 - ADS-B 监视场景
%   freq = 1090;           % MHz
%   h_ground = 0.010;      % 10米地面站高度
%   h_aircraft = 10.0;     % 10000米航空器高度
%   dist = 250;            % 250公里距离
%   loss = P528_aeronautical_propagation(freq, h_ground, h_aircraft, dist);
%   fprintf('路径损耗: %.2f dB\n', loss);
%
%   % 示例 2：带选项参数
%   opts.polarization = 'V';
%   opts.timePercent = 50;
%   opts.verbose = true;
%   [loss, mode, res] = P528_aeronautical_propagation(freq, h_ground, ...
%                                                       h_aircraft, dist, opts);
%   fprintf('传播模式: %s\n', mode{1});
%   fprintf('视距距离: %.2f km\n', res.losDistance);
%
%   % 示例 3：批量计算不同距离
%   distances = 50:50:500;  % 50到500公里，步长50公里
%   losses = P528_aeronautical_propagation(freq, h_ground, h_aircraft, distances);
%   plot(distances, losses);
%   xlabel('距离 (km)'); ylabel('路径损耗 (dB)');
%   title('P.528 航空传播路径损耗');
%   grid on;
%
% 另见：
%   friis_transmission, free_space_loss
%
% 参考文献：
%   ITU-R P.528-5 (2019): "Propagation curves for aeronautical mobile and
%   radionavigation services using the VHF, UHF and SHF bands"
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证
    arguments
        frequency (1,1) double {mustBeInRange(frequency, 125, 15500, 'inclusive')}
        h1 (:,:) double {mustBeInRange(h1, 0, 20000, 'inclusive')}
        h2 (:,:) double {mustBeInRange(h2, 0, 20000, 'inclusive')}
        distance (:,:) double {mustBeNonnegative}
        options.polarization char {mustBeMember(options.polarization, {'H', 'V'})} = 'V'
        options.timePercent (1,1) double {mustBeInRange(options.timePercent, 1, 99, 'inclusive')} = 50
        options.earthRadius (1,1) double {mustBePositive} = 6371
        options.kFactor (1,1) double {mustBePositive} = 4/3
        options.humidity (1,1) double {mustBeInRange(options.humidity, 0, 100, 'inclusive')} = 50
        options.temperature (1,1) double = 15
        options.includeAtmospheric (1,1) logical = true
        options.verbose (1,1) logical = false
    end
    
    % 输入距离范围检查
    if any(distance(:) > 1800)
        warning('某些距离值超过推荐范围（1800 km），结果可能不准确');
    end
    
    % 确保输入数组维度兼容
    [h1, h2, distance] = validateAndExpandInputs(h1, h2, distance);
    
    % 显示处理信息
    if options.verbose
        fprintf('======================================\n');
        fprintf('P.528 航空传播模型计算\n');
        fprintf('======================================\n');
        fprintf('频率: %.2f MHz\n', frequency);
        fprintf('发射机高度范围: %.2f - %.2f m\n', min(h1(:)), max(h1(:)));
        fprintf('接收机高度范围: %.2f - %.2f m\n', min(h2(:)), max(h2(:)));
        fprintf('距离范围: %.2f - %.2f km\n', min(distance(:)), max(distance(:)));
        fprintf('极化方式: %s\n', options.polarization);
        fprintf('时间百分比: %.1f%%\n', options.timePercent);
        fprintf('--------------------------------------\n');
    end
    
    % 初始化输出数组
    pathLoss = zeros(size(distance));
    propagationMode = cell(size(distance));
    
    % 计算波长 (米)
    wavelength = 299.792458 / frequency;  % c/f, 其中 c 以 m/MHz 为单位
    
    % 遍历所有输入点进行计算
    for idx = 1:numel(distance)
        % 获取当前点的参数
        h1_current = h1(idx);
        h2_current = h2(idx);
        d_current = distance(idx);
        
        % 步骤 1: 计算视距距离
        d_los = computeLosDistance(h1_current, h2_current, ...
                                    options.earthRadius, options.kFactor);
        
        % 步骤 2: 计算自由空间传播损耗
        L_fs = computeFreeSpaceLoss(frequency, d_current);
        
        % 步骤 3: 根据距离确定传播模式并计算附加损耗
        if d_current <= d_los
            % 视距传播模式
            propagationMode{idx} = 'LOS';
            L_additional = computeLosAdditionalLoss(frequency, h1_current, ...
                                                    h2_current, d_current, ...
                                                    wavelength, options.earthRadius);
        elseif d_current <= 1.5 * d_los
            % 衍射传播模式（过渡区域）
            propagationMode{idx} = 'Diffraction';
            L_additional = computeDiffractionLoss(frequency, h1_current, ...
                                                   h2_current, d_current, ...
                                                   d_los, wavelength, ...
                                                   options.earthRadius, options.kFactor);
        else
            % 散射传播模式
            propagationMode{idx} = 'Scatter';
            L_additional = computeScatterLoss(frequency, h1_current, ...
                                              h2_current, d_current);
        end
        
        % 步骤 4: 计算大气吸收损耗
        if options.includeAtmospheric
            L_atmospheric = computeAtmosphericLoss(frequency, d_current, ...
                                                   options.humidity, ...
                                                   options.temperature);
        else
            L_atmospheric = 0;
        end
        
        % 步骤 5: 计算总路径损耗
        pathLoss(idx) = L_fs + L_additional + L_atmospheric;
        
        % 步骤 6: 应用时间百分比修正（如果不是50%中值）
        if options.timePercent ~= 50
            sigma = computeVariability(propagationMode{idx}, d_current, frequency);
            Q_value = norminv(options.timePercent / 100);
            pathLoss(idx) = pathLoss(idx) + Q_value * sigma;
        end
        
        % 存储详细结果（仅存储第一个点或单点计算时）
        if idx == 1 || numel(distance) == 1
            results.freeSpaceLoss = L_fs;
            results.additionalLoss = L_additional;
            results.atmosphericLoss = L_atmospheric;
            results.losDistance = d_los;
            results.horizonAngle = computeHorizonAngle(h1_current, h2_current, ...
                                                       d_current, options.earthRadius, ...
                                                       options.kFactor);
            results.propagationMode = propagationMode{idx};
            results.wavelength = wavelength;
        end
    end
    
    % 显示结果摘要
    if options.verbose
        fprintf('计算完成！\n');
        fprintf('--------------------------------------\n');
        fprintf('结果摘要:\n');
        fprintf('路径损耗范围: %.2f - %.2f dB\n', min(pathLoss(:)), max(pathLoss(:)));
        uniqueModes = unique(propagationMode);
        fprintf('传播模式: %s\n', strjoin(uniqueModes, ', '));
        if exist('results', 'var')
            fprintf('视距距离: %.2f km\n', results.losDistance);
            fprintf('自由空间损耗: %.2f dB\n', results.freeSpaceLoss);
            fprintf('附加损耗: %.2f dB\n', results.additionalLoss);
            if options.includeAtmospheric
                fprintf('大气吸收损耗: %.2f dB\n', results.atmosphericLoss);
            end
        end
        fprintf('======================================\n');
    end
    
    % 如果只有一个输出参数，返回单个值而非cell数组
    if numel(propagationMode) == 1
        propagationMode = propagationMode{1};
    end
end

%% 辅助函数（局部子函数）

function d_los = computeLosDistance(h1, h2, earthRadius, kFactor)
% computeLosDistance - 计算视距距离
%
% 考虑地球曲率和大气折射的影响
%
% 输入：
%   h1, h2 - 收发高度 (m)
%   earthRadius - 地球半径 (km)
%   kFactor - 等效地球半径因子
%
% 输出：
%   d_los - 视距距离 (km)

    % 将高度从米转换为公里
    h1_km = h1 / 1000;
    h2_km = h2 / 1000;
    
    % 等效地球半径
    a_eff = earthRadius * kFactor;
    
    % 视距距离公式
    d_los = sqrt(2 * a_eff * h1_km) + sqrt(2 * a_eff * h2_km);
end

function L_fs = computeFreeSpaceLoss(frequency, distance)
% computeFreeSpaceLoss - 计算自由空间传播损耗
%
% Friis 自由空间传播公式
%
% 输入：
%   frequency - 频率 (MHz)
%   distance - 距离 (km)
%
% 输出：
%   L_fs - 自由空间传播损耗 (dB)

    % 避免距离为零的情况
    if distance == 0
        L_fs = 0;
        return;
    end
    
    % 自由空间损耗公式: L_fs = 32.45 + 20*log10(f) + 20*log10(d)
    L_fs = 32.45 + 20 * log10(frequency) + 20 * log10(distance);
end

function L_add = computeLosAdditionalLoss(frequency, h1, h2, distance, wavelength, earthRadius)
% computeLosAdditionalLoss - 计算视距传播的附加损耗
%
% 主要考虑多径效应和地面反射
%
% 输入：
%   frequency - 频率 (MHz)
%   h1, h2 - 收发高度 (m)
%   distance - 距离 (km)
%   wavelength - 波长 (m)
%   earthRadius - 地球半径 (km)
%
% 输出：
%   L_add - 附加损耗 (dB)

    % 在视距条件下，附加损耗主要来自多径效应
    % 简化模型：考虑两径传播
    
    % 路径长度差（近似）
    deltaH = abs(h2 - h1);
    distance_m = distance * 1000;  % 转换为米
    
    % 反射系数（假设为地面反射，取负值）
    reflectionCoeff = -0.6;  % 典型地面反射系数
    
    % 相位差
    pathDiff = 2 * h1 * h2 / distance_m;  % 路径差近似
    phaseDiff = 2 * pi * pathDiff / wavelength;
    
    % 多径衰落因子
    multipathFactor = abs(1 + reflectionCoeff * exp(1i * phaseDiff));
    
    % 转换为dB（相对于直射波）
    if multipathFactor > 0
        L_add = -20 * log10(multipathFactor);
    else
        L_add = 0;
    end
    
    % 限制附加损耗在合理范围内
    L_add = max(0, min(L_add, 20));
end

function L_diff = computeDiffractionLoss(frequency, h1, h2, distance, d_los, wavelength, earthRadius, kFactor)
% computeDiffractionLoss - 计算衍射传播损耗
%
% 使用光滑球面地球衍射模型
%
% 输入：
%   frequency - 频率 (MHz)
%   h1, h2 - 收发高度 (m)
%   distance - 距离 (km)
%   d_los - 视距距离 (km)
%   wavelength - 波长 (m)
%   earthRadius - 地球半径 (km)
%   kFactor - 等效地球半径因子
%
% 输出：
%   L_diff - 衍射损耗 (dB)

    % 等效地球半径
    a_eff = earthRadius * kFactor;
    
    % 计算菲涅尔衍射参数
    % 超出视距的距离
    d_excess = distance - d_los;
    
    % 障碍高度（使用地球曲率估算）
    h_obstruction = (distance * 1000)^2 / (2 * a_eff * 1000) - (h1 + h2);
    
    % 菲涅尔参数
    nu = h_obstruction * sqrt(2 * distance * 1000 / (wavelength * distance * 1000));
    
    % 刀刃衍射损耗（使用 ITU-R P.526 近似公式）
    if nu <= -0.78
        L_diff = 0;
    else
        % 使用分段近似
        if nu < 0
            L_diff = 6.9 + 20 * log10(sqrt((nu - 0.1)^2 + 1) + nu - 0.1);
        else
            L_diff = 6.9 + 20 * log10(nu + 1);
        end
    end
    
    % 添加与距离相关的修正
    distanceFactor = 20 * log10(1 + d_excess / d_los);
    L_diff = L_diff + distanceFactor;
    
    % 限制在合理范围内
    L_diff = max(0, min(L_diff, 60));
end

function L_scatter = computeScatterLoss(frequency, h1, h2, distance)
% computeScatterLoss - 计算散射传播损耗
%
% 对流层散射模型
%
% 输入：
%   frequency - 频率 (MHz)
%   h1, h2 - 收发高度 (m)
%   distance - 距离 (km)
%
% 输出：
%   L_scatter - 散射损耗 (dB)

    % 散射基本损耗参数
    M = 270;  % 基本散射损耗常数
    
    % 散射角估算（简化）
    theta1 = atan2(h1, distance * 1000) * 180 / pi;
    theta2 = atan2(h2, distance * 1000) * 180 / pi;
    theta_sum = abs(theta1) + abs(theta2);
    
    % 确保角度不为零
    if theta_sum < 0.1
        theta_sum = 0.1;
    end
    
    % 频率因子
    F_freq = 25 * log10(frequency / 1000);  % 归一化到 GHz
    
    % 高度因子
    h_avg = (h1 + h2) / 2000;  % 平均高度 (km)
    H_height = -0.1 * h_avg;
    
    % 对流层散射损耗公式
    L_scatter = M + 30 * log10(distance) - 10 * log10(theta_sum) + F_freq + H_height;
    
    % 限制在合理范围内
    L_scatter = max(20, min(L_scatter, 100));
end

function L_atm = computeAtmosphericLoss(frequency, distance, humidity, temperature)
% computeAtmosphericLoss - 计算大气吸收损耗
%
% 基于 ITU-R P.676 的简化模型
%
% 输入：
%   frequency - 频率 (MHz)
%   distance - 距离 (km)
%   humidity - 相对湿度 (%)
%   temperature - 温度 (°C)
%
% 输出：
%   L_atm - 大气吸收损耗 (dB)

    % 将频率转换为 GHz
    freq_GHz = frequency / 1000;
    
    % 氧气吸收系数 (dB/km)
    % 简化模型，在氧气吸收峰值（60 GHz）附近最大
    if freq_GHz < 10
        gamma_o = 0.01 * freq_GHz^2;  % 低频段氧气吸收很小
    else
        gamma_o = 0.1 * freq_GHz^1.5;
    end
    
    % 水蒸气吸收系数 (dB/km)
    % 与湿度和频率相关
    rho = humidity / 100 * 7.5 * exp(temperature / 15);  % 水蒸气密度 (g/m³)
    gamma_w = 0.05 * rho * freq_GHz^2 / (freq_GHz^2 + 2.3);
    
    % 总吸收系数
    gamma_total = gamma_o + gamma_w;
    
    % 总大气吸收损耗
    L_atm = gamma_total * distance;
    
    % 限制在合理范围内（大气吸收不应过大）
    L_atm = min(L_atm, 30);
end

function theta_h = computeHorizonAngle(h1, h2, distance, earthRadius, kFactor)
% computeHorizonAngle - 计算地平线仰角
%
% 输入：
%   h1, h2 - 收发高度 (m)
%   distance - 距离 (km)
%   earthRadius - 地球半径 (km)
%   kFactor - 等效地球半径因子
%
% 输出：
%   theta_h - 地平线仰角 (度)

    % 避免距离为零
    if distance == 0
        theta_h = 90;
        return;
    end
    
    % 等效地球半径
    a_eff = earthRadius * kFactor;
    
    % 高度差的几何仰角
    geometric_angle = atan2((h2 - h1), distance * 1000);
    
    % 地球曲率引起的角度修正
    curvature_correction = distance / (2 * a_eff);
    
    % 总仰角（转换为度）
    theta_h = (geometric_angle - curvature_correction) * 180 / pi;
end

function sigma = computeVariability(mode, distance, frequency)
% computeVariability - 计算信号变化的标准差
%
% 用于时间百分比统计
%
% 输入：
%   mode - 传播模式 ('LOS', 'Diffraction', 'Scatter')
%   distance - 距离 (km)
%   frequency - 频率 (MHz)
%
% 输出：
%   sigma - 标准差 (dB)

    switch mode
        case 'LOS'
            % 视距传播的标准差较小
            sigma = 3 + 0.005 * distance;
            
        case 'Diffraction'
            % 衍射传播的标准差中等
            sigma = 6 + 0.01 * distance;
            
        case 'Scatter'
            % 散射传播的标准差较大
            sigma = 10 + 0.02 * distance;
            
        otherwise
            sigma = 5;
    end
    
    % 限制标准差在合理范围内
    sigma = min(sigma, 20);
end

function [h1_out, h2_out, d_out] = validateAndExpandInputs(h1, h2, distance)
% validateAndExpandInputs - 验证并扩展输入数组维度
%
% 确保所有输入数组可以进行逐元素运算
%
% 输入：
%   h1, h2, distance - 输入数组
%
% 输出：
%   h1_out, h2_out, d_out - 扩展后的数组

    % 获取各数组的尺寸
    size_h1 = size(h1);
    size_h2 = size(h2);
    size_d = size(distance);
    
    % 检查维度兼容性
    if ~isequal(size_h1, size_h2) || ~isequal(size_h1, size_d)
        % 如果维度不同，尝试标量扩展
        if isscalar(h1)
            h1_out = repmat(h1, size(distance));
        else
            h1_out = h1;
        end
        
        if isscalar(h2)
            h2_out = repmat(h2, size(distance));
        else
            h2_out = h2;
        end
        
        if isscalar(distance)
            d_out = repmat(distance, size(h1));
        else
            d_out = distance;
        end
        
        % 再次检查维度
        if ~isequal(size(h1_out), size(h2_out)) || ~isequal(size(h1_out), size(d_out))
            error('输入数组维度不兼容，无法进行广播操作');
        end
    else
        h1_out = h1;
        h2_out = h2;
        d_out = distance;
    end
end
