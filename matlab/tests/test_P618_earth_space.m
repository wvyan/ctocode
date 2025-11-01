function tests = test_P618_earth_space()
% test_P618_earth_space - P618_earth_space 函数的单元测试
%
% 详细说明:
%   测试ITU-R P.618地空传播模型的各种场景,包括不同的频率、
%   仰角、气候条件和时间百分比。验证计算结果的合理性和
%   与ITU参考值的一致性。
%
% 测试场景:
%   1. 基本功能测试 - 参数验证和输出格式
%   2. Ku波段热带气候测试 - 高降雨率条件
%   3. Ka波段温带气候测试 - 中等降雨率条件
%   4. 多时间百分比测试 - 衰减累积分布
%   5. 低仰角测试 - 增强的路径衰减
%   6. 自定义气象参数测试
%   7. 边界条件测试
%
% 运行方法:
%   runtests('test_P618_earth_space')
%
% 作者: ITU-R模型测试
% 日期: 2024-11-01
% 版本: 1.0

    tests = functiontests(localfunctions);
end

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能和输出格式
    
    % 基本参数设置
    f = 12;      % Ku波段
    el = 30;     % 标准仰角
    lat = 35;    % 北纬35度
    lon = 120;   % 东经120度
    h = 100;     % 100米海拔
    p = 0.01;    % 0.01%时间百分比
    
    % 执行计算
    [A_total, components] = P618_earth_space(f, el, lat, lon, h, p);
    
    % 验证输出格式
    verifySize(testCase, A_total, [1, 1], '总衰减应为标量');
    verifyClass(testCase, A_total, 'double', '总衰减应为double类型');
    verifyClass(testCase, components, 'struct', '分量应为结构体');
    
    % 验证分量字段存在
    verifyTrue(testCase, isfield(components, 'gaseous'), ...
               '应包含气体衰减字段');
    verifyTrue(testCase, isfield(components, 'cloud'), ...
               '应包含云雾衰减字段');
    verifyTrue(testCase, isfield(components, 'rain'), ...
               '应包含降雨衰减字段');
    verifyTrue(testCase, isfield(components, 'scintillation'), ...
               '应包含闪烁衰减字段');
    
    % 验证衰减值为非负
    verifyGreaterThanOrEqual(testCase, A_total, 0, ...
                            '总衰减不应为负');
    verifyGreaterThanOrEqual(testCase, components.gaseous, 0, ...
                            '气体衰减不应为负');
    verifyGreaterThanOrEqual(testCase, components.cloud, 0, ...
                            '云雾衰减不应为负');
    verifyGreaterThanOrEqual(testCase, components.rain, 0, ...
                            '降雨衰减不应为负');
end

function testKuBandTropicalClimate(testCase)
% testKuBandTropicalClimate - 测试Ku波段热带气候条件
%
% 参考场景:
%   卫星电视接收,新加坡(热带气候)
%   预期: 0.01%时间百分比时有显著降雨衰减

    % 场景参数
    f = 12.5;         % Ku波段下行链路
    el = 45;          % 较高仰角
    lat = 1.3;        % 新加坡纬度
    lon = 103.8;      % 新加坡经度
    h = 50;           % 近海平面
    p = [0.01, 0.1, 1];  % 多个时间百分比
    
    % 热带高降雨率
    opts.rainRate = 80;  % mm/h
    opts.temperature = 300;  % 27°C
    opts.waterVapor = 15;    % 高湿度
    
    % 执行计算
    [A_total, components] = P618_earth_space(f, el, lat, lon, h, p, opts);
    
    % 验证输出尺寸
    verifySize(testCase, A_total, [length(p), 1], ...
               '总衰减向量长度应匹配时间百分比');
    
    % 验证降雨衰减是主要分量(热带高降雨条件)
    for i = 1:length(p)
        verifyGreaterThan(testCase, components.rain(i), components.gaseous, ...
                         sprintf('p=%.2f%%时降雨衰减应大于气体衰减', p(i)));
    end
    
    % 验证衰减随时间百分比单调递减
    for i = 2:length(p)
        verifyLessThanOrEqual(testCase, A_total(i), A_total(i-1), ...
                             '衰减应随时间百分比增加而减小');
    end
    
    % 热带Ku波段典型衰减范围验证 (基于ITU参考数据)
    % 0.01%时间: 通常10-30 dB
    verifyGreaterThan(testCase, A_total(1), 5, ...
                     '热带0.01%时间衰减应大于5dB');
    verifyLessThan(testCase, A_total(1), 50, ...
                  '衰减值应在合理范围内(< 50dB)');
end

