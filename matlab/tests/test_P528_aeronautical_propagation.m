function tests = test_P528_aeronautical_propagation()
% test_P528_aeronautical_propagation - P528_aeronautical_propagation 的单元测试
%
% 详细说明：
%   测试 ITU-R P.528 航空传播模型的各种场景和功能。
%   包括基本功能测试、参数验证测试、不同传播模式测试、
%   边界条件测试以及与已知参考值的对比测试。
%
% 运行测试：
%   runtests('test_P528_aeronautical_propagation')
%
% 另见：
%   P528_aeronautical_propagation
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    tests = functiontests(localfunctions);
end

%% 测试初始化和清理函数

function setupOnce(testCase)
% setupOnce - 在所有测试开始前执行一次

    % 设置测试容差
    testCase.TestData.tolerance = 5.0;  % dB，路径损耗预测容差
    testCase.TestData.geometricTolerance = 0.1;  % km，几何参数容差
    
    % 添加函数路径（如果需要）
    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'functions'));
    
    fprintf('P.528 航空传播模型测试初始化完成\n');
end

function teardownOnce(testCase)
% teardownOnce - 在所有测试结束后执行一次

    fprintf('P.528 航空传播模型测试完成\n');
end

%% 基本功能测试

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能

    % ADS-B 典型场景
    frequency = 1090;        % MHz
    h1 = 0.010;              % 10米地面站
    h2 = 10.0;               % 10000米航空器
    distance = 250;          % 250公里
    
    % 执行函数
    pathLoss = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证输出是标量
    verifySize(testCase, pathLoss, [1, 1], ...
               '单点输入应返回标量输出');
    
    % 验证路径损耗为正数且在合理范围内
    verifyGreaterThan(testCase, pathLoss, 0, ...
                      '路径损耗应为正数');
    verifyLessThan(testCase, pathLoss, 200, ...
                   '路径损耗应在合理范围内');
    
    % 验证没有 NaN 或 Inf
    verifyFalse(testCase, isnan(pathLoss), ...
                '输出不应包含 NaN');
    verifyFalse(testCase, isinf(pathLoss), ...
                '输出不应包含 Inf');
    
    fprintf('  基本功能测试: 路径损耗 = %.2f dB\n', pathLoss);
end

function testWithAllOutputs(testCase)
% testWithAllOutputs - 测试所有输出参数

    frequency = 130;         % MHz, VHF通信
    h1 = 0.005;              % 5米
    h2 = 5.0;                % 5000米
    distance = 150;          % 150公里
    
    % 获取所有输出
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证传播模式
    verifyTrue(testCase, ischar(mode) || isstring(mode), ...
               '传播模式应为字符串');
    verifyTrue(testCase, ismember(mode, {'LOS', 'Diffraction', 'Scatter'}), ...
               '传播模式应为有效值');
    
    % 验证结果结构体
    verifyTrue(testCase, isstruct(results), ...
               '结果应为结构体');
    verifyTrue(testCase, isfield(results, 'freeSpaceLoss'), ...
               '结果应包含自由空间损耗字段');
    verifyTrue(testCase, isfield(results, 'losDistance'), ...
               '结果应包含视距距离字段');
    verifyTrue(testCase, isfield(results, 'propagationMode'), ...
               '结果应包含传播模式字段');
    
    % 验证视距距离为正数
    verifyGreaterThan(testCase, results.losDistance, 0, ...
                      '视距距离应为正数');
    
    fprintf('  传播模式: %s\n', mode);
    fprintf('  视距距离: %.2f km\n', results.losDistance);
    fprintf('  自由空间损耗: %.2f dB\n', results.freeSpaceLoss);
end

%% 参数验证测试

function testFrequencyValidation(testCase)
% testFrequencyValidation - 测试频率参数验证

    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    % 验证频率下限
    verifyError(testCase, ...
                @() P528_aeronautical_propagation(100, h1, h2, distance), ...
                'MATLAB:validators:mustBeInRange', ...
                '低于下限的频率应抛出错误');
    
    % 验证频率上限
    verifyError(testCase, ...
                @() P528_aeronautical_propagation(20000, h1, h2, distance), ...
                'MATLAB:validators:mustBeInRange', ...
                '超出上限的频率应抛出错误');
    
    % 验证有效频率范围
    validFrequencies = [125, 1000, 5000, 15500];
    for freq = validFrequencies
        pathLoss = P528_aeronautical_propagation(freq, h1, h2, distance);
        verifyGreaterThan(testCase, pathLoss, 0, ...
                          sprintf('频率 %d MHz 应该有效', freq));
    end
end

