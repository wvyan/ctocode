function tests = test_P1546_point_to_area()
% test_P1546_point_to_area - P1546_point_to_area 函数的单元测试
%
% 详细说明：
%   测试 ITU-R P.1546 点对区域传播预测模型的实现。
%   包括基本功能测试、参数验证、不同环境场景、边界条件等。
%
% 运行测试：
%   runtests('test_P1546_point_to_area')
%   result = runtests('test_P1546_point_to_area')
%
% 另见：
%   P1546_point_to_area, functiontests
%
% 作者：项目团队
% 日期：2024-11-01
% 版本：1.0

    tests = functiontests(localfunctions);
end

%% 测试初始化和清理函数

function setupOnce(testCase)
% setupOnce - 在所有测试开始前执行一次

    % 添加函数路径
    addpath(fullfile(pwd, '../functions'));
    
    % 设置测试容差
    testCase.TestData.tolerance = 2.0;  % dB
    testCase.TestData.basic_tolerance = 1.0;  % dB (基本场强)
    
    fprintf('测试环境初始化完成\n');
end

function teardownOnce(testCase)
% teardownOnce - 在所有测试结束后执行一次

    fprintf('测试环境清理完成\n');
end

function setup(testCase)
% setup - 在每个测试前执行

    % 设置随机种子以确保可重复性
    rng(42);
end

%% 基本功能测试

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能

    % 标准参数：FM 广播
    frequency = 100;  % MHz
    distance = 10;    % km
    h1 = 150;         % m
    h2 = 10;          % m
    
    % 执行函数
    E = P1546_point_to_area(frequency, distance, h1, h2);
    
    % 验证输出是标量
    verifySize(testCase, E, [1, 1], '输出应为标量');
    
    % 验证输出是数值类型
    verifyClass(testCase, E, 'double', '输出应为 double 类型');
    
    % 验证输出在合理范围内（FM广播典型场强）
    verifyGreaterThan(testCase, E, 40, '场强应大于 40 dB(μV/m)');
    verifyLessThan(testCase, E, 120, '场强应小于 120 dB(μV/m)');
end

function testWithDetailedInfo(testCase)
% testWithDetailedInfo - 测试详细信息输出

    frequency = 600;
    distance = 20;
    h1 = 75;
    h2 = 10;
    
    % 执行函数并获取详细信息
    [E, info] = P1546_point_to_area(frequency, distance, h1, h2);
    
    % 验证 info 结构体包含必要的字段
    verifyTrue(testCase, isfield(info, 'E_basic'), ...
               'info 应包含 E_basic 字段');
    verifyTrue(testCase, isfield(info, 'correction_heff'), ...
               'info 应包含 correction_heff 字段');
    verifyTrue(testCase, isfield(info, 'correction_h2'), ...
               'info 应包含 correction_h2 字段');
    verifyTrue(testCase, isfield(info, 'clutter_loss'), ...
               'info 应包含 clutter_loss 字段');
    
    % 验证修正值的合理性
    verifyGreaterThan(testCase, info.E_basic, 0, ...
                      '基本场强应为正值');
    verifyGreaterThanOrEqual(testCase, info.clutter_loss, 0, ...
                             '杂波损耗应为非负值');
end

%% 参数验证测试

function testFrequencyRange(testCase)
% testFrequencyRange - 测试频率范围验证

    distance = 10;
    h1 = 50;
    h2 = 10;
    
    % 有效频率应该正常工作
    E1 = P1546_point_to_area(100, distance, h1, h2);
    verifyClass(testCase, E1, 'double', '有效频率应正常工作');
    
    E2 = P1546_point_to_area(2000, distance, h1, h2);
    verifyClass(testCase, E2, 'double', '高频应正常工作');
    
    % 超出范围的频率应该抛出错误
    verifyError(testCase, ...
                @() P1546_point_to_area(20, distance, h1, h2), ...
                'MATLAB:validation:UnableToConvert', ...
                '低于 30 MHz 应抛出错误');
    
    verifyError(testCase, ...
                @() P1546_point_to_area(4000, distance, h1, h2), ...
                'MATLAB:validation:UnableToConvert', ...
                '高于 3000 MHz 应抛出错误');
end

function testDistanceRange(testCase)
% testDistanceRange - 测试距离范围

    frequency = 900;
    h1 = 30;
    h2 = 1.5;
    
    % 有效距离范围
    E1 = P1546_point_to_area(frequency, 1, h1, h2);
    verifyClass(testCase, E1, 'double', '1 km 应正常工作');
    
    E2 = P1546_point_to_area(frequency, 50, h1, h2);
    verifyClass(testCase, E2, 'double', '50 km 应正常工作');
    
    E3 = P1546_point_to_area(frequency, 500, h1, h2);
    verifyClass(testCase, E3, 'double', '500 km 应正常工作');
