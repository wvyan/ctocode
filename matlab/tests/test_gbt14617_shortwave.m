function tests = test_gbt14617_shortwave()
% test_gbt14617_shortwave - gbt14617_shortwave 函数的单元测试
%
% 详细说明：
%   测试 GB/T 14617 短波传播预测模型的各项功能，包括：
%   - 基本功能验证
%   - 参数验证
%   - 白天/夜间场景
%   - 不同距离和频率
%   - 边界条件
%
% 运行测试：
%   runtests('test_gbt14617_shortwave')
%
% 另见：
%   gbt14617_shortwave
%
% 作者：项目团队
% 日期：2024-01-15
% 版本：1.0

    tests = functiontests(localfunctions);
end

%% 测试初始化

function setupOnce(testCase)
% setupOnce - 测试环境初始化
    
    % 设置测试容差
    testCase.TestData.tolerance = 1e-6;
    
    % 准备标准测试数据
    % 北京位置
    testCase.TestData.beijing.lat = 39.9;
    testCase.TestData.beijing.lon = 116.4;
    
    % 上海位置
    testCase.TestData.shanghai.lat = 31.2;
    testCase.TestData.shanghai.lon = 121.5;
    
    % 纽约位置（远距离测试）
    testCase.TestData.newyork.lat = 40.7;
    testCase.TestData.newyork.lon = -74.0;
    
    % 白天时间（UTC 12:00）
    testCase.TestData.daytime.year = 2024;
    testCase.TestData.daytime.month = 1;
    testCase.TestData.daytime.day = 15;
    testCase.TestData.daytime.hour = 4;  % UTC 04:00 = 北京时间 12:00
    
    % 夜间时间（UTC 00:00）
    testCase.TestData.nighttime.year = 2024;
    testCase.TestData.nighttime.month = 1;
    testCase.TestData.nighttime.day = 15;
    testCase.TestData.nighttime.hour = 16;  % UTC 16:00 = 北京时间 00:00
    
    % 中等太阳活动
    testCase.TestData.solarMedium.SSN = 80;
    
    % 高太阳活动
    testCase.TestData.solarHigh.SSN = 150;
    
    % 低太阳活动
    testCase.TestData.solarLow.SSN = 20;
    
    fprintf('测试环境初始化完成\n');
end

%% 基本功能测试

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能

    % 准备测试数据
    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;  % 10 MHz
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    % 执行函数
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 验证输出结构体包含必要字段
    verifyTrue(testCase, isstruct(results), '输出应为结构体');
    verifyTrue(testCase, isfield(results, 'pathInfo'), '应包含 pathInfo 字段');
    verifyTrue(testCase, isfield(results, 'ionospheric'), '应包含 ionospheric 字段');
    verifyTrue(testCase, isfield(results, 'propagation'), '应包含 propagation 字段');
    verifyTrue(testCase, isfield(results, 'performance'), '应包含 performance 字段');
    
    % 验证路径信息
    verifyGreaterThan(testCase, results.pathInfo.distance, 0, '距离应为正数');
    verifyGreaterThanOrEqual(testCase, results.pathInfo.azimuth, 0, '方位角应 >= 0');
    verifyLessThan(testCase, results.pathInfo.azimuth, 360, '方位角应 < 360');
    
    % 验证电离层参数
    verifyGreaterThan(testCase, results.ionospheric.MUF, results.ionospheric.LOF, ...
        'MUF 应大于 LOF');
    verifyGreaterThan(testCase, results.ionospheric.FOT, results.ionospheric.LOF, ...
        'FOT 应大于 LOF');
    verifyLessThan(testCase, results.ionospheric.FOT, results.ionospheric.MUF, ...
        'FOT 应小于 MUF');
    
    % 验证传播损耗为正数
    verifyGreaterThan(testCase, results.propagation.freeSpaceLoss, 0, ...
        '自由空间损耗应为正数');
    verifyGreaterThanOrEqual(testCase, results.propagation.absorptionLoss, 0, ...
        '吸收损耗应为非负数');
    verifyGreaterThan(testCase, results.propagation.totalLoss, 0, ...
        '总损耗应为正数');
end

function testDaytimeScenario(testCase)
% testDaytimeScenario - 测试白天场景

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 12.0;  % 12 MHz
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 验证白天特性
    verifyTrue(testCase, results.ionospheric.isDaytime, '应判断为白天');
    
    % 白天 MUF 应该相对较高
    verifyGreaterThan(testCase, results.ionospheric.MUF, 15, ...
        '白天 MUF 应该较高');
    
    % 白天吸收损耗应该较高
    verifyGreaterThan(testCase, results.propagation.absorptionLoss, 0, ...
        '白天吸收损耗应该存在');
