function [results] = gbt14617_shortwave(txLocation, rxLocation, frequency, datetime, solarData, options)
% gbt14617_shortwave - GB/T 14617 短波传播预测模型
%
% 详细说明：
%   根据 GB/T 14617《短波天线与传播预测方法》国家标准，计算短波传播特性。
%   本函数实现了电离层传播预测，包括最高可用频率（MUF）、最低可用频率（LOF）、
%   传播损耗、场强和链路可用度等关键参数的计算。
%
% 语法：
%   results = gbt14617_shortwave(txLocation, rxLocation, frequency, datetime, solarData)
%   results = gbt14617_shortwave(txLocation, rxLocation, frequency, datetime, solarData, options)
%
% 输入参数：
%   txLocation - [struct] 发射点位置
%                .lat: [double] 纬度 (度，-90 到 90)
%                .lon: [double] 经度 (度，-180 到 180)
%   rxLocation - [struct] 接收点位置
%                .lat: [double] 纬度 (度，-90 到 90)
%                .lon: [double] 经度 (度，-180 到 180)
%   frequency  - [double] 工作频率 (MHz)，可以是标量或向量
%   datetime   - [struct] 日期时间（UTC）
%                .year: [double] 年份
%                .month: [double] 月份 (1-12)
%                .day: [double] 日期 (1-31)
%                .hour: [double] 小时 (0-23)
%   solarData  - [struct] 太阳活动参数
%                .SSN: [double] 太阳黑子数 (0-200)
%                或
%                .F107: [double] F10.7 指数 (SFU)
%   options    - [struct, 可选] 可选参数
%                .txPower: [double] 发射功率 (dBW，默认值：10)
%                .txGain: [double] 发射天线增益 (dBi，默认值：0)
%                .rxGain: [double] 接收天线增益 (dBi，默认值：0)
%                .noiseFigure: [double] 接收机噪声系数 (dB，默认值：10)
%                .bandwidth: [double] 带宽 (Hz，默认值：3000)
%                .reliability: [double] 所需可靠度 (0-1，默认值：0.9)
%                .ionosphericLayer: [char] 电离层层次 ('F2', 'E'，默认值：'F2')
%
% 输出参数：
%   results - [struct] 传播预测结果
%             .pathInfo: [struct] 路径信息
%                 .distance: 大圆距离 (km)
%                 .azimuth: 发射方位角 (度)
%                 .midpoint: 路径中点坐标
%                 .hops: 预测跳数
%             .ionospheric: [struct] 电离层参数
%                 .f0F2: F2 层临界频率 (MHz)
%                 .virtualHeight: 虚高 (km)
%                 .MUF: 最高可用频率 (MHz)
%                 .FOT: 最佳工作频率 (MHz)
%                 .LOF: 最低可用频率 (MHz)
%             .propagation: [struct] 传播特性
%                 .freeSpaceLoss: 自由空间损耗 (dB)
%                 .absorptionLoss: 电离层吸收损耗 (dB)
%                 .totalLoss: 总传播损耗 (dB)
%             .performance: [struct] 性能指标
%                 .fieldStrength: 场强 (dBµV/m)
%                 .SNR: 信噪比 (dB)
%                 .availability: 链路可用度 (0-1)
%                 .usable: 频率是否可用 (logical)
%             .warnings: [cell] 警告信息
%
% 示例：
%   % 示例 1：基本预测（北京到上海）
%   tx.lat = 39.9; tx.lon = 116.4;  % 北京
%   rx.lat = 31.2; rx.lon = 121.5;  % 上海
%   freq = 10.0;  % 10 MHz
%   dt.year = 2024; dt.month = 1; dt.day = 15; dt.hour = 12;
%   solar.SSN = 80;  % 中等太阳活动
%   results = gbt14617_shortwave(tx, rx, freq, dt, solar);
%
%   % 示例 2：多频率扫描
%   freqs = 5:0.5:20;  % 5-20 MHz，步进 0.5 MHz
%   results = gbt14617_shortwave(tx, rx, freqs, dt, solar);
%
%   % 示例 3：指定系统参数
%   opts.txPower = 20;  % 100W (20 dBW)
%   opts.txGain = 10;   % 发射天线增益 10 dBi
%   opts.rxGain = 5;    % 接收天线增益 5 dBi
%   results = gbt14617_shortwave(tx, rx, freq, dt, solar, opts);
%
% 另见：
%   calculate_muf, calculate_absorption_loss, great_circle_distance
%
% 参考文献：
%   GB/T 14617-1993《短波天线与传播预测方法》
%   ITU-R P.533《短波电路性能预测方法》
%
% 作者：项目团队
% 日期：2024-01-15
% 版本：1.0

    % 参数验证
    arguments
        txLocation struct
        rxLocation struct
        frequency (:,1) double {mustBeInRange(frequency, 3, 30)}
        datetime struct
        solarData struct
        options.txPower (1,1) double = 10
        options.txGain (1,1) double = 0
        options.rxGain (1,1) double = 0
        options.noiseFigure (1,1) double = 10
        options.bandwidth (1,1) double = 3000
        options.reliability (1,1) double {mustBeInRange(options.reliability, 0, 1)} = 0.9
        options.ionosphericLayer char {mustBeMember(options.ionosphericLayer, {'F2', 'E'})} = 'F2'
    end
    
    % 验证位置参数
    validateLocation(txLocation, '发射点');
    validateLocation(rxLocation, '接收点');
    
    % 验证日期时间参数
    validateDatetime(datetime);
    
    % 处理太阳活动参数
    if isfield(solarData, 'SSN')
        SSN = solarData.SSN;
        if SSN < 0 || SSN > 200
            error('太阳黑子数（SSN）应在 0-200 范围内');
        end
        F107 = 64 + 0.93 * SSN;  % 将 SSN 转换为 F10.7
    elseif isfield(solarData, 'F107')
        F107 = solarData.F107;
        if F107 < 64 || F107 > 250
            error('F10.7 指数应在 64-250 范围内');
        end
        SSN = (F107 - 64) / 0.93;  % 将 F10.7 转换为 SSN
    else
        error('太阳活动参数必须包含 SSN 或 F107 字段');
    end
    
    % 初始化结果结构体
    nFreqs = length(frequency);
    results = struct();
    
    % 计算路径几何参数
    pathInfo = calculatePathGeometry(txLocation, rxLocation);
    results.pathInfo = pathInfo;
    
    % 计算电离层参数
    ionospheric = calculateIonosphericParameters(pathInfo, datetime, SSN, options.ionosphericLayer);
    results.ionospheric = ionospheric;
    
    % 为每个频率计算传播特性
    if nFreqs == 1
        % 单一频率
        prop = calculatePropagation(frequency, pathInfo, ionospheric, datetime, SSN);
        perf = calculatePerformance(frequency, prop, options);
        
        results.propagation = prop;
        results.performance = perf;
    else
        % 多频率
        results.frequency = frequency;
        results.propagation = cell(nFreqs, 1);
        results.performance = cell(nFreqs, 1);
        
        for i = 1:nFreqs
            prop = calculatePropagation(frequency(i), pathInfo, ionospheric, datetime, SSN);
            perf = calculatePerformance(frequency(i), prop, options);
            
            results.propagation{i} = prop;
            results.performance{i} = perf;
        end
    end
    
    % 生成警告信息
    results.warnings = generateWarnings(results, options);

