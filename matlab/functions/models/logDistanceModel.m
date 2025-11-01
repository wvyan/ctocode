function loss = logDistanceModel(distance, pathLossExponent, referenceDistance, referenceLoss, options)
% logDistanceModel - 计算Log-Distance路径损耗模型
%
% 详细说明：
%   Log-Distance模型是一个通用的经验模型，通过路径损耗指数来适应
%   不同的传播环境。该模型灵活性高，可以通过实测数据进行参数标定。
%   可选地包含阴影衰落效应（对数正态分布）。
%
% 语法：
%   loss = logDistanceModel(distance, pathLossExponent, referenceDistance, referenceLoss)
%   loss = logDistanceModel(distance, pathLossExponent, referenceDistance, referenceLoss, options)
%
% 输入参数：
%   distance          - [double 数组] 传播距离，与referenceDistance单位相同
%   pathLossExponent  - [double 标量] 路径损耗指数 n（范围：2.0-6.0）
%   referenceDistance - [double 标量] 参考距离 d0（通常为1m或100m）
%   referenceLoss     - [double 标量] 参考距离处的路径损耗，单位：dB
%   options           - [struct, 可选] 选项结构体，包含以下字段：
%                       .shadowFading: [logical] 是否包含阴影衰落，默认：false
%                       .shadowStd: [double] 阴影衰落标准差（dB），默认：8
%
% 输出参数：
%   loss - [double 数组] 路径损耗，单位：dB，与distance大小相同
%
% 数学模型：
%   L(dB) = L0 + 10*n*log10(d/d0) + X_sigma
%   
%   其中 X_sigma 为阴影衰落（可选），服从正态分布 N(0, sigma^2)
%
% 典型路径损耗指数参考：
%   自由空间：n = 2.0
%   城市蜂窝：n = 2.7 - 3.5
%   建筑物内视距：n = 1.6 - 1.8
%   建筑物内非视距：n = 4.0 - 6.0
%   工厂内：n = 2.0 - 3.0
%
% 示例：
%   % 示例 1：城市环境（n=3.0）
%   distances = 1:10:1000;  % 米
%   L0 = 40;  % 参考距离1m处的损耗
%   losses = logDistanceModel(distances, 3.0, 1, L0);
%   semilogx(distances, losses);
%
%   % 示例 2：包含阴影衰落
%   opts.shadowFading = true;
%   opts.shadowStd = 8;
%   losses_shadow = logDistanceModel(distances, 3.0, 1, L0, opts);
%   semilogx(distances, losses, distances, losses_shadow);
%   legend('无阴影衰落', '有阴影衰落');
%
%   % 示例 3：对比不同环境
%   d = 1:10:500;
%   loss_los = logDistanceModel(d, 1.8, 1, 40);      % 室内视距
%   loss_nlos = logDistanceModel(d, 4.5, 1, 40);     % 室内非视距
%   loss_urban = logDistanceModel(d, 3.2, 1, 40);    % 城市
%   semilogx(d, loss_los, d, loss_nlos, d, loss_urban);
%   legend('室内视距(n=1.8)', '室内非视距(n=4.5)', '城市(n=3.2)');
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
        pathLossExponent (1,1) double {mustBePositive, mustBeFinite}
        referenceDistance (1,1) double {mustBePositive, mustBeFinite}
        referenceLoss (1,1) double {mustBeFinite}
        options.shadowFading (1,1) logical = false
        options.shadowStd (1,1) double {mustBeNonnegative, mustBeFinite} = 8
    end
    
    % 检查路径损耗指数范围
    if pathLossExponent < 1.5 || pathLossExponent > 6.5
        warning('路径损耗指数 %.2f 可能超出典型范围（1.5-6.5）', pathLossExponent);
    end
    
    % 检查距离是否大于参考距离
    if any(distance < referenceDistance)
        warning('部分距离小于参考距离，结果可能不准确');
    end
    
    % 计算基本路径损耗（不含阴影衰落）
    % L(dB) = L0 + 10*n*log10(d/d0)
    loss = referenceLoss + 10 * pathLossExponent * log10(distance / referenceDistance);
    
    % 如果需要，添加阴影衰落
    if options.shadowFading
        % 生成服从正态分布的阴影衰落
        % X_sigma ~ N(0, sigma^2)
        shadowFadingValues = options.shadowStd * randn(size(distance));
        loss = loss + shadowFadingValues;
    end
    
    % 检查结果有效性
    if any(~isfinite(loss(:)))
        warning('计算结果包含无效值（Inf或NaN），请检查输入参数');
    end

end
