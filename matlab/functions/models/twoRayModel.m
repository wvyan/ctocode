function loss = twoRayModel(distance, frequency, txHeight, rxHeight, options)
% twoRayModel - 计算双射线地面反射模型的路径损耗
%
% 详细说明：
%   双射线模型考虑了直射路径和地面反射路径的影响，
%   比自由空间模型更接近实际地面移动通信环境。
%   该模型在距离超过临界距离后使用，近距离使用自由空间模型。
%
% 语法：
%   loss = twoRayModel(distance, frequency, txHeight, rxHeight)
%   loss = twoRayModel(distance, frequency, txHeight, rxHeight, options)
%
% 输入参数：
%   distance  - [double 数组] 传播距离，单位：km
%   frequency - [double 标量] 频率，单位：MHz
%   txHeight  - [double 标量] 发射天线高度，单位：m
%   rxHeight  - [double 标量] 接收天线高度，单位：m
%   options   - [struct, 可选] 选项结构体，包含以下字段：
%               .distanceUnit: [char] 距离单位，'km'（默认）或 'm'
%
% 输出参数：
%   loss - [double 数组] 路径损耗，单位：dB，与distance大小相同
%
% 数学模型：
%   临界距离：dc = 4 * pi * ht * hr / lambda
%   当 d < dc 时，使用自由空间模型
%   当 d >= dc 时，L(dB) = 40*log10(d) - 20*log10(ht) - 20*log10(hr)
%
% 示例：
%   % 示例 1：基站天线高度30m，移动台高度1.5m
%   distances = 0.1:0.1:10;  % km
%   losses = twoRayModel(distances, 900, 30, 1.5);
%   plot(distances, losses);
%
%   % 示例 2：与自由空间模型对比
%   d = 0.1:0.1:10;
%   loss_2ray = twoRayModel(d, 1800, 40, 2);
%   loss_fs = freeSpacePathLoss(d, 1800);
%   plot(d, loss_2ray, d, loss_fs);
%   legend('双射线模型', '自由空间模型');
%
% 另见：
%   freeSpacePathLoss, okumuraHataModel
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证
    arguments
        distance (:,:) double {mustBePositive, mustBeFinite}
        frequency (1,1) double {mustBePositive, mustBeFinite}
        txHeight (1,1) double {mustBePositive, mustBeFinite}
        rxHeight (1,1) double {mustBePositive, mustBeFinite}
        options.distanceUnit char {mustBeMember(options.distanceUnit, {'km', 'm'})} = 'km'
    end
    
    % 将距离统一转换为米
    if strcmp(options.distanceUnit, 'km')
        distance_m = distance * 1000;
    else
        distance_m = distance;
    end
    
    % 计算波长（米）
    c = 3e8;  % 光速，m/s
    frequency_hz = frequency * 1e6;  % 转换为Hz
    lambda = c / frequency_hz;
    
    % 计算临界距离（米）
    criticalDistance = (4 * pi * txHeight * rxHeight) / lambda;
    
    % 初始化损耗数组
    loss = zeros(size(distance_m));
    
    % 对于小于临界距离的，使用自由空间模型
    idx_near = distance_m < criticalDistance;
    if any(idx_near(:))
        opts_fs.unit = 'm';
        loss(idx_near) = freeSpacePathLoss(distance_m(idx_near), frequency, opts_fs);
    end
    
    % 对于大于等于临界距离的，使用双射线模型
    idx_far = distance_m >= criticalDistance;
    if any(idx_far(:))
        % 双射线模型公式：L(dB) = 40*log10(d) - 20*log10(ht) - 20*log10(hr)
        loss(idx_far) = 40 * log10(distance_m(idx_far)) - ...
                        20 * log10(txHeight) - ...
                        20 * log10(rxHeight);
    end
    
    % 检查天线高度是否合理
    if txHeight < 1 || txHeight > 300
        warning('发射天线高度 %.2f m 可能超出合理范围（1-300 m）', txHeight);
    end
    
    if rxHeight < 0.5 || rxHeight > 10
        warning('接收天线高度 %.2f m 可能超出合理范围（0.5-10 m）', rxHeight);
    end

end
