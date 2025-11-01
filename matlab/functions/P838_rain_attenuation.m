function [gamma_R, A, k, alpha] = P838_rain_attenuation(frequency, polarization, rain_rate, path_length, options)
% P838_rain_attenuation - 根据ITU-R P.838建议书计算降雨引起的特定衰减
%
% 详细说明：
%   本函数实现ITU-R P.838-3建议书中的降雨特定衰减模型，用于计算
%   1-1000 GHz频率范围内无线电波因降雨引起的特定衰减。模型通过
%   频率和极化方式相关的系数k和α，根据降雨率计算特定衰减。
%
% 语法：
%   gamma_R = P838_rain_attenuation(frequency, polarization, rain_rate, path_length)
%   [gamma_R, A] = P838_rain_attenuation(frequency, polarization, rain_rate, path_length)
%   [gamma_R, A, k, alpha] = P838_rain_attenuation(frequency, polarization, rain_rate, path_length)
%   [...] = P838_rain_attenuation(..., 'tilt_angle', tau, 'path_elevation', theta)
%
% 输入参数：
%   frequency     - [double 标量或数组] 工作频率 (GHz)，范围：1-1000 GHz
%   polarization  - [char 或 double] 极化方式
%                   'H' 或 'h': 水平极化
%                   'V' 或 'v': 垂直极化
%                   'C' 或 'c': 圆极化
%                   数值: 极化倾斜角 τ (度，相对于水平面，0-90)
%   rain_rate     - [double 标量或数组] 降雨率 (mm/h)，必须为非负数
%   path_length   - [double 标量或数组] 路径长度 (km)，必须为正数
%   options       - [可选参数]
%                   .tilt_angle: [double] 极化倾斜角 τ (度)，默认值根据polarization确定
%                   .path_elevation: [double] 路径仰角 θ (度)，默认值：0
%
% 输出参数：
%   gamma_R - [double 数组] 特定衰减 (dB/km)
%   A       - [double 数组] 路径总衰减 (dB)，等于 gamma_R × path_length
%   k       - [double 数组] 频率和极化相关的系数k
%   alpha   - [double 数组] 频率和极化相关的指数α
%
% 示例：
%   % 示例 1：计算12 GHz水平极化在50 mm/h降雨率下的衰减
%   [gamma_R, A] = P838_rain_attenuation(12, 'H', 50, 10);
%   fprintf('特定衰减: %.4f dB/km\n', gamma_R);
%   fprintf('10公里路径总衰减: %.4f dB\n', A);
%
%   % 示例 2：计算多个频率下的衰减
%   freq = [10, 20, 30, 40];
%   gamma_R = P838_rain_attenuation(freq, 'V', 25, 1);
%
%   % 示例 3：使用极化倾斜角
%   gamma_R = P838_rain_attenuation(20, 45, 30, 5);  % 45度倾斜
%
%   % 示例 4：计算不同降雨率下的衰减曲线
%   R = 1:100;  % 降雨率从1到100 mm/h
%   gamma = P838_rain_attenuation(12, 'H', R, 1);
%   plot(R, gamma);
%
% 另见：
%   ITU-R P.838-3, P.837, P.618
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0
% 参考：ITU-R Recommendation P.838-3 (2005)

    % 参数验证
    arguments
        frequency (:,:) double {mustBePositive, mustBeInRange(frequency, 1, 1000)}
        polarization  % char 或 double，稍后验证
        rain_rate (:,:) double {mustBeNonnegative}
        path_length (:,:) double {mustBePositive}
        options.tilt_angle (1,1) double {mustBeInRange(options.tilt_angle, 0, 90)} = NaN
        options.path_elevation (1,1) double {mustBeInRange(options.path_elevation, 0, 90)} = 0
    end
    
    % 验证和解析极化参数
    if ischar(polarization) || isstring(polarization)
        polarization = char(polarization);
        switch upper(polarization)
            case 'H'
                tau = 0;  % 水平极化
            case 'V'
                tau = 90;  % 垂直极化
            case 'C'
                tau = 45;  % 圆极化
            otherwise
                error('P838:InvalidPolarization', ...
                      '极化参数必须是 ''H'', ''V'', ''C'' 或数值角度');
        end
    elseif isnumeric(polarization)
        if polarization < 0 || polarization > 90
            error('P838:InvalidPolarization', ...
                  '极化倾斜角必须在 0-90 度范围内');
        end
        tau = polarization;
    else
        error('P838:InvalidPolarization', ...
              '极化参数类型无效');
    end
    
    % 如果用户指定了tilt_angle，则覆盖tau
    if ~isnan(options.tilt_angle)
        tau = options.tilt_angle;
    end
    
    % 路径仰角（相对于水平面）
    theta = options.path_elevation;
    
    % 确保所有输入数组维度兼容
    [frequency, rain_rate, path_length] = checkAndExpandInputs(frequency, rain_rate, path_length);
    
    % 步骤 1: 计算k和α系数
    % ITU-R P.838-3 表1和表2中的系数
    
    % k系数的计算参数（水平极化）
    kH_coef = struct(...
        'a', [-5.33980, -0.35351, -0.23789, -0.94158], ...
        'b', [-0.10008, 1.26970, 0.86036, 0.64552], ...
        'c', [1.13098, 0.45400, 0.15354, 0.16817], ...
        'm', -0.18961, ...
        'C', 0.71147);
    
    % k系数的计算参数（垂直极化）
    kV_coef = struct(...
        'a', [-3.80595, -3.44965, -0.39902, 0.50167], ...
        'b', [0.56934, -0.22911, 0.73042, 1.07319], ...
        'c', [0.81061, 0.51059, 0.11899, 0.27195], ...
        'm', -0.16398, ...
        'C', 0.63297);
    
    % α系数的计算参数（水平极化）
    alphaH_coef = struct(...
        'a', [-0.14318, -0.35351, 0.07829, 0.56727], ...
        'b', [1.82442, 0.77564, 0.63773, -0.96230], ...
        'c', [0.63297, 0.19822, 0.13164, 0.47952], ...
        'm', -0.053739, ...
        'C', 0.83433);
    
    % α系数的计算参数（垂直极化）
    alphaV_coef = struct(...
        'a', [-0.07771, 0.56727, -0.20238, -0.71960], ...
        'b', [2.33840, 0.95545, 1.14520, 0.15354], ...
        'c', [0.76284, 0.54039, 0.26809, 0.11645], ...
        'm', 0.00649, ...
        'C', 0.61154);
    
    % 计算k_H, k_V, alpha_H, alpha_V
    log_kH = computeCoefficient(frequency, kH_coef);
    log_kV = computeCoefficient(frequency, kV_coef);
    alphaH = computeCoefficient(frequency, alphaH_coef);
    alphaV = computeCoefficient(frequency, alphaV_coef);
    
    % 转换为线性值
    kH = 10.^log_kH;
    kV = 10.^log_kV;
    
    % 步骤 2: 根据极化方式计算k和α
    if tau == 0
        % 水平极化
        k = kH;
        alpha = alphaH;
    elseif tau == 90
        % 垂直极化
        k = kV;
        alpha = alphaV;
    else
        % 倾斜线性极化或圆极化
        % 将角度转换为弧度
        tau_rad = deg2rad(tau);
        theta_rad = deg2rad(theta);
        
        % 计算k和α（ITU-R P.838-3 方程 (4) 和 (5)）
        k = (kH + kV + (kH - kV) .* cos(tau_rad).^2 .* cos(2*theta_rad)) / 2;
        
        % 计算α时需要先计算分子和分母
        numerator = kH .* alphaH + kV .* alphaV + ...
                    (kH .* alphaH - kV .* alphaV) .* cos(tau_rad).^2 .* cos(2*theta_rad);
        alpha = numerator ./ (2 * k);
    end
    
    % 步骤 3: 计算特定衰减
    % γ_R = k * R^α (dB/km)
    gamma_R = k .* (rain_rate .^ alpha);
    
    % 处理降雨率为零的情况
    gamma_R(rain_rate == 0) = 0;
    
    % 步骤 4: 计算路径总衰减（如果需要）
    if nargout > 1
        A = gamma_R .* path_length;
    end

