function powerDBm = wattTodBm(powerWatt)
% wattTodBm - 将功率从瓦特转换为dBm
%
% 详细说明：
%   将以瓦特为单位的功率值转换为dBm（毫瓦分贝）。
%   转换公式：P(dBm) = 10*log10(P(W)) + 30
%
% 语法：
%   powerDBm = wattTodBm(powerWatt)
%
% 输入参数：
%   powerWatt - [double 数组] 功率值，单位：瓦特，必须为正数
%
% 输出参数：
%   powerDBm - [double 数组] 功率值，单位：dBm，与输入大小相同
%
% 示例：
%   % 示例 1：转换单个值
%   p_dbm = wattTodBm(1);  % 1 W = 30 dBm
%
%   % 示例 2：转换数组
%   p_watt = [0.001, 0.01, 0.1, 1, 10];
%   p_dbm = wattTodBm(p_watt);
%   disp(p_dbm);
%
% 另见：
%   dBmToWatt, calculateReceivedPower
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证
    arguments
        powerWatt (:,:) double {mustBePositive, mustBeFinite}
    end
    
    % 转换公式：P(dBm) = 10*log10(P(W)) + 30
    powerDBm = 10 * log10(powerWatt) + 30;
    
    % 检查结果有效性
    if any(~isfinite(powerDBm(:)))
        warning('转换结果包含无效值（Inf或NaN），请检查输入');
    end

end