end

function testAntennaHeightRange(testCase)
% testAntennaHeightRange - 测试天线高度范围

    frequency = 900;
    distance = 10;
    
    % 有效天线高度
    E1 = P1546_point_to_area(frequency, distance, 10, 10);
    verifyClass(testCase, E1, 'double', '最小高度应正常工作');
    
    E2 = P1546_point_to_area(frequency, distance, 600, 10);
    verifyClass(testCase, E2, 'double', '中等高度应正常工作');
    
    E3 = P1546_point_to_area(frequency, distance, 1200, 10);
    verifyClass(testCase, E3, 'double', '最大高度应正常工作');
    
    % 超出范围应该抛出错误
    verifyError(testCase, ...
                @() P1546_point_to_area(frequency, distance, 5, 10), ...
                'MATLAB:validation:UnableToConvert', ...
                '天线高度过低应抛出错误');
end

%% 不同环境类型测试

function testUrbanEnvironment(testCase)
% testUrbanEnvironment - 测试城市环境

    frequency = 1800;
    distance = 5;
    h1 = 40;
    h2 = 1.5;
    
    opts.clutter_type = 'Urban';
    [E_urban, info_urban] = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 城市环境应该有较大的杂波损耗
    verifyGreaterThan(testCase, info_urban.clutter_loss, 5, ...
                      '城市环境应有显著的杂波损耗');
    
    % 与农村环境比较
    opts.clutter_type = 'Rural';
    [E_rural, info_rural] = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 城市场强应低于农村
    verifyLessThan(testCase, E_urban, E_rural, ...
                   '城市场强应低于农村场强');
    
    % 杂波损耗差异应合理
    clutter_diff = info_urban.clutter_loss - info_rural.clutter_loss;
    verifyGreaterThan(testCase, clutter_diff, 5, ...
                      '城市和农村的杂波损耗差异应显著');
end

function testSuburbanEnvironment(testCase)
% testSuburbanEnvironment - 测试郊区环境

    frequency = 900;
    distance = 10;
    h1 = 30;
    h2 = 1.5;
    
    % 比较三种环境
    opts_urban.clutter_type = 'Urban';
    opts_suburban.clutter_type = 'Suburban';
    opts_rural.clutter_type = 'Rural';
    
    E_urban = P1546_point_to_area(frequency, distance, h1, h2, opts_urban);
    E_suburban = P1546_point_to_area(frequency, distance, h1, h2, opts_suburban);
    E_rural = P1546_point_to_area(frequency, distance, h1, h2, opts_rural);
    
    % 验证顺序：农村 > 郊区 > 城市
    verifyGreaterThan(testCase, E_rural, E_suburban, ...
                      '农村场强应高于郊区');
    verifyGreaterThan(testCase, E_suburban, E_urban, ...
                      '郊区场强应高于城市');
end

function testOpenEnvironment(testCase)
% testOpenEnvironment - 测试开阔地环境

    frequency = 600;
    distance = 20;
    h1 = 75;
    h2 = 10;
    
    opts.clutter_type = 'Open';
    [E_open, info_open] = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 开阔地应该没有杂波损耗
    verifyEqual(testCase, info_open.clutter_loss, 0, ...
                'AbsTol', 0.01, ...
                '开阔地不应有杂波损耗');
    
    % 与农村比较
    opts.clutter_type = 'Rural';
    E_rural = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 开阔地场强应高于农村
    verifyGreaterThan(testCase, E_open, E_rural, ...
                      '开阔地场强应高于农村');
end

%% 时间和位置百分比测试

function testTimePercentage(testCase)
% testTimePercentage - 测试时间百分比修正

    frequency = 100;
    distance = 50;
    h1 = 150;
    h2 = 10;
    
    % 测试不同时间百分比
    opts_50.time_percentage = 50;
    opts_10.time_percentage = 10;
    opts_1.time_percentage = 1;
    
    E_50 = P1546_point_to_area(frequency, distance, h1, h2, opts_50);
    E_10 = P1546_point_to_area(frequency, distance, h1, h2, opts_10);
    E_1 = P1546_point_to_area(frequency, distance, h1, h2, opts_1);
    
    % 时间百分比越低，场强应越低（更可靠的覆盖）
    verifyLessThan(testCase, E_1, E_10, ...
                   '1% 时间的场强应低于 10%');
    verifyLessThan(testCase, E_10, E_50, ...
                   '10% 时间的场强应低于 50%');
    
    % 验证修正量在合理范围内
    delta_10 = E_50 - E_10;
    verifyGreaterThan(testCase, delta_10, 5, ...
                      '50% 到 10% 的修正应大于 5 dB');
    verifyLessThan(testCase, delta_10, 10, ...
                   '50% 到 10% 的修正应小于 10 dB');