end

function testNighttimeScenario(testCase)
% testNighttimeScenario - 测试夜间场景

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 8.0;  % 8 MHz
    dt = testCase.TestData.nighttime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 验证夜间特性
    verifyFalse(testCase, results.ionospheric.isDaytime, '应判断为夜间');
    
    % 夜间 MUF 应该相对较低
    verifyLessThan(testCase, results.ionospheric.MUF, 20, ...
        '夜间 MUF 应该较低');
    
    % 夜间吸收损耗应该较低
    verifyGreaterThanOrEqual(testCase, results.propagation.absorptionLoss, 0, ...
        '夜间吸收损耗应该较小');
end

%% 参数验证测试

function testInvalidFrequency(testCase)
% testInvalidFrequency - 测试无效频率参数

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    % 频率过低（< 3 MHz）
    verifyError(testCase, ...
        @() gbt14617_shortwave(tx, rx, 2.0, dt, solar), ...
        'MATLAB:validators:mustBeInRange', ...
        '频率过低应抛出错误');
    
    % 频率过高（> 30 MHz）
    verifyError(testCase, ...
        @() gbt14617_shortwave(tx, rx, 35.0, dt, solar), ...
        'MATLAB:validators:mustBeInRange', ...
        '频率过高应抛出错误');
end

function testInvalidLocation(testCase)
% testInvalidLocation - 测试无效位置参数

    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    % 纬度超出范围
    invalidTx.lat = 95.0;
    invalidTx.lon = 116.4;
    verifyError(testCase, ...
        @() gbt14617_shortwave(invalidTx, rx, freq, dt, solar), ...
        'MATLAB:error', ...
        '无效纬度应抛出错误');
    
    % 经度超出范围
    invalidTx2.lat = 39.9;
    invalidTx2.lon = 200.0;
    verifyError(testCase, ...
        @() gbt14617_shortwave(invalidTx2, rx, freq, dt, solar), ...
        'MATLAB:error', ...
        '无效经度应抛出错误');
end

function testInvalidSolarData(testCase)
% testInvalidSolarData - 测试无效太阳活动参数

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    
    % SSN 超出范围
    invalidSolar.SSN = 250;
    verifyError(testCase, ...
        @() gbt14617_shortwave(tx, rx, freq, dt, invalidSolar), ...
        'MATLAB:error', ...
        'SSN 超出范围应抛出错误');
    
    % 缺少太阳活动参数
    emptySolar = struct();
    verifyError(testCase, ...
        @() gbt14617_shortwave(tx, rx, freq, dt, emptySolar), ...
        'MATLAB:error', ...
        '缺少太阳活动参数应抛出错误');
end

%% 不同场景测试

function testShortDistance(testCase)
% testShortDistance - 测试短距离传播（单跳）

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 北京到上海约 1000 km，应该是单跳
    verifyLessThanOrEqual(testCase, results.pathInfo.hops, 1, ...
        '短距离应为单跳传播');
    
    % 验证距离在合理范围内（约 1000-1200 km）
    verifyGreaterThan(testCase, results.pathInfo.distance, 900, ...
        '北京到上海距离应 > 900 km');
    verifyLessThan(testCase, results.pathInfo.distance, 1300, ...
        '北京到上海距离应 < 1300 km');
end

function testLongDistance(testCase)
% testLongDistance - 测试长距离传播（多跳）

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.newyork;
    freq = 15.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarHigh;  % 长距离需要高太阳活动
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 北京到纽约约 11000 km，应该是多跳
    verifyGreaterThan(testCase, results.pathInfo.hops, 1, ...
        '长距离应为多跳传播');
    
    % 验证距离在合理范围内（约 10000-12000 km）
    verifyGreaterThan(testCase, results.pathInfo.distance, 10000, ...
        '北京到纽约距离应 > 10000 km');
end

function testMultipleFrequencies(testCase)
% testMultipleFrequencies - 测试多频率扫描

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freqs = [5, 10, 15, 20];  % MHz
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(tx, rx, freqs, dt, solar);
    
    % 验证返回多个频率的结果
    verifyTrue(testCase, isfield(results, 'frequency'), ...
        '应包含 frequency 字段');
    verifyEqual(testCase, length(results.frequency), length(freqs), ...
        '频率数量应匹配');
    
    % 验证每个频率都有对应的结果
    verifyEqual(testCase, length(results.propagation), length(freqs), ...
        '传播结果数量应匹配');
    verifyEqual(testCase, length(results.performance), length(freqs), ...
        '性能结果数量应匹配');
    
    % 验证损耗随频率的变化趋势
    % 自由空间损耗应随频率增加
    for i = 2:length(freqs)
        verifyGreaterThan(testCase, ...
            results.propagation{i}.freeSpaceLoss, ...
            results.propagation{i-1}.freeSpaceLoss, ...
            '自由空间损耗应随频率增加');
    end