end

%% 辅助函数

function validateLocation(location, name)
% validateLocation - 验证位置参数
    if ~isfield(location, 'lat') || ~isfield(location, 'lon')
        error('%s必须包含 lat 和 lon 字段', name);
    end
    if location.lat < -90 || location.lat > 90
        error('%s纬度必须在 -90 到 90 度之间', name);
    end
    if location.lon < -180 || location.lon > 180
        error('%s经度必须在 -180 到 180 度之间', name);
    end
end

function validateDatetime(dt)
% validateDatetime - 验证日期时间参数
    requiredFields = {'year', 'month', 'day', 'hour'};
    for i = 1:length(requiredFields)
        if ~isfield(dt, requiredFields{i})
            error('datetime 必须包含 %s 字段', requiredFields{i});
        end
    end
    if dt.month < 1 || dt.month > 12
        error('月份必须在 1-12 之间');
    end
    if dt.day < 1 || dt.day > 31
        error('日期必须在 1-31 之间');
    end
    if dt.hour < 0 || dt.hour > 23
        error('小时必须在 0-23 之间');
    end
end

function pathInfo = calculatePathGeometry(txLocation, rxLocation)
% calculatePathGeometry - 计算路径几何参数
%
% 计算发射点和接收点之间的大圆距离、方位角和中点位置

    lat1 = deg2rad(txLocation.lat);
    lon1 = deg2rad(txLocation.lon);
    lat2 = deg2rad(rxLocation.lat);
    lon2 = deg2rad(rxLocation.lon);
    
    % 使用 Haversine 公式计算大圆距离
    dlat = lat2 - lat1;
    dlon = lon2 - lon1;
    a = sin(dlat/2)^2 + cos(lat1) * cos(lat2) * sin(dlon/2)^2;
    c = 2 * atan2(sqrt(a), sqrt(1-a));
    earthRadius = 6371.0;  % 地球半径 (km)
    distance = earthRadius * c;
    
    % 计算方位角
    y = sin(dlon) * cos(lat2);
    x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dlon);
    azimuth = rad2deg(atan2(y, x));
    if azimuth < 0
        azimuth = azimuth + 360;
    end
    
    % 计算路径中点
    Bx = cos(lat2) * cos(dlon);
    By = cos(lat2) * sin(dlon);
    latMid = atan2(sin(lat1) + sin(lat2), sqrt((cos(lat1) + Bx)^2 + By^2));
    lonMid = lon1 + atan2(By, cos(lat1) + Bx);
    
    % 估算传播跳数
    % F2 层虚高约 300 km，单跳最大距离约 4000 km
    if distance <= 4000
        hops = 1;
    elseif distance <= 8000
        hops = 2;
    else
        hops = ceil(distance / 4000);
    end
    
    pathInfo.distance = distance;
    pathInfo.azimuth = azimuth;
    pathInfo.midpoint.lat = rad2deg(latMid);
    pathInfo.midpoint.lon = rad2deg(lonMid);
    pathInfo.hops = hops;
