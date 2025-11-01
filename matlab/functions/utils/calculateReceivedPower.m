function rxPower = calculateReceivedPower(txPower, pathLoss, txGain, rxGain)
% calculateReceivedPower - 计算接收功率
%
% 详细说明：
%   根据发射功率、路径损耗和天线增益计算接收功率。
%   使用链路预算方程：Pr = Pt + Gt + Gr - L
%   所有参数均以dB或dBm为单位。
%
% 语法：
%   rxPower = calculateReceivedPower(txPower, pathLoss)
%   rxPower = calculateReceivedPower(txPower, pathLoss, txGain, rxGain)
%
% 输入参数：
%   txPower  - [double 标量/数组] 发射功率，单位：dBm
%   pathLoss - [double 数组] 路径损耗，单位：dB
%   txGain   - [double 标量, 可选] 发射天线增益，单位：dBi，默认：0
%   rxGain   - [double 标量, 可选] 接收天线增益，单位：dBi，默认：0
%
% 输出参数：
%   rxPower - [double 数组] 接收功率，单位：dBm，与pathLoss大小相同
%
% 数学模型：
%   Pr(dBm) = Pt(dBm) + Gt(dBi) + Gr(dBi) - L(dB)
%
% 示例：
%   % 示例 1：基本计算（无天线增益）
%   txPower = 33;  % dBm (约2W)
%   pathLoss = 120;  % dB
%   rxPower = calculateReceivedPower(txPower, pathLoss);
%   fprintf('接收功率：%.2f dBm\n', rxPower);
%
%   % 示例 2：包含天线增益
%   txGain = 15;  % dBi（定向天线）
%   rxGain = 0;   % dBi（全向天线）
%   rxPower = calculateReceivedPower(33, 120, txGain, rxGain);
%
%   % 示例 3：多个距离点
%   distances = 1:0.5:10;
%   losses = freeSpacePathLoss(distances, 900);
%   rxPowers = calculateReceivedPower(40, losses, 12, 2);
%   plot(distances, rxPowers);
%   xlabel('距离 (km)');
%   ylabel('接收功率 (dBm)');
%
% 另见：
%   freeSpacePathLoss, dBmToWatt, wattTodBm
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证
    arguments
        txPower (:,:) double {mustBeFinite}
        pathLoss (:,:) double {mustBeFinite}
        txGain (1,1) double {mustBeFinite} = 0
        rxGain (1,1) double {mustBeFinite} = 0
    end
    
    % 检查天线增益范围（给出警告但不中断）
    if txGain < -10 || txGain > 30
        warning('发射天线增益 %.2f dBi 可能超出典型范围（-10 到 30 dBi）', txGain);
    end
    
    if rxGain < -10 || rxGain > 20
        warning('接收天线增益 %.2f dBi 可能超出典型范围（-10 到 20 dBi）', rxGain);
    end
    
    % 计算接收功率
    % Pr(dBm) = Pt(dBm) + Gt(dBi) + Gr(dBi) - L(dB)
    rxPower = txPower + txGain + rxGain - pathLoss;
    
    % 检查接收功率是否合理
    if any(rxPower > txPower(:))
        warning('接收功率大于发射功率，请检查输入参数');
    end
    
    % 检查结果有效性
    if any(~isfinite(rxPower(:)))
        warning('计算结果包含无效值（Inf或NaN），请检查输入参数');
    end

end