end

function testSolarActivityEffect(testCase)
% testSolarActivityEffect - 测试太阳活动影响

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 12.0;
    dt = testCase.TestData.daytime;
    
    % 低太阳活动
    resultsLow = gbt14617_shortwave(tx, rx, freq, dt, testCase.TestData.solarLow);
    
    % 高太阳活动
    resultsHigh = gbt14617_shortwave(tx, rx, freq, dt, testCase.TestData.solarHigh);
    
    % 高太阳活动时 MUF 应该更高
    verifyGreaterThan(testCase, resultsHigh.ionospheric.MUF, ...
        resultsLow.ionospheric.MUF, ...
        '高太阳活动时 MUF 应更高');
    
    % 高太阳活动时 f0F2 应该更高
    verifyGreaterThan(testCase, resultsHigh.ionospheric.f0F2, ...
        resultsLow.ionospheric.f0F2, ...
        '高太阳活动时 f0F2 应更高');
end

function testF107Input(testCase)
% testF107Input - 测试使用 F10.7 指数作为输入

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    
    % 使用 F10.7 指数
    solarF107.F107 = 140;  % 对应 SSN ≈ 80
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solarF107);
    
    % 验证函数能正常执行
    verifyTrue(testCase, isstruct(results), '使用 F10.7 应能正常执行');
    verifyTrue(testCase, isfield(results, 'ionospheric'), ...
        '应返回电离层参数');
end

%% 性能指标测试

function testSystemParameters(testCase)
% testSystemParameters - 测试系统参数影响

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    % 默认参数
    results1 = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 增大发射功率
    opts.txPower = 20;  % 100W
    opts.txGain = 10;   % 10 dBi
    results2 = gbt14617_shortwave(tx, rx, freq, dt, solar, opts);
    
    % 更高发射功率应导致更高的信噪比
    verifyGreaterThan(testCase, results2.performance.SNR, ...
        results1.performance.SNR, ...
        '更高发射功率应提高 SNR');
    
    % 更高 SNR 应提高可用度
    if results1.performance.usable && results2.performance.usable
        verifyGreaterThanOrEqual(testCase, results2.performance.availability, ...
            results1.performance.availability, ...
            '更高 SNR 应提高可用度');
    end
end

function testFrequencyUsability(testCase)
% testFrequencyUsability - 测试频率可用性判断

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    % 先获取 MUF 和 LOF
    resultsRef = gbt14617_shortwave(tx, rx, 10.0, dt, solar);
    MUF = resultsRef.ionospheric.MUF;
    LOF = resultsRef.ionospheric.LOF;
    
    % 测试低于 LOF 的频率
    if LOF > 4
        freqLow = LOF - 1;
        resultsLow = gbt14617_shortwave(tx, rx, freqLow, dt, solar);
        verifyFalse(testCase, resultsLow.performance.usable, ...
            '低于 LOF 的频率应不可用');
    end
    
    % 测试高于 MUF 的频率
    if MUF < 25
        freqHigh = MUF + 2;
        resultsHigh = gbt14617_shortwave(tx, rx, freqHigh, dt, solar);
        verifyFalse(testCase, resultsHigh.performance.usable, ...
            '高于 MUF 的频率应不可用');
    end
    
    % 测试 FOT 附近的频率（应该可用）
    FOT = resultsRef.ionospheric.FOT;
    resultsFOT = gbt14617_shortwave(tx, rx, FOT, dt, solar);
    % FOT 应该有较高的可用度
    verifyGreaterThan(testCase, resultsFOT.performance.availability, 0.5, ...
        'FOT 应该有较高的可用度');
end

%% 边界条件测试

function testEquatorialPath(testCase)
% testEquatorialPath - 测试赤道附近路径

    % 赤道附近位置
    txEquator.lat = 0.0;
    txEquator.lon = 100.0;
    rxEquator.lat = 0.0;
    rxEquator.lon = 110.0;
    
    freq = 12.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(txEquator, rxEquator, freq, dt, solar);
    
    % 验证能正常计算
    verifyTrue(testCase, isstruct(results), '赤道路径应能正常计算');
    verifyGreaterThan(testCase, results.ionospheric.MUF, 0, ...
        '赤道路径 MUF 应为正数');