end

function ionospheric = calculateIonosphericParameters(pathInfo, datetime, SSN, layer)
% calculateIonosphericParameters - 计算电离层参数
%
% 根据路径、时间和太阳活动估算电离层临界频率和虚高

    % 提取路径中点坐标
    lat = pathInfo.midpoint.lat;
    
    % 计算太阳天顶角（简化模型）
    dayOfYear = getDayOfYear(datetime.month, datetime.day);
    declination = 23.45 * sin(deg2rad(360 * (284 + dayOfYear) / 365));
    
    % 估算当地时间（简化：假设 UTC 时间）
    localHour = datetime.hour;
    hourAngle = 15 * (localHour - 12);  % 度
    
    % 太阳高度角（简化计算）
    sinAlt = sin(deg2rad(lat)) * sin(deg2rad(declination)) + ...
             cos(deg2rad(lat)) * cos(deg2rad(declination)) * cos(deg2rad(hourAngle));
    solarAltitude = asin(sinAlt);
    zenithAngle = pi/2 - solarAltitude;
    
    % 判断是白天还是夜间
    isDaytime = solarAltitude > 0;
    
    % 计算 F2 层临界频率（简化的 CCIR 模型）
    % f0F2 与太阳活动和当地时间相关
    if strcmp(layer, 'F2')
        % F2 层参数
        virtualHeight = 300;  % km
        
        % 基础频率（依赖纬度和太阳活动）
        latFactor = 1 - 0.5 * abs(lat) / 90;  % 赤道附近频率更高
        ssnFactor = 1 + SSN / 100;
        
        if isDaytime
            % 白天：频率较高
            timeFactor = 1 + 0.3 * sin(solarAltitude);
            f0F2 = 4.0 * latFactor * ssnFactor * timeFactor;
        else
            % 夜间：频率较低
            f0F2 = 3.0 * latFactor * ssnFactor * 0.6;
        end
    else
        % E 层参数
        virtualHeight = 110;  % km
        
        if isDaytime
            % E 层只在白天存在
            f0F2 = 3.0 * (1 + SSN / 200) * sqrt(max(0, sin(solarAltitude)));
        else
            % 夜间 E 层几乎消失
            f0F2 = 0.5;
        end
    end
    
    % 计算 MUF（最高可用频率）
    % MUF = f0 * sec(theta)，其中 theta 是入射角
    h = virtualHeight;
    d = pathInfo.distance / pathInfo.hops;  % 单跳距离
    secTheta = sqrt(1 + (d / (2*h))^2);
    MUF = f0F2 * secTheta;
    
    % 计算 FOT（最佳工作频率）
    FOT = 0.85 * MUF;
    
    % 计算 LOF（最低可用频率）
    % LOF 由 D 层吸收决定
    if isDaytime
        % 白天吸收较强
        absCoeff = 0.0005 + 0.00002 * SSN;
    else
        % 夜间吸收较弱
        absCoeff = 0.0001 + 0.000005 * SSN;
    end
    
    % 假设最大允许吸收损耗 20 dB
    maxAbsorption = 20;
    LOF = sqrt(maxAbsorption / (absCoeff * max(1, abs(cos(zenithAngle))))) * 0.3;
    LOF = max(LOF, 2);  % LOF 不低于 2 MHz
    
    ionospheric.f0F2 = f0F2;
    ionospheric.virtualHeight = virtualHeight;
    ionospheric.MUF = MUF;
    ionospheric.FOT = FOT;
    ionospheric.LOF = LOF;
    ionospheric.isDaytime = isDaytime;
    ionospheric.zenithAngle = rad2deg(zenithAngle);
