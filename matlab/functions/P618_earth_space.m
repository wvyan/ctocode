function [A_total, components] = P618_earth_space(frequency, elevation, latitude, longitude, height, timePercent, options)
% P618_earth_space - ITU-R P.618 地空传播路径总衰减计算
%
% 详细说明:
%   实现ITU-R P.618建议书的地空传播预测方法,计算卫星通信链路的
%   总衰减,包括气体衰减、云雾衰减、降雨衰减和闪烁效应。
%   该函数综合考虑了频率、仰角、地理位置和气候条件对信号传播的影响。
%
% 语法:
%   A_total = P618_earth_space(frequency, elevation, latitude, longitude, height, timePercent)
%   [A_total, components] = P618_earth_space(frequency, elevation, latitude, longitude, height, timePercent, options)
%
% 输入参数:
%   frequency   - [标量, double] 工作频率 (GHz), 范围: 1-50 GHz
%   elevation   - [标量, double] 仰角 (度), 范围: 5-90 度
%   latitude    - [标量, double] 地球站纬度 (度), 北纬为正, 南纬为负
%   longitude   - [标量, double] 地球站经度 (度), 东经为正, 西经为负
%   height      - [标量, double] 地球站海拔高度 (米)
%   timePercent - [标量或向量, double] 时间百分比 (%), 范围: 0.001-50%
%   options     - [struct, 可选] 选项结构体, 包含以下字段:
%                 .temperature: [double] 地表温度 (K), 默认: 288 K
%                 .pressure: [double] 地表大气压 (hPa), 默认: 1013.25 hPa
%                 .waterVapor: [double] 地表水汽密度 (g/m³), 默认: 7.5 g/m³
%                 .rainRate: [double] 降雨率 (mm/h), 默认: 根据气候区域估算
%                 .liquidWater: [double] 液态水含量 (kg/m²), 默认: 0.5 kg/m²
%                 .polarization: [char] 极化方式, 'H'(水平), 'V'(垂直), 'C'(圆), 默认: 'V'
%                 .tauPol: [double] 极化倾角 (度), 默认: 45
%
% 输出参数:
%   A_total     - [向量, double] 总衰减 (dB), 对应于各时间百分比
%   components  - [struct] 各衰减分量结构体, 包含:
%                 .gaseous: [标量] 气体衰减 (dB)
%                 .cloud: [标量] 云雾衰减 (dB)
%                 .rain: [向量] 降雨衰减 (dB), 对应各时间百分比
%                 .scintillation: [向量] 闪烁衰减 (dB), 对应各时间百分比
%
% 示例:
%   % 示例 1: 基本用法 - Ku波段卫星电视链路
%   f = 12;           % 12 GHz
%   el = 30;          % 30度仰角
%   lat = 35;         % 北纬35度
%   lon = 120;        % 东经120度
%   h = 100;          % 海拔100米
%   p = 0.01;         % 0.01%时间百分比
%   A = P618_earth_space(f, el, lat, lon, h, p);
%   fprintf('0.01%%时间的总衰减: %.2f dB\n', A);
%
%   % 示例 2: 计算多个时间百分比的衰减
%   p_array = [0.001, 0.01, 0.1, 1, 10];
%   [A_total, comp] = P618_earth_space(f, el, lat, lon, h, p_array);
%   figure;
%   semilogy(A_total, p_array, 'o-', 'LineWidth', 2);
%   xlabel('衰减 (dB)');
%   ylabel('超过时间百分比 (%)');
%   grid on;
%
%   % 示例 3: 使用自定义气象参数
%   opts.temperature = 293;      % 20°C
%   opts.pressure = 1000;        % 海平面附近
%   opts.waterVapor = 10;        % 较高湿度
%   opts.rainRate = 30;          % 强降雨
%   opts.polarization = 'H';     % 水平极化
%   [A_total, comp] = P618_earth_space(f, el, lat, lon, h, p, opts);
%   fprintf('气体衰减: %.2f dB\n', comp.gaseous);
%   fprintf('云雾衰减: %.2f dB\n', comp.cloud);
%   fprintf('降雨衰减: %.2f dB\n', comp.rain);
%
% 另见:
%   P838_rain_attenuation, P676_gaseous_attenuation, P840_cloud_attenuation
%
% 参考文献:
%   ITU-R P.618-13: "Propagation data and prediction methods required for 
%   the design of Earth-space telecommunication systems"
%
% 作者: ITU-R模型实现
% 日期: 2024-11-01
% 版本: 1.0

    % 参数验证
    arguments
        frequency (1,1) double {mustBeInRange(frequency, 1, 50)}
        elevation (1,1) double {mustBeInRange(elevation, 5, 90)}
        latitude (1,1) double {mustBeInRange(latitude, -90, 90)}
        longitude (1,1) double {mustBeInRange(longitude, -180, 180)}
        height (1,1) double {mustBeNonnegative}
        timePercent (:,1) double {mustBeInRange(timePercent, 0.001, 50)}
        options.temperature (1,1) double = 288
        options.pressure (1,1) double = 1013.25
        options.waterVapor (1,1) double = 7.5
        options.rainRate (1,1) double = -1  % -1 表示自动计算
        options.liquidWater (1,1) double = 0.5
        options.polarization char {mustBeMember(options.polarization, {'H', 'V', 'C'})} = 'V'
        options.tauPol (1,1) double = 45
    end
    
    % 物理常数
    Re = 8500;  % 地球等效半径 (km)
    
    % 转换角度为弧度
    el_rad = deg2rad(elevation);
    lat_rad = deg2rad(latitude);
    
    % ====================================================================
    % 步骤1: 气体衰减计算 (ITU-R P.676)
    % ====================================================================
    % 计算氧气和水汽的比衰减
    A_gaseous = calculateGaseousAttenuation(frequency, elevation, height, ...
                                           options.temperature, options.pressure, ...
                                           options.waterVapor);
    
    % ====================================================================
    % 步骤2: 云雾衰减计算 (ITU-R P.840)
    % ====================================================================
    A_cloud = calculateCloudAttenuation(frequency, elevation, options.liquidWater, ...
                                       options.temperature);
    
    % ====================================================================
    % 步骤3: 降雨衰减计算 (ITU-R P.838, P.839)
    % ====================================================================
    % 如果未提供降雨率,根据气候区域估算
    if options.rainRate < 0
        rainRate = estimateRainRate(latitude, longitude, timePercent);
    else
        rainRate = options.rainRate * ones(size(timePercent));
    end
    
    A_rain = zeros(size(timePercent));
    for i = 1:length(timePercent)
        A_rain(i) = calculateRainAttenuation(frequency, elevation, latitude, ...
                                            height, rainRate(i), ...
                                            options.polarization, options.tauPol);
    end
    
    % ====================================================================
    % 步骤4: 闪烁衰减计算
    % ====================================================================
    A_scintillation = zeros(size(timePercent));
    for i = 1:length(timePercent)
        A_scintillation(i) = calculateScintillation(frequency, elevation, ...
                                                     height, options.temperature, ...
                                                     options.waterVapor, ...
                                                     timePercent(i));
    end
    
    % ====================================================================
    % 步骤5: 总衰减组合
    % ====================================================================
    % 根据时间百分比采用不同的组合方法
    A_total = zeros(size(timePercent));
    for i = 1:length(timePercent)
        if timePercent(i) < 1
            % 低时间百分比: 考虑衰减分量的统计相关性
            A_total(i) = A_gaseous + sqrt((A_cloud + A_rain(i))^2 + A_scintillation(i)^2);
        else
            % 高时间百分比: 简单相加
            A_total(i) = A_gaseous + A_cloud + A_rain(i);
        end
    end
    
    % 输出各衰减分量
    components.gaseous = A_gaseous;
    components.cloud = A_cloud;
    components.rain = A_rain;
    components.scintillation = A_scintillation;
    
