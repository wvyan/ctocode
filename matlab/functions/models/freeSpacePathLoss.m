function loss = freeSpacePathLoss(distance, frequency, options)
% freeSpacePathLoss - 计算自由空间路径损耗
%
% 详细说明：
%   计算电磁波在自由空间中传播的路径损耗（FSPL）。
%   该模型适用于视距传播且无障碍物的理想环境，是最基本的电波传播模型。
%   常用于卫星通信、微波链路等应用场景。
%
% 语法：
%   loss = freeSpacePathLoss(distance, frequency)
%   loss = freeSpacePathLoss(distance, frequency, options)
%
% 输入参数：
%   distance  - [double 数组] 传播距离，单位：km
%   frequency - [double 标量] 频率，单位：MHz
%   options   - [struct, 可选] 选项结构体，包含以下字段：
%               .unit: [char] 距离单位，'km'（默认）或 'm'
%
% 输出参数：
%   loss - [double 数组] 路径损耗，单位：dB，与distance大小相同
%
% 数学模型：
%   FSPL(dB) = 32.45 + 20*log10(f_MHz) + 20*log10(d_km)
%
% 示例：
%   % 示例 1：计算1公里处的路径损耗
%   loss = freeSpacePathLoss(1, 900);
%
%   % 示例 2：计算多个距离的路径损耗
%   distances = 0.1:0.1:10;  % 0.1到10公里
%   losses = freeSpacePathLoss(distances, 1800);
%   plot(distances, losses);
%
%   % 示例 3：使用米作为单位
%   opts.unit = 'm';
%   loss = freeSpacePathLoss(1000, 900, opts);  % 1000米
%
% 另见：
%   twoRayModel, logDistanceModel
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证
    arguments
        distance (:,:) double {mustBePositive, mustBeFinite}
        frequency (1,1) double {mustBePositive, mustBeFinite}
        options.unit char {mustBeMember(options.unit, {'km', 'm'})} = 'km'
    end
    
    % 将距离统一转换为公里
    if strcmp(options.unit, 'm')
        distance_km = distance / 1000;
    else
        distance_km = distance;
    end
    
    % 检查频率范围（给出警告但不中断）
    if frequency < 10 || frequency > 100000
        warning('频率 %.2f MHz 超出典型应用范围（10 MHz - 100 GHz）', frequency);
    end
    
    % 计算自由空间路径损耗
    % FSPL(dB) = 32.45 + 20*log10(f_MHz) + 20*log10(d_km)
    loss = 32.45 + 20 * log10(frequency) + 20 * log10(distance_km);
    
    % 检查结果有效性
    if any(~isfinite(loss(:)))
        warning('计算结果包含无效值（Inf或NaN），请检查输入参数');
    end

end