end

function dayOfYear = getDayOfYear(month, day)
% getDayOfYear - 计算一年中的第几天
    daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    dayOfYear = sum(daysInMonth(1:month-1)) + day;
end

function prop = calculatePropagation(frequency, pathInfo, ionospheric, datetime, SSN)
% calculatePropagation - 计算传播损耗
%
% 计算自由空间损耗和电离层吸收损耗

    % 自由空间损耗（Friis 公式）
    % Lfs = 32.45 + 20*log10(f_MHz) + 20*log10(d_km)
    freeSpaceLoss = 32.45 + 20*log10(frequency) + 20*log10(pathInfo.distance);
    
    % 电离层吸收损耗
    % 使用简化的 D 层吸收模型
    if ionospheric.isDaytime
        % 白天吸收系数
        K = 0.0005 + 0.00002 * SSN;
    else
        % 夜间吸收系数
        K = 0.0001 + 0.000005 * SSN;
    end
    
    % 吸收损耗与频率平方成反比
    % La = K * fN^2 / f^2 * sec(chi)
    fN = 2.0;  % 等效等离子体频率 (MHz)
    zenithFactor = max(1, 1 / cosd(ionospheric.zenithAngle));
    absorptionLoss = K * (fN / frequency)^2 * zenithFactor * 100;
    
    % 多跳传播的地面反射损耗
    if pathInfo.hops > 1
        groundReflectionLoss = (pathInfo.hops - 1) * 4;  % 每次反射约 4 dB
    else
        groundReflectionLoss = 0;
    end
    
    % 总损耗
    totalLoss = freeSpaceLoss + absorptionLoss + groundReflectionLoss;
    
    prop.freeSpaceLoss = freeSpaceLoss;
    prop.absorptionLoss = absorptionLoss;
    prop.groundReflectionLoss = groundReflectionLoss;
    prop.totalLoss = totalLoss;
end