end

% ========================================================================
% 辅助函数
% ========================================================================

function A_g = calculateGaseousAttenuation(f, el, h, T, P, rho)
% calculateGaseousAttenuation - 计算气体衰减
% 基于ITU-R P.676的简化模型
    
    % 转换单位
    el_rad = deg2rad(el);
    
    % 计算氧气比衰减 (dB/km)
    gamma_O = (7.19e-3 + 6.09/(f^2 + 0.227) + 4.81/((f-57)^2 + 1.50)) * f^2 * 1e-3;
    
    % 计算水汽比衰减 (dB/km)
    gamma_w = (0.050 + 0.0021*rho + 3.6/((f-22.2)^2 + 8.5) + ...
              10.6/((f-183.3)^2 + 9.0) + 8.9/((f-325.4)^2 + 26.3)) * f^2 * rho * 1e-4;
    
    % 总比衰减
    gamma_0 = gamma_O + gamma_w;
    
    % 大气压力和温度修正
    rp = P / 1013.25;
    rt = 288 / T;
    
    gamma_0 = gamma_0 * rp^2 * rt^2.5;
    
    % 等效路径高度 (简化模型)
    h0_oxygen = 6;  % 氧气等效高度 (km)
    h0_water = 2.1; % 水汽等效高度 (km)
    
    % 考虑地球站高度
    h_km = h / 1000;
    h_eff = (h0_oxygen + h0_water) / 2 * exp(-h_km/2);
    
    % 斜路径长度
    L_path = h_eff / sin(el_rad);
    
    % 总气体衰减
    A_g = gamma_0 * L_path;