end

function testLocationPercentage(testCase)
% testLocationPercentage - 测试位置百分比修正

    frequency = 900;
    distance = 20;
    h1 = 50;
    h2 = 1.5;
    
    % 测试不同位置百分比
    opts_50.location_percentage = 50;
    opts_90.location_percentage = 90;
    opts_10.location_percentage = 10;
    
    E_50 = P1546_point_to_area(frequency, distance, h1, h2, opts_50);
    E_90 = P1546_point_to_area(frequency, distance, h1, h2, opts_90);
    E_10 = P1546_point_to_area(frequency, distance, h1, h2, opts_10);
    
    % 位置百分比越高，场强应越高
    verifyGreaterThan(testCase, E_90, E_50, ...
                      '90% 位置的场强应高于 50%');
    verifyLessThan(testCase, E_10, E_50, ...
                   '10% 位置的场强应低于 50%');
end

%% 地形和有效高度测试

function testEffectiveHeight(testCase)
% testEffectiveHeight - 测试有效天线高度修正

    frequency = 600;
    distance = 30;
    h1 = 50;
    h2 = 10;
    
    % 标准情况（有效高度 = 名义高度）
    opts_std.effective_height = h1;
    E_std = P1546_point_to_area(frequency, distance, h1, h2, opts_std);
    
    % 有效高度更高（有利地形）
    opts_high.effective_height = h1 + 20;
    E_high = P1546_point_to_area(frequency, distance, h1, h2, opts_high);
    
    % 有效高度更低（不利地形）
    opts_low.effective_height = h1 - 20;
    E_low = P1546_point_to_area(frequency, distance, h1, h2, opts_low);
    
    % 有效高度越高，场强应越高
    verifyGreaterThan(testCase, E_high, E_std, ...
                      '有效高度增加应提高场强');
    verifyLessThan(testCase, E_low, E_std, ...
                   '有效高度降低应降低场强');
end

function testTerrainSlope(testCase)
% testTerrainSlope - 测试地形起伏角修正

    frequency = 900;
    distance = 40;
    h1 = 75;
    h2 = 10;
    
    % 平坦地形
    opts_flat.terrain_slope = 0;
    E_flat = P1546_point_to_area(frequency, distance, h1, h2, opts_flat);
    
    % 下坡（负角度，有利）
    opts_down.terrain_slope = -1;
    E_down = P1546_point_to_area(frequency, distance, h1, h2, opts_down);
    
    % 上坡（正角度，不利）
    opts_up.terrain_slope = 1;
    E_up = P1546_point_to_area(frequency, distance, h1, h2, opts_up);
    
    % 下坡应比平坦好，上坡应比平坦差
    verifyGreaterThan(testCase, E_down, E_flat, ...
                      '下坡地形应改善传播');
    verifyLessThan(testCase, E_up, E_flat, ...
                   '上坡地形应恶化传播');
end

%% 向量化和批量计算测试

function testVectorDistance(testCase)
% testVectorDistance - 测试向量距离输入

    frequency = 100;
    distances = [5, 10, 20, 50, 100];
    h1 = 150;
    h2 = 10;
    
    % 执行向量计算
    E = P1546_point_to_area(frequency, distances, h1, h2);
    
    % 验证输出维度
    verifySize(testCase, E, size(distances), ...
               '输出维度应与距离向量匹配');
    
    % 验证场强随距离递减
    for i = 1:length(distances)-1
        verifyGreaterThan(testCase, E(i), E(i+1), ...
                          '场强应随距离递减');
    end
end

function testVectorFrequency(testCase)
% testVectorFrequency - 测试向量频率输入

    frequencies = [100, 600, 2000];
    distance = 20;
    h1 = 75;
    h2 = 10;
    
    % 执行向量计算
    E = P1546_point_to_area(frequencies, distance, h1, h2);
    
    % 验证输出维度
    verifySize(testCase, E, size(frequencies), ...
               '输出维度应与频率向量匹配');
    
    % 验证所有值都是有限的
    verifyTrue(testCase, all(isfinite(E)), ...
               '所有输出值应为有限值');
end

%% ITU 案例研究验证测试

