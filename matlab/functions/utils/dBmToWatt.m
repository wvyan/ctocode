function powerWatt = dBmToWatt(powerDBm)
% dBmToWatt - 将功率从dBm转换为瓦特
%
% 详细说明：
%   将以dBm（毫瓦分贝）为单位的功率值转换为瓦特。
%   转换公式：P(W) = 10^((P(dBm) - 30) / 10)
%
% 语法：
%   powerWatt = dBmToWatt(powerDBm)
%
% 输入参数：
%   powerDBm - [double 数组] 功率值，单位：dBm
%
% 输出参数：
%   powerWatt - [double 数组] 功率值，单位：瓦特，与输入大小相同
%
% 示例：
%   % 示例 1：转换单个值
%   p_watt = dBmToWatt(30);  % 30 dBm = 1 W
%
%   % 示例 2：转换数组
%   p_dbm = [0, 10, 20, 30, 40];
%   p_watt = dBmToWatt(p_dbm);
%   disp(p_watt);
%
% 另见：
%   wattTodBm, calculateReceivedPower
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证
    arguments
        powerDBm (:,:) double {mustBeFinite}
    end
    
    % 转换公式：P(W) = 10^((P(dBm) - 30) / 10)
    powerWatt = 10 .^ ((powerDBm - 30) / 10);
    
    % 检查结果有效性
    if any(~isfinite(powerWatt(:)))
        warning('转换结果包含无效值（Inf或NaN），请检查输入');
    end

end