end

%% 局部函数

function coef_value = computeCoefficient(frequency, coef_struct)
% computeCoefficient - 使用ITU-R P.838公式计算系数
%
% 输入：
%   frequency    - 频率 (GHz)
%   coef_struct  - 包含系数a, b, c, m, C的结构体
%
% 输出：
%   coef_value   - 计算得到的系数值

    % 计算对数频率
    f_log = log10(frequency);
    
    % 初始化结果
    coef_value = zeros(size(frequency));
    
    % 计算四项高斯和
    % Σ(j=1 to 4) a_j * exp(-((f_log - b_j)/c_j)^2)
    for j = 1:4
        term = coef_struct.a(j) * ...
               exp(-((f_log - coef_struct.b(j)) ./ coef_struct.c(j)).^2);
        coef_value = coef_value + term;
    end
    
    % 添加线性项
    % m * f_log + C
    coef_value = coef_value + coef_struct.m * f_log + coef_struct.C;
    
end

function [out1, out2, out3] = checkAndExpandInputs(in1, in2, in3)
% checkAndExpandInputs - 检查并扩展输入数组以确保维度兼容
%
% 输入：
%   in1, in2, in3 - 输入数组
%
% 输出：
%   out1, out2, out3 - 维度兼容的输出数组

    % 获取每个输入的大小
    size1 = size(in1);
    size2 = size(in2);
    size3 = size(in3);
    
    % 如果所有输入都是标量或大小相同，直接返回
    if isequal(size1, size2, size3) || ...
       (isscalar(in1) && isscalar(in2) && isscalar(in3))
        out1 = in1;
        out2 = in2;
        out3 = in3;
        return;
    end
    
    % 确定输出大小（取最大维度）
    if ~isscalar(in1)
        outSize = size1;
    elseif ~isscalar(in2)
        outSize = size2;
    else
        outSize = size3;
    end
    
    % 扩展标量输入
    if isscalar(in1)
        out1 = repmat(in1, outSize);
    else
        out1 = in1;
        if ~isequal(size(out1), outSize)
            error('P838:DimensionMismatch', '输入数组维度不兼容');
        end
    end
    
    if isscalar(in2)
        out2 = repmat(in2, outSize);
    else
        out2 = in2;
        if ~isequal(size(out2), outSize)
            error('P838:DimensionMismatch', '输入数组维度不兼容');
        end
    end
    
    if isscalar(in3)
        out3 = repmat(in3, outSize);
    else
        out3 = in3;
        if ~isequal(size(out3), outSize)
            error('P838:DimensionMismatch', '输入数组维度不兼容');
        end
    end
    
end

function mustBeInRange(value, lower, upper)
% mustBeInRange - 验证数值在指定范围内
%
% 输入：
%   value - 要验证的值
%   lower - 下限
%   upper - 上限

    if any(value < lower | value > upper)
        error('Value must be in range [%g, %g]', lower, upper);
    end
    
end