function perf = calculatePerformance(frequency, prop, options)
% calculatePerformance - 计算链路性能指标
%
% 根据系统参数和传播损耗计算场强、信噪比和可用度

    % 计算接收功率
    % Pr = Pt + Gt + Gr - L
    txPower = options.txPower;  % dBW
    txGain = options.txGain;    % dBi
    rxGain = options.rxGain;    % dBi
    
    rxPower = txPower + txGain + rxGain - prop.totalLoss;  % dBW
    
    % 计算场强（dBµV/m）
    % E = Pr + 77 - 20*log10(lambda)
    % 其中 lambda = 300/f (米)
    lambda = 300 / frequency;  % 波长 (米)
    fieldStrength = rxPower + 77 - 20*log10(lambda);
    
    % 计算噪声功率
    % Pn = -204 + 10*log10(BW) + NF + 10*log10(Ta)
    % 简化模型：Pn = -204 + 10*log10(BW) + NF
    bandwidth = options.bandwidth;  % Hz
    noiseFigure = options.noiseFigure;  % dB
    
    % 大气噪声（短波频段）
    % 使用 CCIR Report 322 模型（简化）
    atmosphericNoise = 50 - 20*log10(frequency);  % dB above kTB
    
    noisePower = -204 + 10*log10(bandwidth) + noiseFigure + atmosphericNoise;
    
    % 信噪比
    SNR = rxPower - noisePower;
    
    % 估算链路可用度
    % 考虑频率是否在 LOF 和 MUF 之间
    reliability = options.reliability;
    
    % 频率可用性判断
    MUF = ionospheric.MUF;
    LOF = ionospheric.LOF;
    FOT = ionospheric.FOT;
    
    if frequency > MUF
        % 超过 MUF，信号会穿透电离层
        availability = 0;
        usable = false;
    elseif frequency < LOF
        % 低于 LOF，吸收损耗过大
        availability = max(0, 0.5 - (LOF - frequency) / LOF);
        usable = false;
    else
        % 在可用频率窗口内
        % 最佳频率附近可用度最高
        if frequency >= LOF && frequency <= FOT
            availability = reliability + (1 - reliability) * (frequency - LOF) / (FOT - LOF);
        else
            availability = reliability * (MUF - frequency) / (MUF - FOT);
        end
        
        % 根据 SNR 调整可用度
        if SNR < 10
            availability = availability * SNR / 10;
        end
        
        usable = (SNR >= 10) && (frequency >= LOF) && (frequency <= MUF);
    end
    
    availability = max(0, min(1, availability));
    
    perf.rxPower = rxPower;
    perf.fieldStrength = fieldStrength;
    perf.noisePower = noisePower;
    perf.SNR = SNR;
    perf.availability = availability;
    perf.usable = usable;
end

function warnings = generateWarnings(results, options)
% generateWarnings - 生成警告信息
    warnings = {};
    
    if results.pathInfo.distance < 100
        warnings{end+1} = '警告：传播距离过短（< 100 km），电离层传播模型可能不适用';
    end
    
    if results.pathInfo.distance > 10000
        warnings{end+1} = '警告：传播距离过长（> 10000 km），预测精度可能降低';
    end
    
    if results.pathInfo.hops > 3
        warnings{end+1} = sprintf('警告：预测跳数较多（%d 跳），累积误差较大', results.pathInfo.hops);
    end
    
    % 检查频率范围
    if isfield(results, 'frequency')
        % 多频率情况
        for i = 1:length(results.frequency)
            freq = results.frequency(i);
            perf = results.performance{i};
            
            if freq > results.ionospheric.MUF
                warnings{end+1} = sprintf('警告：频率 %.2f MHz 超过 MUF (%.2f MHz)', ...
                    freq, results.ionospheric.MUF);
            end
            
            if freq < results.ionospheric.LOF
                warnings{end+1} = sprintf('警告：频率 %.2f MHz 低于 LOF (%.2f MHz)', ...
                    freq, results.ionospheric.LOF);
            end
        end
    else
        % 单频率情况
        freq = results.frequency;
        if freq > results.ionospheric.MUF
            warnings{end+1} = sprintf('警告：频率超过 MUF (%.2f MHz)，信号可能穿透电离层', ...
                results.ionospheric.MUF);
        end
        
        if freq < results.ionospheric.LOF
            warnings{end+1} = sprintf('警告：频率低于 LOF (%.2f MHz)，吸收损耗过大', ...
                results.ionospheric.LOF);
        end
        
        if results.performance.SNR < 10
            warnings{end+1} = sprintf('警告：信噪比较低 (%.1f dB)，通信质量可能不佳', ...
                results.performance.SNR);
        end
    end
    
    % 极区警告
    if abs(results.pathInfo.midpoint.lat) > 70
        warnings{end+1} = '警告：路径经过极区（纬度 > 70°），需要特殊处理';
    end
end
