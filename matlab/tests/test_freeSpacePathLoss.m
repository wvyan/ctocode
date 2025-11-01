function tests = test_freeSpacePathLoss()
% test_freeSpacePathLoss - 自由空间路径损耗模型的单元测试
%
% 详细说明：
%   测试 freeSpacePathLoss 函数的各种功能和边界情况。
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    tests = functiontests(localfunctions);
end

function testBasicCalculation(testCase)
% testBasicCalculation - 测试基本计算功能
    
    % 测试已知值：1 km, 900 MHz
    % FSPL = 32.45 + 20*log10(900) + 20*log10(1) = 32.45 + 59.08 + 0 = 91.53 dB
    distance = 1;
    frequency = 900;
    expected = 32.45 + 20*log10(900) + 20*log10(1);
    
    actual = freeSpacePathLoss(distance, frequency);
    
    verifyEqual(testCase, actual, expected, 'AbsTol', 0.01, ...
                '基本路径损耗计算不正确');
end

function testArrayInput(testCase)
% testArrayInput - 测试数组输入
    
    distances = [0.1, 1, 10];
    frequency = 1800;
    
    losses = freeSpacePathLoss(distances, frequency);
    
    % 验证输出大小
    verifySize(testCase, losses, size(distances), ...
               '输出数组大小与输入不匹配');
    
    % 验证损耗随距离单调递增
    verifyTrue(testCase, all(diff(losses) > 0), ...
               '路径损耗应随距离单调递增');
end

function testUnitConversion(testCase)
% testUnitConversion - 测试单位转换
    
    % 1000米应该等于1公里
    opts_m.unit = 'm';
    opts_km.unit = 'km';
    
    loss_m = freeSpacePathLoss(1000, 900, opts_m);
    loss_km = freeSpacePathLoss(1, 900, opts_km);
    
    verifyEqual(testCase, loss_m, loss_km, 'AbsTol', 0.01, ...
                '单位转换结果不一致');
end

function testFrequencyDoubling(testCase)
% testFrequencyDoubling - 测试频率加倍效应
    
    % 频率加倍应导致损耗增加约6 dB
    distance = 5;
    f1 = 900;
    f2 = 1800;
    
    loss1 = freeSpacePathLoss(distance, f1);
    loss2 = freeSpacePathLoss(distance, f2);
    
    difference = loss2 - loss1;
    expected_difference = 20 * log10(2);  % 约6.02 dB
    
    verifyEqual(testCase, difference, expected_difference, 'AbsTol', 0.01, ...
                '频率加倍的损耗增加不正确');
end

function testDistanceDoubling(testCase)
% testDistanceDoubling - 测试距离加倍效应
    
    % 距离加倍应导致损耗增加6 dB
    d1 = 1;
    d2 = 2;
    frequency = 900;
    
    loss1 = freeSpacePathLoss(d1, frequency);
    loss2 = freeSpacePathLoss(d2, frequency);
    
    difference = loss2 - loss1;
    expected_difference = 20 * log10(2);  % 6.02 dB
    
    verifyEqual(testCase, difference, expected_difference, 'AbsTol', 0.01, ...
                '距离加倍的损耗增加不正确');
end

function testPositiveDistance(testCase)
% testPositiveDistance - 测试距离必须为正
    
    % 负距离应该抛出错误
    verifyError(testCase, @() freeSpacePathLoss(-1, 900), ...
                'MATLAB:validators:mustBePositive', ...
                '负距离应该抛出错误');
    
    % 零距离应该抛出错误
    verifyError(testCase, @() freeSpacePathLoss(0, 900), ...
                'MATLAB:validators:mustBePositive', ...
                '零距离应该抛出错误');
end

function testPositiveFrequency(testCase)
% testPositiveFrequency - 测试频率必须为正
    
    % 负频率应该抛出错误
    verifyError(testCase, @() freeSpacePathLoss(1, -900), ...
                'MATLAB:validators:mustBePositive', ...
                '负频率应该抛出错误');
    
    % 零频率应该抛出错误
    verifyError(testCase, @() freeSpacePathLoss(1, 0), ...
                'MATLAB:validators:mustBePositive', ...
                '零频率应该抛出错误');
end

function testOutputFormat(testCase)
% testOutputFormat - 测试输出格式
    
    distances = [0.5, 1, 2, 5, 10];
    frequency = 2400;
    
    losses = freeSpacePathLoss(distances, frequency);
    
    % 验证输出为double类型
    verifyClass(testCase, losses, 'double', ...
                '输出应为double类型');
    
    % 验证输出都是有限值
    verifyTrue(testCase, all(isfinite(losses)), ...
               '输出应该都是有限值');
    
    % 验证输出都是正数
    verifyTrue(testCase, all(losses > 0), ...
               '路径损耗应为正值');
end