function testKaBandTemperateClimate(testCase)
% testKaBandTemperateClimate - 测试Ka波段温带气候条件
%
% 参考场景:
%   宽带卫星通信,东京(温带气候)
%   预期: Ka波段有显著气体衰减,中等降雨衰减

    % 场景参数
    f = 20;           % Ka波段
    el = 30;          % 标准仰角
    lat = 35.7;       % 东京纬度
    lon = 139.7;      % 东京经度
    h = 40;           % 近海平面
    p = [0.01, 0.1, 1, 10];  % 多个时间百分比
    
    % 执行计算(使用默认气象参数)
    [A_total, components] = P618_earth_space(f, el, lat, lon, h, p);
    
    % 验证气体衰减显著(Ka波段特点)
    verifyGreaterThan(testCase, components.gaseous, 0.5, ...
                     'Ka波段气体衰减应大于0.5dB');
    
    % 验证总衰减合理范围
    verifyLessThan(testCase, A_total(end), 5, ...
                  '10%时间百分比总衰减应较小');
    
    % 验证衰减分量的相对关系
    % 在低时间百分比,降雨衰减占主导
    verifyGreaterThan(testCase, components.rain(1), components.gaseous, ...
                     '0.01%时间降雨衰减应大于气体衰减');
    
    % 在高时间百分比,降雨衰减显著减小
    verifyLessThan(testCase, components.rain(end), components.rain(1), ...
                  '降雨衰减应随时间百分比增加而减小');
end

function testMultipleTimePercentages(testCase)
% testMultipleTimePercentages - 测试多时间百分比计算的一致性

    % 基本参数
    f = 14;
    el = 40;
    lat = 30;
    lon = 100;
    h = 200;
    
    % 多个时间百分比
    p_array = [0.001, 0.01, 0.1, 1, 10];
    
    % 执行计算
    [A_total, components] = P618_earth_space(f, el, lat, lon, h, p_array);
    
    % 验证向量长度
    verifyLength(testCase, A_total, length(p_array), ...
                '输出向量长度应匹配输入');
    verifyLength(testCase, components.rain, length(p_array), ...
                '降雨衰减向量长度应匹配输入');
    verifyLength(testCase, components.scintillation, length(p_array), ...
                '闪烁衰减向量长度应匹配输入');
    
    % 验证单调性: 衰减应随时间百分比递减
    for i = 2:length(p_array)
        verifyLessThanOrEqual(testCase, A_total(i), A_total(i-1), ...
                             '总衰减应单调递减');
        verifyLessThanOrEqual(testCase, components.rain(i), components.rain(i-1), ...
                             '降雨衰减应单调递减');
    end
    
    % 验证数值的合理性
    verifyTrue(testCase, all(A_total > 0), ...
              '所有衰减值应为正');
    verifyTrue(testCase, all(diff(A_total) <= 0), ...
              '衰减差值应非正(单调递减)');
end

function testLowElevationAngle(testCase)
% testLowElevationAngle - 测试低仰角条件

    % 低仰角会增加路径长度,导致更大衰减
    f = 12;
    lat = 40;
    lon = -75;
    h = 100;
    p = 0.1;
    
    % 测试不同仰角
    el_low = 5;      % 最低仰角
    el_medium = 30;  % 中等仰角
    el_high = 60;    % 高仰角
    
    A_low = P618_earth_space(f, el_low, lat, lon, h, p);
    A_medium = P618_earth_space(f, el_medium, lat, lon, h, p);
    A_high = P618_earth_space(f, el_high, lat, lon, h, p);
    
    % 验证衰减随仰角增加而减小
    verifyGreaterThan(testCase, A_low, A_medium, ...
                     '低仰角衰减应大于中仰角');
    verifyGreaterThan(testCase, A_medium, A_high, ...
                     '中仰角衰减应大于高仰角');
    
    % 验证低仰角的增强效应
    verifyGreaterThan(testCase, A_low / A_high, 1.5, ...
                     '低仰角衰减应显著大于高仰角');
end

function testCustomMeteorologicalParameters(testCase)
% testCustomMeteorologicalParameters - 测试自定义气象参数

    % 基本链路参数
    f = 18;
    el = 35;
    lat = 25;
    lon = 55;
    h = 500;
    p = 0.01;
    
    % 测试不同的气象条件
    % 场景1: 干燥条件
    opts1.temperature = 285;
    opts1.waterVapor = 3;
    opts1.rainRate = 10;
    opts1.liquidWater = 0.1;
    
    % 场景2: 潮湿条件
    opts2.temperature = 295;
    opts2.waterVapor = 20;
    opts2.rainRate = 50;
    opts2.liquidWater = 1.5;
    
    [A1, comp1] = P618_earth_space(f, el, lat, lon, h, p, opts1);
    [A2, comp2] = P618_earth_space(f, el, lat, lon, h, p, opts2);
    
    % 验证潮湿条件下衰减更大
    verifyGreaterThan(testCase, A2, A1, ...
                     '潮湿条件总衰减应大于干燥条件');
    verifyGreaterThan(testCase, comp2.rain, comp1.rain, ...
                     '潮湿条件降雨衰减应更大');
    verifyGreaterThan(testCase, comp2.cloud, comp1.cloud, ...
                     '潮湿条件云雾衰减应更大');
end