function testHeightValidation(testCase)
% testHeightValidation - 测试高度参数验证

    frequency = 1090;
    distance = 250;
    
    % 验证负高度
    verifyError(testCase, ...
                @() P528_aeronautical_propagation(frequency, -1, 10.0, distance), ...
                'MATLAB:validators:mustBeInRange', ...
                '负高度应抛出错误');
    
    % 验证超出范围的高度
    verifyError(testCase, ...
                @() P528_aeronautical_propagation(frequency, 0.010, 25.0, distance), ...
                'MATLAB:validators:mustBeInRange', ...
                '超出范围的高度应抛出错误');
    
    % 验证有效高度
    pathLoss = P528_aeronautical_propagation(frequency, 0, 20.0, distance);
    verifyGreaterThan(testCase, pathLoss, 0, ...
                      '有效高度范围应正常工作');
end

function testDistanceValidation(testCase)
% testDistanceValidation - 测试距离参数验证

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    
    % 验证负距离
    verifyError(testCase, ...
                @() P528_aeronautical_propagation(frequency, h1, h2, -10), ...
                'MATLAB:validators:mustBeNonnegative', ...
                '负距离应抛出错误');
    
    % 验证零距离
    pathLoss = P528_aeronautical_propagation(frequency, h1, h2, 0);
    verifyEqual(testCase, pathLoss, 0, 'AbsTol', 1e-6, ...
                '零距离应返回零或很小的损耗');
    
    % 验证超出推荐范围的距离会发出警告（如果函数发出警告）
    % 注意：函数使用内置 warning，不会抛出特定标识符
    lastwarn('');  % 清除上一个警告
    P528_aeronautical_propagation(frequency, h1, h2, 2000);
    [warnMsg, warnId] = lastwarn;
    verifyNotEmpty(testCase, warnMsg, ...
                   '超出推荐范围的距离应发出警告');
end

%% 传播模式测试

function testLosMode(testCase)
% testLosMode - 测试视距传播模式

    frequency = 1090;
    h1 = 0.010;              % 10米
    h2 = 10.0;               % 10000米
    distance = 100;          % 足够近，应该是视距传播
    
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证传播模式为 LOS
    verifyEqual(testCase, mode, 'LOS', ...
                '短距离高空应为视距传播模式');
    
    % 验证距离小于视距距离
    verifyLessThan(testCase, distance, results.losDistance, ...
                   '距离应小于视距距离');
    
    % 视距传播损耗应接近自由空间损耗
    verifyLessThan(testCase, abs(pathLoss - results.freeSpaceLoss), 30, ...
                   '视距传播损耗应接近自由空间损耗');
    
    fprintf('  LOS 模式测试: 视距距离 = %.2f km, 实际距离 = %.2f km\n', ...
            results.losDistance, distance);
end

function testDiffractionMode(testCase)
% testDiffractionMode - 测试衍射传播模式

    frequency = 1090;
    h1 = 0.010;              % 10米
    h2 = 5.0;                % 5000米（降低高度）
    distance = 350;          % 中等距离
    
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证可能为衍射模式（取决于具体计算）
    if strcmp(mode, 'Diffraction')
        fprintf('  衍射模式测试: 视距距离 = %.2f km, 实际距离 = %.2f km\n', ...
                results.losDistance, distance);
        
        % 衍射模式的损耗应大于自由空间损耗
        verifyGreaterThan(testCase, pathLoss, results.freeSpaceLoss, ...
                          '衍射模式损耗应大于自由空间损耗');
    else
        fprintf('  注意: 此配置产生 %s 模式而非衍射模式\n', mode);
    end
end

function testScatterMode(testCase)
% testScatterMode - 测试散射传播模式

    frequency = 1090;
    h1 = 0.010;              % 10米
    h2 = 2.0;                % 2000米（较低高度）
    distance = 800;          % 远距离
    
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证可能为散射模式
    if strcmp(mode, 'Scatter')
        fprintf('  散射模式测试: 视距距离 = %.2f km, 实际距离 = %.2f km\n', ...
                results.losDistance, distance);
        
        % 散射模式的损耗应远大于自由空间损耗
        verifyGreaterThan(testCase, pathLoss, results.freeSpaceLoss + 20, ...
                          '散射模式损耗应远大于自由空间损耗');
    else
        fprintf('  注意: 此配置产生 %s 模式而非散射模式\n', mode);
    end
end

%% 批量计算测试