function testITU_Case_FM_Broadcast(testCase)
% testITU_Case_FM_Broadcast - 验证 FM 广播案例

    % ITU 案例：FM 广播，100 MHz，150m 天线高度
    frequency = 100;
    distance = 50;
    h1 = 150;
    h2 = 10;
    
    opts.clutter_type = 'Rural';
    opts.time_percentage = 50;
    opts.location_percentage = 50;
    
    E = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 预期值基于 ITU-R P.1546 标称曲线（近似）
    E_expected = 53;  % dB(μV/m)
    
    % 验证结果在容差范围内
    verifyEqual(testCase, E, E_expected, ...
                'AbsTol', testCase.TestData.tolerance, ...
                'FM 广播案例应与 ITU 参考值接近');
end

function testITU_Case_Mobile_900MHz(testCase)
% testITU_Case_Mobile_900MHz - 验证移动通信案例

    % GSM 900 MHz，30m 天线高度，城市环境
    frequency = 900;
    distance = 10;
    h1 = 30;
    h2 = 1.5;
    
    opts.clutter_type = 'Urban';
    opts.time_percentage = 50;
    
    [E, info] = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 验证基本场强在合理范围内
    verifyGreaterThan(testCase, info.E_basic, 50, ...
                      '基本场强应在合理范围');
    verifyLessThan(testCase, info.E_basic, 90, ...
                   '基本场强应在合理范围');
    
    % 验证城市杂波损耗
    verifyGreaterThan(testCase, info.clutter_loss, 10, ...
                      '城市环境应有显著杂波损耗');
end

function testITU_Case_UHF_TV(testCase)
% testITU_Case_UHF_TV - 验证 UHF 电视案例

    % UHF 电视，600 MHz，300m 天线高度
    frequency = 600;
    distance = 100;
    h1 = 300;
    h2 = 10;
    
    opts.clutter_type = 'Suburban';
    opts.time_percentage = 50;
    
    E = P1546_point_to_area(frequency, distance, h1, h2, opts);
    
    % 远距离应该有较低的场强
    verifyGreaterThan(testCase, E, 20, ...
                      '远距离场强应大于 20 dB(μV/m)');
    verifyLessThan(testCase, E, 60, ...
                   '远距离场强应小于 60 dB(μV/m)');
end

%% 边界条件测试

function testMinimumDistance(testCase)
% testMinimumDistance - 测试最小距离

    frequency = 900;
    distance = 1;  % 最小距离
    h1 = 30;
    h2 = 10;
    
    E = P1546_point_to_area(frequency, distance, h1, h2);
    
    % 近距离应该有很高的场强
    verifyGreaterThan(testCase, E, 80, ...
                      '最小距离应有高场强');
end

function testMaximumDistance(testCase)
% testMaximumDistance - 测试最大距离

    frequency = 100;
    distance = 1000;  % 最大距离
    h1 = 600;
    h2 = 10;
    
    E = P1546_point_to_area(frequency, distance, h1, h2);
    
    % 远距离应该有较低的场强，但不应该是 NaN 或 Inf
    verifyTrue(testCase, isfinite(E), ...
               '最大距离应返回有限值');
    verifyLessThan(testCase, E, 50, ...
                   '最大距离应有低场强');
end

function testFrequencyDependence(testCase)
% testFrequencyDependence - 测试频率依赖性

    frequencies = [100, 600, 2000];
    distance = 30;
    h1 = 75;
    h2 = 10;
    
    E = zeros(size(frequencies));
    for i = 1:length(frequencies)
        E(i) = P1546_point_to_area(frequencies(i), distance, h1, h2);
    end
    
    % 验证所有频率都返回有效值
    verifyTrue(testCase, all(isfinite(E)), ...
               '所有频率应返回有限值');
    
    % 频率越高，一般场强越低（在相同功率下）
    % 但这取决于具体的传播特性，所以只验证合理性
    verifyTrue(testCase, all(E > -50) && all(E < 150), ...
               '所有场强值应在合理范围内');
end

%% 性能测试

function testPerformanceMultipleDistances(testCase)
% testPerformanceMultipleDistances - 测试多距离计算性能

    frequency = 900;
    distances = logspace(0, 2, 100);  % 1 到 100 km，100 个点
    h1 = 30;
    h2 = 1.5;
    
    % 计时
    tic;
    E = P1546_point_to_area(frequency, distances, h1, h2);
    elapsed_time = toc;
    
    % 验证在合理时间内完成（100 个点应在 1 秒内）
    verifyLessThan(testCase, elapsed_time, 1.0, ...
                   '100 个距离点应在 1 秒内计算完成');
    
    % 验证输出正确
    verifySize(testCase, E, size(distances), ...
               '输出维度应正确');
    verifyTrue(testCase, all(isfinite(E)), ...
               '所有输出应为有限值');
end
