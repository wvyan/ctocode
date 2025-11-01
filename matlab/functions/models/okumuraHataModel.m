function loss = okumuraHataModel(distance, frequency, txHeight, rxHeight, environment, options)
% okumuraHataModel - 计算Okumura-Hata模型的路径损耗
%
% 详细说明：
%   Okumura-Hata模型是基于大量实测数据建立的经验模型，
%   广泛应用于城市蜂窝网络规划。该模型考虑了频率、天线高度、
%   传播距离和环境类型对路径损耗的影响。
%
% 语法：
%   loss = okumuraHataModel(distance, frequency, txHeight, rxHeight, environment)
%   loss = okumuraHataModel(distance, frequency, txHeight, rxHeight, environment, options)
%
% 输入参数：
%   distance    - [double 数组] 传播距离，单位：km（范围：1-20 km）
%   frequency   - [double 标量] 频率，单位：MHz（范围：150-1500 MHz）
%   txHeight    - [double 标量] 基站天线高度，单位：m（范围：30-200 m）
%   rxHeight    - [double 标量] 移动台天线高度，单位：m（范围：1-10 m）
%   environment - [char] 环境类型：'urban'（城市）、'suburban'（郊区）或 'rural'（农村）
%   options     - [struct, 可选] 选项结构体，包含以下字段：
%                 .citySize: [char] 城市大小，'large'（大城市）或 'small'（中小城市），
%                            默认：'small'，仅当environment='urban'时有效
%
% 输出参数：
%   loss - [double 数组] 路径损耗，单位：dB，与distance大小相同
%
% 数学模型：
%   城市环境：
%   L_urban(dB) = 69.55 + 26.16*log10(f) - 13.82*log10(hb) - a(hm) 
%                 + (44.9 - 6.55*log10(hb))*log10(d)
%   
%   郊区修正：L_suburban = L_urban - 2*[log10(f/28)]^2 - 5.4
%   农村修正：L_rural = L_urban - 4.78*[log10(f)]^2 + 18.33*log10(f) - 40.94
%
% 示例：
%   % 示例 1：城市环境
%   distances = 1:0.5:10;
%   losses = okumuraHataModel(distances, 900, 30, 1.5, 'urban');
%   plot(distances, losses);
%
%   % 示例 2：对比不同环境
%   d = 1:0.5:15;
%   loss_urban = okumuraHataModel(d, 900, 30, 1.5, 'urban');
%   loss_suburban = okumuraHataModel(d, 900, 30, 1.5, 'suburban');
%   loss_rural = okumuraHataModel(d, 900, 30, 1.5, 'rural');
%   plot(d, loss_urban, d, loss_suburban, d, loss_rural);
%   legend('城市', '郊区', '农村');
%
%   % 示例 3：大城市环境
%   opts.citySize = 'large';
%   losses = okumuraHataModel(distances, 1500, 50, 1.5, 'urban', opts);
%
% 另见：
%   cost231HataModel, twoRayModel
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
        environment char {mustBeMember(environment, {'urban', 'suburban', 'rural'})}
        options.citySize char {mustBeMember(options.citySize, {'large', 'small'})} = 'small'
    end
    
    % 检查参数范围（给出警告但不中断计算）
    if frequency < 150 || frequency > 1500
        warning('频率 %.2f MHz 超出Okumura-Hata模型推荐范围（150-1500 MHz）', frequency);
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
    if strcmp(environment, 'urban') && strcmp(options.citySize, 'large') && frequency >= 400
        % 大城市修正因子（f >= 400 MHz）
        a_hm = 3.2 * (log10(11.75 * rxHeight))^2 - 4.97;
    else
        % 中小城市和郊区修正因子
        a_hm = (1.1 * log10(frequency) - 0.7) * rxHeight - ...
               (1.56 * log10(frequency) - 0.8);
    end
    
    % 计算城市环境路径损耗
    loss_urban = 69.55 + 26.16 * log10(frequency) - ...
                 13.82 * log10(txHeight) - a_hm + ...
                 (44.9 - 6.55 * log10(txHeight)) .* log10(distance);
    
    % 根据环境类型应用修正
    switch environment
        case 'urban'
            loss = loss_urban;
            
        case 'suburban'
            % 郊区修正
            correction = 2 * (log10(frequency / 28))^2 + 5.4;
            loss = loss_urban - correction;
            
        case 'rural'
            % 农村（开阔地）修正
            correction = 4.78 * (log10(frequency))^2 - ...
                        18.33 * log10(frequency) + 40.94;
            loss = loss_urban - correction;
    end
    
    % 检查结果有效性
    if any(~isfinite(loss(:)))
        warning('计算结果包含无效值（Inf或NaN），请检查输入参数');
    end

end
