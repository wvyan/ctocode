function L_bf = P525_free_space_loss(frequency, distance, freq_unit, dist_unit)
% P525_free_space_loss 计算 ITU-R P.525 自由空间基本传输损耗
%
% 描述：
%   根据 ITU-R P.525 建议书计算自由空间中的基本传输损耗。
%   该模型适用于理想的自由空间传播条件，即无障碍物、无反射、无大气吸收的环境。
%
% 语法：
%   L_bf = P525_free_space_loss(frequency, distance)
%   L_bf = P525_free_space_loss(frequency, distance, freq_unit, dist_unit)
%
% 输入参数：
%   frequency  - 频率值（标量或数组）
%   distance   - 距离值（标量或数组）
%   freq_unit  - 频率单位（可选），默认 'MHz'
%                支持: 'Hz', 'kHz', 'MHz', 'GHz'
%   dist_unit  - 距离单位（可选），默认 'km'
%                支持: 'm', 'km'
%
% 输出参数：
%   L_bf       - 自由空间基本传输损耗（dB）
%
% 公式：
%   L_bf = 32.45 + 20*log10(f_MHz) + 20*log10(d_km)
%
%   其中：
%     f_MHz - 频率（MHz）
%     d_km  - 距离（km）
%
% 示例：
%   % 示例 1: 计算 900 MHz, 10 km 的路径损耗
%   loss = P525_free_space_loss(900, 10);
%
%   % 示例 2: 使用 GHz 和 m 作为单位
%   loss = P525_free_space_loss(2.4, 100, 'GHz', 'm');
%
%   % 示例 3: 批量计算多个距离的路径损耗
%   distances = [1, 5, 10, 20, 50];  % km
%   losses = P525_free_space_loss(900, distances);
%
% 参考文献：
%   ITU-R Recommendation P.525-4 (08/2019)
%   "Calculation of free-space attenuation"
%
% 另见：
%   matlab/examples/P525_free_space_loss_example.m
%   matlab/tests/test_P525_free_space_loss.m
%
% 作者: ITU-R P.525 实现
% 日期: 2024

    % 设置默认参数
    if nargin < 3
        freq_unit = 'MHz';  % 默认频率单位为 MHz
    end
    
    if nargin < 4
        dist_unit = 'km';   % 默认距离单位为 km
    end
    
    % 输入验证：检查参数数量
    if nargin < 2
        error('P525_free_space_loss:NotEnoughInputs', ...
              '至少需要两个输入参数：频率和距离');
    end
    
    % 输入验证：检查频率是否为正数
    if any(frequency(:) <= 0)
        error('P525_free_space_loss:InvalidFrequency', ...
              '频率必须为正数');
    end
    
    % 输入验证：检查距离是否为正数
    if any(distance(:) <= 0)
        error('P525_free_space_loss:InvalidDistance', ...
              '距离必须为正数');
    end
    
    % 输入验证：检查频率和距离的维度兼容性
    if ~isscalar(frequency) && ~isscalar(distance)
        if ~isequal(size(frequency), size(distance))
            error('P525_free_space_loss:DimensionMismatch', ...
                  '当频率和距离都是数组时，它们的维度必须相同');
        end
    end
    
    % 输入验证：检查频率单位
    valid_freq_units = {'Hz', 'kHz', 'MHz', 'GHz'};
    if ~ismember(freq_unit, valid_freq_units)
        error('P525_free_space_loss:InvalidFreqUnit', ...
              '不支持的频率单位。支持的单位: Hz, kHz, MHz, GHz');
    end
    
    % 输入验证：检查距离单位
    valid_dist_units = {'m', 'km'};
    if ~ismember(dist_unit, valid_dist_units)
        error('P525_free_space_loss:InvalidDistUnit', ...
              '不支持的距离单位。支持的单位: m, km');
    end
    
    % 单位转换：将频率转换为 MHz
    switch freq_unit
        case 'Hz'
            f_MHz = frequency / 1e6;
        case 'kHz'
            f_MHz = frequency / 1e3;
        case 'MHz'
            f_MHz = frequency;
        case 'GHz'
            f_MHz = frequency * 1e3;
    end
    
    % 单位转换：将距离转换为 km
    switch dist_unit
        case 'm'
            d_km = distance / 1e3;
        case 'km'
            d_km = distance;
    end
    
    % 计算自由空间路径损耗
    % 使用 ITU-R P.525 公式：L_bf = 32.45 + 20*log10(f_MHz) + 20*log10(d_km)
    %
    % 物理意义：
    %   - 32.45 dB 是常数项，来源于 20*log10(4*pi*1MHz*1km/c)
    %     其中 c 是光速 (3×10^8 m/s)
    %   - 20*log10(f_MHz) 表示频率对损耗的贡献（频率越高，损耗越大）
    %   - 20*log10(d_km) 表示距离对损耗的贡献（距离的平方关系）
    
    L_bf = 32.45 + 20 * log10(f_MHz) + 20 * log10(d_km);
    
    % 结果验证：检查是否存在无效值（NaN 或 Inf）
    if any(~isfinite(L_bf(:)))
        warning('P525_free_space_loss:InvalidResult', ...
                '计算结果包含无效值 (NaN 或 Inf)，请检查输入参数');
    end

end