end

function A_c = calculateCloudAttenuation(f, el, L, T)
% calculateCloudAttenuation - 计算云雾衰减
% 基于ITU-R P.840模型
    
    % 转换单位
    el_rad = deg2rad(el);
    
    % 计算液态水比衰减系数 Kl (dB/(kg/m²))
    % Rayleigh近似
    theta = 300 / T;
    
    % 水的复介电常数参数
    epsilon_0 = 77.6 + 103.3 * (theta - 1);
    epsilon_1 = 0.0671 * epsilon_0;
    epsilon_2 = 3.52;
    
    fp = 20.09 - 142 * (theta - 1) + 294 * (theta - 1)^2;  % 主弛豫频率 (GHz)
    fs = 590 - 1500 * (theta - 1);                          % 次弛豫频率 (GHz)
    
    % 复介电常数的虚部
    epsilon_prime = (epsilon_0 - epsilon_1) / (1 + (f/fp)^2) + ...
                   (epsilon_1 - epsilon_2) / (1 + (f/fs)^2) + epsilon_2;
    epsilon_double = f * ((epsilon_0 - epsilon_1) / (fp * (1 + (f/fp)^2)) + ...
                         (epsilon_1 - epsilon_2) / (fs * (1 + (f/fs)^2)));
    
    eta = (2 + epsilon_prime) / epsilon_double;
    
    % 比衰减系数
    Kl = 0.819 * f / (epsilon_double * (1 + eta^2));
    
    % 云雾衰减
    A_c = Kl * L / sin(el_rad);
end

function A_r = calculateRainAttenuation(f, el, lat, h, R, pol, tau)
% calculateRainAttenuation - 计算降雨衰减
% 基于ITU-R P.838和P.839
    
    % 转换单位
    el_rad = deg2rad(el);
    lat_rad = deg2rad(lat);
    
    % 获取k和alpha系数 (ITU-R P.838)
    % 这里使用简化的拟合公式
    [k, alpha] = getRainCoefficients(f, pol, tau);
    
    % 计算比衰减 (dB/km)
    gamma_R = k * R^alpha;
    
    % 计算雨高 (ITU-R P.839)
    if abs(lat) < 23
        h_R = 5;  % 热带地区 (km)
    else
        h_R = 5 - 0.075 * (abs(lat) - 23);  % 温带和寒带
    end
    h_R = max(h_R, 0) * 1000;  % 转换为米
    
    % 斜路径长度
    L_S = (h_R - h) / sin(el_rad) / 1000;  % km
    L_S = max(L_S, 0);
    
    % 水平路径调整因子
    L_G = L_S * cos(el_rad);
    
    % 有效路径长度
    r_001 = 1 / (0.477 * L_S^0.633 * R^(0.073 * alpha) * f^0.123 - 10.579 * (1 - exp(-0.024 * h/1000)));
    L_eff = L_S * r_001;
    
    % 降雨衰减
    A_r = gamma_R * L_eff;
end

