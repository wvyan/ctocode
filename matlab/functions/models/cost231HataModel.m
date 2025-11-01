function loss = cost231HataModel(distance, frequency, txHeight, rxHeight, environment, options)
% cost231HataModel - 计算COST 231-Hata扩展模型的路径损耗
%
% 详细说明：
%   COST 231-Hata模型是Okumura-Hata模型的扩展版本，
%   将频率范围扩展到1500-2000 MHz，适用于GSM 1800、UMTS和LTE等系统。
%   该模型保持了Hata模型的结构，但参数有所调整。
%
% 语法：
%   loss = cost231HataModel(distance, frequency, txHeight, rxHeight, environment)
%   loss = cost231HataModel(distance, frequency, txHeight, rxHeight, environment, options)
%
% 输入参数：
%   distance    - [double 数组] 传播距离，单位：km（范围：1-20 km）
%   frequency   - [double 标量] 频率，单位：MHz（范围：1500-2000 MHz）
%   txHeight    - [double 标量] 基站天线高度，单位：m（范围：30-200 m）
%   rxHeight    - [double 标量] 移动台天线高度，单位：m（范围：1-10 m）
%   environment - [char] 环境类型：'urban'（城市）或 'suburban'（郊区）
%   options     - [struct, 可选] 选项结构体，包含以下字段：
%                 .citySize: [char] 城市大小，'large'（大城市）或 'medium'（中小城市），
%                            默认：'medium'
%
% 输出参数：
%   loss - [double 数组] 路径损耗，单位：dB，与distance大小相同
%
% 数学模型：
%   L_COST231(dB) = 46.3 + 33.9*log10(f) - 13.82*log10(hb) - a(hm)
%                   + (44.9 - 6.55*log10(hb))*log10(d) + Cm
%   
%   其中 Cm 为环境修正因子：
%   - 大城市：Cm = 3 dB
%   - 中小城市和郊区：Cm = 0 dB
%
% 示例：
%   % 示例 1：GSM 1800系统覆盖分析
%   distances = 1:0.5:10;
%   losses = cost231HataModel(distances, 1800, 30, 1.5, 'urban');
%   plot(distances, losses);
%   xlabel('距离 (km)');
%   ylabel('路径损耗 (dB)');
%
%   % 示例 2：对比城市和郊区
%   d = 1:0.5:15;
%   loss_urban = cost231HataModel(d, 1800, 40, 1.5, 'urban');
%   loss_suburban = cost231HataModel(d, 1800, 40, 1.5, 'suburban');
%   plot(d, loss_urban, d, loss_suburban);
%   legend('城市', '郊区');
%
%   % 示例 3：大城市环境
%   opts.citySize = 'large';
%   losses = cost231HataModel(distances, 2000, 50, 2, 'urban', opts);
%
% 另见：
%   okumuraHataModel, freeSpacePathLoss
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
        environment char {mustBeMember(environment, {'urban', 'suburban'})}
        options.citySize char {mustBeMember(options.citySize, {'large', 'medium'})} = 'medium'
    end
    
    % 检查参数范围（给出警告但不中断计算）
    if frequency < 1500 || frequency > 2000
        warning('频率 %.2f MHz 超出COST 231-Hata模型推荐范围（1500-2000 MHz）', frequency);
    end
    
    if txHeight < 30 || txHeight > 200
        warning('基站天线高度 %.2f m 超出推荐范围（30-200 m）', txHeight);
    end
    
    if rxHeight < 1 || rxHeight > 10
        warning('移动台天线高度 %.2f m 超出推荐范围（1-10 m）', rxHeight);
    end
    
    if any(distance < 1) || any(distance > 20)
        warning('距离存在超出推荐范围（1-20 km）的值');
    end
    
    % 计算移动台天线高度修正因子 a(hm)
    % COST 231使用中小城市公式
    a_hm = (1.1 * log10(frequency) - 0.7) * rxHeight - ...
           (1.56 * log10(frequency) - 0.8);
    
    % 确定环境修正因子 Cm
    if strcmp(environment, 'urban') && strcmp(options.citySize, 'large')
        Cm = 3;  % 大城市
    else
        Cm = 0;  % 中小城市和郊区
    end
    
    % 计算COST 231-Hata路径损耗
    loss = 46.3 + 33.9 * log10(frequency) - ...
           13.82 * log10(txHeight) - a_hm + ...
           (44.9 - 6.55 * log10(txHeight)) .* log10(distance) + Cm;
    
    % 检查结果有效性
    if any(~isfinite(loss(:)))
        warning('计算结果包含无效值（Inf或NaN），请检查输入参数');
    end

end