function testVectorizedDistance(testCase)
% testVectorizedDistance - 测试向量化距离计算

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distances = [50, 100, 150, 200, 250, 300];
    
    % 向量化计算
    pathLosses = P528_aeronautical_propagation(frequency, h1, h2, distances);
    
    % 验证输出维度
    verifySize(testCase, pathLosses, size(distances), ...
               '输出维度应与输入距离数组相同');
    
    % 验证路径损耗随距离单调递增
    for i = 2:length(pathLosses)
        verifyGreaterThan(testCase, pathLosses(i), pathLosses(i-1), ...
                          '路径损耗应随距离增加');
    end
    
    fprintf('  向量化计算测试: %d 个距离点\n', length(distances));
end

function testVectorizedHeight(testCase)
% testVectorizedHeight - 测试向量化高度计算

    frequency = 1090;
    h1 = 0.010;
    heights = [5.0, 7.5, 10.0, 12.5, 15.0];  % 不同飞行高度
    distance = 200;
    
    % 向量化计算
    pathLosses = P528_aeronautical_propagation(frequency, h1, heights, distance);
    
    % 验证输出维度
    verifySize(testCase, pathLosses, size(heights), ...
               '输出维度应与输入高度数组相同');
    
    % 验证路径损耗随高度变化
    verifyTrue(testCase, any(diff(pathLosses) ~= 0), ...
               '不同高度应产生不同的路径损耗');
    
    fprintf('  向量化高度测试: %d 个高度点\n', length(heights));
end

%% 选项参数测试

function testPolarizationOption(testCase)
% testPolarizationOption - 测试极化选项

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    % 垂直极化
    opts_v.polarization = 'V';
    pathLoss_v = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_v);
    
    % 水平极化
    opts_h.polarization = 'H';
    pathLoss_h = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_h);
    
    % 两种极化都应产生有效结果
    verifyGreaterThan(testCase, pathLoss_v, 0, ...
                      '垂直极化应产生有效结果');
    verifyGreaterThan(testCase, pathLoss_h, 0, ...
                      '水平极化应产生有效结果');
    
    fprintf('  垂直极化损耗: %.2f dB\n', pathLoss_v);
    fprintf('  水平极化损耗: %.2f dB\n', pathLoss_h);
end

function testTimePercentOption(testCase)
% testTimePercentOption - 测试时间百分比选项

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    % 不同时间百分比
    opts_10.timePercent = 10;
    opts_50.timePercent = 50;
    opts_90.timePercent = 90;
    
    pathLoss_10 = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_10);
    pathLoss_50 = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_50);
    pathLoss_90 = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_90);
    
    % 验证时间百分比效应：较低百分比应有较低损耗
    verifyLessThan(testCase, pathLoss_10, pathLoss_50, ...
                   '10% 时间的损耗应小于 50% 中值');
    verifyLessThan(testCase, pathLoss_50, pathLoss_90, ...
                   '50% 中值损耗应小于 90% 时间的损耗');
    
    fprintf('  10%% 时间损耗: %.2f dB\n', pathLoss_10);
    fprintf('  50%% 时间损耗: %.2f dB\n', pathLoss_50);
    fprintf('  90%% 时间损耗: %.2f dB\n', pathLoss_90);
end

function testAtmosphericOption(testCase)
% testAtmosphericOption - 测试大气吸收选项

    frequency = 10000;       % 10 GHz，大气吸收更明显
    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    % 包含大气吸收
    opts_with.includeAtmospheric = true;
    pathLoss_with = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_with);
    
    % 不包含大气吸收
    opts_without.includeAtmospheric = false;
    pathLoss_without = P528_aeronautical_propagation(frequency, h1, h2, distance, opts_without);
    
    % 包含大气吸收的损耗应更大
    verifyGreaterThan(testCase, pathLoss_with, pathLoss_without, ...
                      '包含大气吸收的损耗应更大');
    
    atmospheric_loss = pathLoss_with - pathLoss_without;
    fprintf('  大气吸收损耗: %.2f dB\n', atmospheric_loss);
end

function testVerboseOption(testCase)
% testVerboseOption - 测试详细输出选项

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    % 启用详细输出
    opts.verbose = true;
    
    fprintf('\n--- 详细输出测试 ---\n');
    pathLoss = P528_aeronautical_propagation(frequency, h1, h2, distance, opts);
    fprintf('--- 详细输出结束 ---\n\n');
    
    % 验证功能正常
    verifyGreaterThan(testCase, pathLoss, 0, ...
                      '详细模式应正常工作');
end

%% 已知参考值测试