function [k, alpha] = getRainCoefficients(f, pol, tau)
% getRainCoefficients - 获取降雨比衰减系数
% 基于ITU-R P.838-3表1和表2
    
    % 水平和垂直极化的系数 (简化表格插值)
    % 实际应用中应使用完整的ITU-R P.838表格
    if f < 2.9
        kH = 0.0000387 * f^0.0 + 0.000352 * f^1.0;
        alphaH = 0.912 + 0.0 * f;
        kV = 0.0000868 * f^0.0 + 0.000335 * f^1.0;
        alphaV = 0.880 + 0.0 * f;
    elseif f < 54.0
        % 使用对数插值
        log_kH = -5.33980 + 1.17372 * log10(f) - 0.00586 * (log10(f))^2;
        kH = 10^log_kH;
        alphaH = 0.8571 + 0.0562 * log10(f) - 0.0053 * (log10(f))^2;
        
        log_kV = -5.06978 + 1.07274 * log10(f) + 0.00224 * (log10(f))^2;
        kV = 10^log_kV;
        alphaV = 0.8810 + 0.0435 * log10(f) + 0.0007 * (log10(f))^2;
    else
        kH = 4.21;
        alphaH = 0.72;
        kV = 4.09;
        alphaV = 0.71;
    end
    
    % 根据极化方式计算
    if pol == 'H'
        k = kH;
        alpha = alphaH;
    elseif pol == 'V'
        k = kV;
        alpha = alphaV;
    else  % 圆极化
        k = (kH + kV) / 2;
        alpha = (alphaH * kH + alphaV * kV) / (kH + kV);
    end
end

function A_s = calculateScintillation(f, el, h, T, rho, p)
% calculateScintillation - 计算闪烁衰减
% 基于ITU-R P.618闪烁模型
    
    % 转换单位
    el_rad = deg2rad(el);
    
    % 计算湿项折射率 (N-units)
    N_wet = 3.732e5 * rho / T^2;
    
    % 信号增强的标准差 (dB)
    sigma_ref = 3.6e-3 + 1e-4 * N_wet;
    sigma = sigma_ref * f^(7/12) * (sin(el_rad))^(-1.2);
    
    % 考虑天线直径效应 (假设小天线)
    % 对于大天线,需要进一步修正
    
    % 时间百分比因子
    if p < 50
        a_p = -0.061 * (log10(p))^3 + 0.072 * (log10(p))^2 - 1.71 * log10(p) + 3.0;
    else
        a_p = 0;  % 高时间百分比闪烁效应很小
    end
    
    % 闪烁衰减 (负值表示信号增强,取其幅度)
    A_s = a_p * sigma;
    
    % 闪烁主要影响低仰角,高仰角时效应减弱
    if elevation > 30
        A_s = A_s * 0.5;  % 简化的仰角修正
    end
end

function R = estimateRainRate(lat, lon, p)
% estimateRainRate - 根据气候区域估算降雨率
% 这是一个简化的估算,实际应使用ITU-R P.837的全球降雨率数据
    
    % 根据纬度大致估算气候区域
    lat_abs = abs(lat);
    
    R = zeros(size(p));
    for i = 1:length(p)
        if lat_abs < 23  % 热带
            R(i) = 95 * p(i)^(-0.03 * log10(p(i))^2 - 0.4 * log10(p(i)) - 1.0);
        elseif lat_abs < 35  % 亚热带
            R(i) = 50 * p(i)^(-0.03 * log10(p(i))^2 - 0.4 * log10(p(i)) - 1.0);
        elseif lat_abs < 50  % 温带
            R(i) = 35 * p(i)^(-0.03 * log10(p(i))^2 - 0.4 * log10(p(i)) - 1.0);
        else  % 寒带
            R(i) = 15 * p(i)^(-0.03 * log10(p(i))^2 - 0.4 * log10(p(i)) - 1.0);
        end
    end
    
    % 确保降雨率为正
    R = max(R, 0);
end

% 自定义验证函数
function mustBeInRange(value, lower, upper)
% mustBeInRange - 验证数值在指定范围内
    if any(value < lower) || any(value > upper)
        error('数值必须在 %.3f 到 %.3f 之间', lower, upper);
    end
end