end

function testPolarPath(testCase)
% testPolarPath - 测试极区路径

    % 高纬度位置
    txPolar.lat = 75.0;
    txPolar.lon = 50.0;
    rxPolar.lat = 70.0;
    rxPolar.lon = 60.0;
    
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(txPolar, rxPolar, freq, dt, solar);
    
    % 验证能正常计算
    verifyTrue(testCase, isstruct(results), '极区路径应能正常计算');
    
    % 应该有极区警告
    verifyTrue(testCase, ~isempty(results.warnings), ...
        '极区路径应产生警告');
end

function testZeroDistance(testCase)
% testZeroDistance - 测试极短距离

    % 相同位置
    tx.lat = 40.0;
    tx.lon = 116.0;
    rx.lat = 40.01;  % 非常接近
    rx.lon = 116.01;
    
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 应该有距离警告
    hasDistanceWarning = false;
    for i = 1:length(results.warnings)
        if contains(results.warnings{i}, '距离过短')
            hasDistanceWarning = true;
            break;
        end
    end
    verifyTrue(testCase, hasDistanceWarning, ...
        '极短距离应产生警告');
end

%% 数值精度测试

function testNumericalConsistency(testCase)
% testNumericalConsistency - 测试数值一致性

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    % 多次运行应得到相同结果
    results1 = gbt14617_shortwave(tx, rx, freq, dt, solar);
    results2 = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 验证关键参数一致
    verifyEqual(testCase, results1.pathInfo.distance, ...
        results2.pathInfo.distance, ...
        'AbsTol', testCase.TestData.tolerance, ...
        '路径距离应一致');
    
    verifyEqual(testCase, results1.ionospheric.MUF, ...
        results2.ionospheric.MUF, ...
        'AbsTol', testCase.TestData.tolerance, ...
        'MUF 应一致');
    
    verifyEqual(testCase, results1.propagation.totalLoss, ...
        results2.propagation.totalLoss, ...
        'AbsTol', testCase.TestData.tolerance, ...
        '总损耗应一致');
end

function testEnergyConservation(testCase)
% testEnergyConservation - 测试能量守恒

    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    opts.txPower = 10;  % dBW
    opts.txGain = 5;    % dBi
    opts.rxGain = 3;    % dBi
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar, opts);
    
    % 验证能量守恒：接收功率 = 发射功率 + 增益 - 损耗
    expectedRxPower = opts.txPower + opts.txGain + opts.rxGain - ...
        results.propagation.totalLoss;
    
    verifyEqual(testCase, results.performance.rxPower, expectedRxPower, ...
        'AbsTol', 0.1, ...
        '接收功率应满足能量守恒');
end

%% 回归测试

function testReferenceScenario(testCase)
% testReferenceScenario - 参考场景测试
%
% 使用一个标准场景，验证结果在预期范围内

    % 标准场景：北京到上海，白天，中等太阳活动，10 MHz
    tx = testCase.TestData.beijing;
    rx = testCase.TestData.shanghai;
    freq = 10.0;
    dt = testCase.TestData.daytime;
    solar = testCase.TestData.solarMedium;
    
    results = gbt14617_shortwave(tx, rx, freq, dt, solar);
    
    % 验证关键参数在合理范围内
    % 距离约 1000-1200 km
    verifyGreaterThan(testCase, results.pathInfo.distance, 900);
    verifyLessThan(testCase, results.pathInfo.distance, 1300);
    
    % MUF 在白天中等太阳活动下应在 15-30 MHz
    verifyGreaterThan(testCase, results.ionospheric.MUF, 15);
    verifyLessThan(testCase, results.ionospheric.MUF, 35);
    
    % LOF 应在 2-8 MHz
    verifyGreaterThan(testCase, results.ionospheric.LOF, 2);
    verifyLessThan(testCase, results.ionospheric.LOF, 10);
    
    % 10 MHz 应该在 LOF 和 MUF 之间，因此应该可用
    verifyTrue(testCase, freq > results.ionospheric.LOF, ...
        '10 MHz 应高于 LOF');
    verifyTrue(testCase, freq < results.ionospheric.MUF, ...
        '10 MHz 应低于 MUF');
    
    % 自由空间损耗应在合理范围内（约 110-120 dB）
    verifyGreaterThan(testCase, results.propagation.freeSpaceLoss, 100);
    verifyLessThan(testCase, results.propagation.freeSpaceLoss, 130);
end