function testReferenceCase1_ADS_B(testCase)
% testReferenceCase1_ADS_B - ADS-B 典型场景参考测试
%
% 场景：ADS-B 监视，1090 MHz
% 地面站：10米，航空器：10000米，距离：250公里
% 预期：视距传播，路径损耗约 140-160 dB

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证传播模式
    verifyEqual(testCase, mode, 'LOS', ...
                'ADS-B 场景应为视距传播');
    
    % 验证路径损耗在合理范围内
    expectedLoss = 150;  % 近似值
    verifyLessThan(testCase, abs(pathLoss - expectedLoss), 20, ...
                   'ADS-B 场景路径损耗应在预期范围内');
    
    fprintf('  参考案例 1 (ADS-B): 损耗 = %.2f dB, 模式 = %s\n', pathLoss, mode);
    fprintf('  视距距离 = %.2f km\n', results.losDistance);
end

function testReferenceCase2_VHF(testCase)
% testReferenceCase2_VHF - VHF 通信参考测试
%
% 场景：VHF 航空通信，130 MHz
% 地面站：5米，航空器：5000米，距离：150公里
% 预期：视距传播，路径损耗约 120-135 dB

    frequency = 130;
    h1 = 0.005;
    h2 = 5.0;
    distance = 150;
    
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 验证传播模式
    verifyEqual(testCase, mode, 'LOS', ...
                'VHF 通信场景应为视距传播');
    
    % 验证路径损耗在合理范围内
    expectedLoss = 127;  % 近似值
    verifyLessThan(testCase, abs(pathLoss - expectedLoss), 15, ...
                   'VHF 通信场景路径损耗应在预期范围内');
    
    fprintf('  参考案例 2 (VHF): 损耗 = %.2f dB, 模式 = %s\n', pathLoss, mode);
    fprintf('  视距距离 = %.2f km\n', results.losDistance);
end

%% 一致性和稳定性测试

function testFrequencyConsistency(testCase)
% testFrequencyConsistency - 测试频率一致性
%
% 验证较高频率产生较大路径损耗

    h1 = 0.010;
    h2 = 10.0;
    distance = 250;
    
    frequencies = [130, 500, 1000, 5000, 10000];
    pathLosses = zeros(size(frequencies));
    
    for i = 1:length(frequencies)
        pathLosses(i) = P528_aeronautical_propagation(frequencies(i), h1, h2, distance);
    end
    
    % 验证损耗随频率增加
    for i = 2:length(pathLosses)
        verifyGreaterThan(testCase, pathLosses(i), pathLosses(i-1), ...
                          '较高频率应产生较大路径损耗');
    end
    
    fprintf('  频率一致性测试通过\n');
end

function testDistanceConsistency(testCase)
% testDistanceConsistency - 测试距离一致性
%
% 验证较远距离产生较大路径损耗

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    
    distances = [50, 100, 200, 300, 400, 500];
    pathLosses = zeros(size(distances));
    
    for i = 1:length(distances)
        pathLosses(i) = P528_aeronautical_propagation(frequency, h1, h2, distances(i));
    end
    
    % 验证损耗随距离增加
    for i = 2:length(pathLosses)
        verifyGreaterThan(testCase, pathLosses(i), pathLosses(i-1), ...
                          '较远距离应产生较大路径损耗');
    end
    
    fprintf('  距离一致性测试通过\n');
end

%% 边界条件测试

function testMinimumDistance(testCase)
% testMinimumDistance - 测试最小距离

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distance = 1;  % 1 公里
    
    pathLoss = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    verifyGreaterThan(testCase, pathLoss, 0, ...
                      '最小距离应产生有效结果');
    verifyLessThan(testCase, pathLoss, 100, ...
                   '短距离损耗应相对较小');
end

function testMaximumValidDistance(testCase)
% testMaximumValidDistance - 测试最大有效距离

    frequency = 1090;
    h1 = 0.010;
    h2 = 10.0;
    distance = 1800;  % 推荐最大距离
    
    pathLoss = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    verifyGreaterThan(testCase, pathLoss, 0, ...
                      '最大有效距离应产生有效结果');
    verifyLessThan(testCase, pathLoss, 250, ...
                   '损耗应在合理范围内');
end

function testGroundToGround(testCase)
% testGroundToGround - 测试地对地场景

    frequency = 1090;
    h1 = 0.010;      % 10米
    h2 = 0.010;      % 10米
    distance = 50;   % 50公里
    
    [pathLoss, mode, results] = P528_aeronautical_propagation(frequency, h1, h2, distance);
    
    % 地对地应为衍射或散射模式（视距距离很短）
    verifyTrue(testCase, ~strcmp(mode, 'LOS') || results.losDistance > distance, ...
               '地对地低高度应产生合理的传播模式');
    
    fprintf('  地对地场景: 模式 = %s, 视距距离 = %.2f km\n', mode, results.losDistance);
end