function testPolarizationEffects(testCase)
% testPolarizationEffects - 测试极化方式的影响

    % 基本参数
    f = 15;
    el = 30;
    lat = 35;
    lon = 120;
    h = 100;
    p = 0.01;
    
    % 设置高降雨率以突出极化差异
    opts_H = struct('rainRate', 40, 'polarization', 'H');
    opts_V = struct('rainRate', 40, 'polarization', 'V');
    opts_C = struct('rainRate', 40, 'polarization', 'C');
    
    [A_H, comp_H] = P618_earth_space(f, el, lat, lon, h, p, opts_H);
    [A_V, comp_V] = P618_earth_space(f, el, lat, lon, h, p, opts_V);
    [A_C, comp_C] = P618_earth_space(f, el, lat, lon, h, p, opts_C);
    
    % 验证不同极化方式产生不同的衰减
    % 圆极化通常介于水平和垂直之间
    verifyGreaterThan(testCase, abs(A_H - A_V), 0, ...
                     '水平和垂直极化衰减应不同');
    
    % 验证所有衰减都在合理范围
    verifyGreaterThan(testCase, A_H, 0, '水平极化衰减应为正');
    verifyGreaterThan(testCase, A_V, 0, '垂直极化衰减应为正');
    verifyGreaterThan(testCase, A_C, 0, '圆极化衰减应为正');
end

function testFrequencyDependence(testCase)
% testFrequencyDependence - 测试频率依赖性

    % 固定其他参数
    el = 30;
    lat = 35;
    lon = 120;
    h = 100;
    p = 0.1;
    
    % 测试不同频率
    f_C = 6;      % C波段
    f_Ku = 12;    % Ku波段
    f_Ka = 20;    % Ka波段
    
    [A_C, comp_C] = P618_earth_space(f_C, el, lat, lon, h, p);
    [A_Ku, comp_Ku] = P618_earth_space(f_Ku, el, lat, lon, h, p);
    [A_Ka, comp_Ka] = P618_earth_space(f_Ka, el, lat, lon, h, p);
    
    % 验证气体衰减随频率增加而增加
    verifyGreaterThan(testCase, comp_Ka.gaseous, comp_Ku.gaseous, ...
                     'Ka波段气体衰减应大于Ku波段');
    verifyGreaterThan(testCase, comp_Ku.gaseous, comp_C.gaseous, ...
                     'Ku波段气体衰减应大于C波段');
    
    % 验证总衰减通常随频率增加
    verifyGreaterThan(testCase, A_Ka, A_C, ...
                     '高频段总衰减通常大于低频段');
end

function testInputValidation(testCase)
% testInputValidation - 测试输入参数验证

    % 有效的基础参数
    f = 12;
    el = 30;
    lat = 35;
    lon = 120;
    h = 100;
    p = 0.01;
    
    % 测试频率范围验证
    verifyError(testCase, ...
                @() P618_earth_space(0.5, el, lat, lon, h, p), ...
                'MATLAB:validation:UnableToConvert', ...
                '频率低于1 GHz应报错');
    verifyError(testCase, ...
                @() P618_earth_space(60, el, lat, lon, h, p), ...
                'MATLAB:validation:UnableToConvert', ...
                '频率高于50 GHz应报错');
    
    % 测试仰角范围验证
    verifyError(testCase, ...
                @() P618_earth_space(f, 3, lat, lon, h, p), ...
                'MATLAB:validation:UnableToConvert', ...
                '仰角低于5度应报错');
    verifyError(testCase, ...
                @() P618_earth_space(f, 95, lat, lon, h, p), ...
                'MATLAB:validation:UnableToConvert', ...
                '仰角高于90度应报错');
    
    % 测试纬度范围验证
    verifyError(testCase, ...
                @() P618_earth_space(f, el, -95, lon, h, p), ...
                'MATLAB:validation:UnableToConvert', ...
                '纬度超出范围应报错');
    
    % 测试时间百分比范围验证
    verifyError(testCase, ...
                @() P618_earth_space(f, el, lat, lon, h, 0.0001), ...
                'MATLAB:validation:UnableToConvert', ...
                '时间百分比过小应报错');
    verifyError(testCase, ...
                @() P618_earth_space(f, el, lat, lon, h, 60), ...
                'MATLAB:validation:UnableToConvert', ...
                '时间百分比过大应报错');
end

function testComponentsRelationship(testCase)
% testComponentsRelationship - 测试各衰减分量之间的关系

    % 标准测试场景
    f = 12;
    el = 30;
    lat = 35;
    lon = 120;
    h = 100;
    p = 0.01;
    
    [A_total, comp] = P618_earth_space(f, el, lat, lon, h, p);
    
    % 验证总衰减不小于任何单一分量
    verifyGreaterThanOrEqual(testCase, A_total, comp.gaseous, ...
                            '总衰减应不小于气体衰减');
    verifyGreaterThanOrEqual(testCase, A_total, comp.cloud, ...
                            '总衰减应不小于云雾衰减');
    verifyGreaterThanOrEqual(testCase, A_total, comp.rain, ...
                            '总衰减应不小于降雨衰减');
    
    % 验证分量的典型相对大小
    % 在Ku波段,降雨通常是主要分量
    total_components = comp.gaseous + comp.cloud + comp.rain;
    verifyLessThanOrEqual(testCase, A_total, total_components * 1.5, ...
                         '总衰减应接近各分量之和(考虑统计组合)');
end
