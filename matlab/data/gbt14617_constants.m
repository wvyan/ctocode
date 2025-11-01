function constants = gbt14617_constants()
% gbt14617_constants - GB/T 14617 短波传播模型常数
%
% 详细说明：
%   提供 GB/T 14617 短波传播预测所需的常数和系数。
%   这些常数基于 CCIR 电离层模型和标准大气模型。
%
% 语法：
%   constants = gbt14617_constants()
%
% 输出参数：
%   constants - [struct] 常数结构体，包含以下字段：
%               .physical: 物理常数
%               .ionospheric: 电离层相关常数
%               .propagation: 传播相关常数
%               .system: 系统相关常数
%
% 示例：
%   c = gbt14617_constants();
%   earthRadius = c.physical.earthRadius;
%
% 作者：项目团队
% 日期：2024-01-15
% 版本：1.0

    constants = struct();
    
    %% 物理常数
    constants.physical.lightSpeed = 299792458;        % 光速 (m/s)
    constants.physical.earthRadius = 6371.0;          % 地球平均半径 (km)
    constants.physical.boltzmann = 1.380649e-23;      % 玻尔兹曼常数 (J/K)
    constants.physical.electronCharge = 1.602176634e-19;  % 电子电荷 (C)
    
    %% 电离层相关常数
    % F2 层参数
    constants.ionospheric.F2.virtualHeightDay = 300;   % 白天虚高 (km)
    constants.ionospheric.F2.virtualHeightNight = 350; % 夜间虚高 (km)
    constants.ionospheric.F2.f0BaseFreq = 4.0;         % 基础临界频率 (MHz)
    
    % E 层参数
    constants.ionospheric.E.virtualHeight = 110;       % 虚高 (km)
    constants.ionospheric.E.f0BaseFreq = 3.0;          % 基础临界频率 (MHz)
    
    % D 层参数（吸收层）
    constants.ionospheric.D.heightDay = 70;            % 白天高度 (km)
    constants.ionospheric.D.heightNight = 85;          % 夜间高度 (km)
    
    % 吸收系数
    constants.ionospheric.absorption.dayBase = 0.0005;     % 白天基础系数
    constants.ionospheric.absorption.nightBase = 0.0001;   % 夜间基础系数
    constants.ionospheric.absorption.ssnFactorDay = 0.00002;   % 白天 SSN 影响
    constants.ionospheric.absorption.ssnFactorNight = 0.000005; % 夜间 SSN 影响
    
    %% 传播相关常数
    % MUF/FOT/LOF 系数
    constants.propagation.fotToMufRatio = 0.85;        % FOT = 0.85 * MUF
    constants.propagation.maxAbsorptionLoss = 20;      % 最大允许吸收损耗 (dB)
    
    % 跳数相关
    constants.propagation.singleHopMaxDistance = 4000;  % 单跳最大距离 (km)
    constants.propagation.groundReflectionLoss = 4;     % 每次地面反射损耗 (dB)
    
    % 频率范围
    constants.propagation.minFrequency = 3;            % 最低频率 (MHz)
    constants.propagation.maxFrequency = 30;           % 最高频率 (MHz)
    
    %% 系统相关常数
    % 噪声参数
    constants.system.thermalNoiseFloor = -204;         % 热噪声底 (dBW/Hz)
    constants.system.defaultBandwidth = 3000;          % 默认带宽 (Hz)
    constants.system.defaultNoiseFigure = 10;          % 默认噪声系数 (dB)
    
    % 信噪比要求
    constants.system.minSNR = 10;                      % 最低信噪比要求 (dB)
    constants.system.goodSNR = 20;                     % 良好信噪比 (dB)
    
    % 可靠度参数
    constants.system.defaultReliability = 0.9;         % 默认可靠度
    
    %% CCIR 相关系数（简化）
    % 纬度修正因子
    constants.ccir.latitudeFactor.equator = 1.2;       % 赤道系数
    constants.ccir.latitudeFactor.midLat = 1.0;        % 中纬度系数
    constants.ccir.latitudeFactor.polar = 0.7;         % 极区系数
    
    % 太阳活动影响
    constants.ccir.solarActivity.minSSN = 0;           % 最小 SSN
    constants.ccir.solarActivity.maxSSN = 200;         % 最大 SSN
    constants.ccir.solarActivity.f107Base = 64;        % F10.7 基值
    constants.ccir.solarActivity.f107Slope = 0.93;     % F10.7 斜率
    
    % 季节修正（简化）
    constants.ccir.seasonal.summer = 1.1;              % 夏季系数
    constants.ccir.seasonal.winter = 0.9;              % 冬季系数
    constants.ccir.seasonal.equinox = 1.0;             % 春秋分系数
    
    %% 地磁相关参数
    constants.geomagnetic.quietKp = 3;                 % 安静期 Kp 阈值
    constants.geomagnetic.disturbedKp = 5;             % 扰动期 Kp 阈值
    constants.geomagnetic.polarLatitude = 70;          % 极区纬度阈值 (度)
    
    %% 传播模式参数
    % 天波传播
    constants.propagation.skywave.minDistance = 100;   % 最小距离 (km)
    constants.propagation.skywave.maxDistance = 10000; % 最大距离 (km)
    
    % 地波传播（参考）
    constants.propagation.groundwave.maxDistance = 100; % 最大距离 (km)
    
    %% 大气噪声参数（基于 CCIR Report 322）
    % 大气噪声随频率变化的系数
    constants.noise.atmospheric.baseLevel = 50;        % 基础噪声电平 (dB above kTB)
    constants.noise.atmospheric.frequencySlope = 20;   % 频率斜率
    
    % 人为噪声（简化）
    constants.noise.manMade.urban = 70;                % 城市环境 (dB)
    constants.noise.manMade.suburban = 60;             % 郊区环境 (dB)
    constants.noise.manMade.rural = 50;                % 乡村环境 (dB)
    
    %% 警告阈值
    constants.warnings.shortDistanceKm = 100;          % 距离过短阈值
    constants.warnings.longDistanceKm = 10000;         % 距离过长阈值
    constants.warnings.maxHops = 3;                    % 最大推荐跳数
    constants.warnings.polarLatitude = 70;             % 极区纬度
    
end
