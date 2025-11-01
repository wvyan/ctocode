function tests = test_P838_rain_attenuation()
% test_P838_rain_attenuation - P838_rain_attenuation 函数的单元测试
%
% 详细说明：
%   本测试文件验证ITU-R P.838降雨衰减模型的MATLAB实现。
%   测试内容包括：
%   - 基本功能验证
%   - 参数验证
%   - 不同极化方式的计算
%   - 与ITU-R文档中的参考值对比
%   - 边界条件测试
%
% 运行测试：
%   runtests('test_P838_rain_attenuation')
%
% 另见：
%   P838_rain_attenuation
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    tests = functiontests(localfunctions);
end

%% 测试初始化和清理函数

function setupOnce(testCase)
% setupOnce - 在所有测试开始前执行一次

    % 设置数值容差
    testCase.TestData.tolerance = 1e-3;  % 0.1% 的相对误差
    testCase.TestData.absTolerance = 1e-6;  % 绝对误差容差
    
    fprintf('ITU-R P.838 降雨衰减模型测试开始\n');
end

function teardownOnce(testCase)
% teardownOnce - 在所有测试结束后执行一次

    fprintf('ITU-R P.838 降雨衰减模型测试完成\n');
end

%% 基本功能测试

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能

    % 测试标准参数输入
    frequency = 12;  % GHz
    polarization = 'H';
    rain_rate = 50;  % mm/h
    path_length = 10;  % km
    
    % 执行函数
    [gamma_R, A, k, alpha] = P838_rain_attenuation(frequency, polarization, rain_rate, path_length);
    
    % 验证输出是标量
    verifySize(testCase, gamma_R, [1, 1], '特定衰减应为标量');
    verifySize(testCase, A, [1, 1], '总衰减应为标量');
    verifySize(testCase, k, [1, 1], '系数k应为标量');
    verifySize(testCase, alpha, [1, 1], '系数alpha应为标量');
    
    % 验证输出是正数
    verifyGreaterThan(testCase, gamma_R, 0, '特定衰减应为正数');
    verifyGreaterThan(testCase, A, 0, '总衰减应为正数');
    verifyGreaterThan(testCase, k, 0, '系数k应为正数');
    verifyGreaterThan(testCase, alpha, 0, '系数alpha应为正数');
    
    % 验证总衰减等于特定衰减乘以路径长度
    verifyEqual(testCase, A, gamma_R * path_length, ...
                'AbsTol', testCase.TestData.absTolerance, ...
                '总衰减应等于特定衰减乘以路径长度');
end

function testZeroRainRate(testCase)
% testZeroRainRate - 测试零降雨率

    % 降雨率为零时，衰减应该为零
    gamma_R = P838_rain_attenuation(12, 'H', 0, 10);
    
    verifyEqual(testCase, gamma_R, 0, ...
                'AbsTol', testCase.TestData.absTolerance, ...
                '零降雨率应产生零衰减');
end

function testMultipleOutputs(testCase)
% testMultipleOutputs - 测试不同数量的输出参数

    % 测试1个输出
    gamma_R1 = P838_rain_attenuation(12, 'H', 50, 10);
    verifySize(testCase, gamma_R1, [1, 1]);
    
    % 测试2个输出
    [gamma_R2, A2] = P838_rain_attenuation(12, 'H', 50, 10);
    verifyEqual(testCase, gamma_R1, gamma_R2);
    verifySize(testCase, A2, [1, 1]);
    
    % 测试4个输出
    [gamma_R3, A3, k3, alpha3] = P838_rain_attenuation(12, 'H', 50, 10);
    verifyEqual(testCase, gamma_R1, gamma_R3);
    verifySize(testCase, k3, [1, 1]);
    verifySize(testCase, alpha3, [1, 1]);
end

%% 极化方式测试

function testHorizontalPolarization(testCase)
% testHorizontalPolarization - 测试水平极化

    % 使用'H'和'h'应该得到相同结果
    gamma_H1 = P838_rain_attenuation(12, 'H', 50, 1);
    gamma_H2 = P838_rain_attenuation(12, 'h', 50, 1);
    
    verifyEqual(testCase, gamma_H1, gamma_H2, ...
                '大小写H应产生相同结果');
    
    % 使用角度0度应该得到相同结果
    gamma_H3 = P838_rain_attenuation(12, 0, 50, 1);
    
    verifyEqual(testCase, gamma_H1, gamma_H3, ...
                'RelTol', testCase.TestData.tolerance, ...
                '水平极化和0度应产生相似结果');
end

function testVerticalPolarization(testCase)
% testVerticalPolarization - 测试垂直极化

    % 使用'V'和'v'应该得到相同结果
    gamma_V1 = P838_rain_attenuation(12, 'V', 50, 1);
    gamma_V2 = P838_rain_attenuation(12, 'v', 50, 1);
    
    verifyEqual(testCase, gamma_V1, gamma_V2, ...
                '大小写V应产生相同结果');
    
    % 使用角度90度应该得到相同结果
    gamma_V3 = P838_rain_attenuation(12, 90, 50, 1);
    
    verifyEqual(testCase, gamma_V1, gamma_V3, ...
                'RelTol', testCase.TestData.tolerance, ...
                '垂直极化和90度应产生相似结果');
end

function testCircularPolarization(testCase)
% testCircularPolarization - 测试圆极化

    % 使用'C'和'c'应该得到相同结果
    gamma_C1 = P838_rain_attenuation(12, 'C', 50, 1);
    gamma_C2 = P838_rain_attenuation(12, 'c', 50, 1);
    
    verifyEqual(testCase, gamma_C1, gamma_C2, ...
                '大小写C应产生相同结果');
    
    % 使用角度45度应该得到相同结果
    gamma_C3 = P838_rain_attenuation(12, 45, 50, 1);
    
    verifyEqual(testCase, gamma_C1, gamma_C3, ...
                'RelTol', testCase.TestData.tolerance, ...
                '圆极化和45度应产生相似结果');
    
    % 圆极化的衰减应该在水平和垂直极化之间
    gamma_H = P838_rain_attenuation(12, 'H', 50, 1);
    gamma_V = P838_rain_attenuation(12, 'V', 50, 1);
    
    min_gamma = min(gamma_H, gamma_V);
    max_gamma = max(gamma_H, gamma_V);
    
    verifyGreaterThanOrEqual(testCase, gamma_C1, min_gamma * 0.95, ...
                             '圆极化衰减应接近水平和垂直极化的范围');
    verifyLessThanOrEqual(testCase, gamma_C1, max_gamma * 1.05, ...
                          '圆极化衰减应接近水平和垂直极化的范围');
end

function testPolarizationAngle(testCase)
% testPolarizationAngle - 测试任意极化角度

    % 测试不同的极化角度
    angles = [0, 30, 45, 60, 90];
    gammas = zeros(size(angles));
    
    for i = 1:length(angles)
        gammas(i) = P838_rain_attenuation(20, angles(i), 25, 1);
    end
    
    % 验证所有衰减值都是正数
    verifyTrue(testCase, all(gammas > 0), ...
               '所有极化角度应产生正衰减');
    
    % 验证衰减随极化角度单调变化（在某些频率下）
    % 注意：不是所有频率都满足单调性，这里只是基本检查
    verifyTrue(testCase, all(diff(gammas) ~= 0), ...
               '不同极化角度应产生不同的衰减');
end

%% ITU-R参考值验证测试

function testITU_R_ReferenceValues_12GHz(testCase)
% testITU_R_ReferenceValues_12GHz - 验证12 GHz的参考值
%
% 使用ITU-R P.838建议书中或相关文献中的参考值进行验证

    % 12 GHz, 水平极化, 25 mm/h
    % 根据ITU-R P.838-3，大约的k和alpha值：
    % k_H ≈ 0.0188, alpha_H ≈ 1.217
    % gamma_R ≈ 0.0188 * 25^1.217 ≈ 0.84 dB/km
    
    [gamma_R, ~, k, alpha] = P838_rain_attenuation(12, 'H', 25, 1);
    
    % 验证k值在合理范围内
    verifyGreaterThan(testCase, k, 0.01, 'k值应在合理范围内');
    verifyLessThan(testCase, k, 0.1, 'k值应在合理范围内');
    
    % 验证alpha值在合理范围内
    verifyGreaterThan(testCase, alpha, 0.8, 'alpha值应在合理范围内');
    verifyLessThan(testCase, alpha, 1.5, 'alpha值应在合理范围内');
    
    % 验证特定衰减在合理范围内（允许较大的容差）
    verifyGreaterThan(testCase, gamma_R, 0.5, '特定衰减应在合理范围内');
    verifyLessThan(testCase, gamma_R, 2.0, '特定衰减应在合理范围内');
end

function testITU_R_ReferenceValues_20GHz(testCase)
% testITU_R_ReferenceValues_20GHz - 验证20 GHz的参考值

    % 20 GHz, 垂直极化, 50 mm/h
    % 根据ITU-R P.838-3，大约的k和alpha值：
    % k_V ≈ 0.0751, alpha_V ≈ 1.099
    
    [gamma_R, ~, k, alpha] = P838_rain_attenuation(20, 'V', 50, 1);
    
    % 验证k值在合理范围内
    verifyGreaterThan(testCase, k, 0.05, 'k值应在合理范围内');
    verifyLessThan(testCase, k, 0.2, 'k值应在合理范围内');
    
    % 验证alpha值在合理范围内
    verifyGreaterThan(testCase, alpha, 0.8, 'alpha值应在合理范围内');
    verifyLessThan(testCase, alpha, 1.5, 'alpha值应在合理范围内');
    
    % 验证特定衰减在合理范围内
    verifyGreaterThan(testCase, gamma_R, 3.0, '特定衰减应在合理范围内');
    verifyLessThan(testCase, gamma_R, 10.0, '特定衰减应在合理范围内');
end

function testFrequencyDependence(testCase)
% testFrequencyDependence - 测试频率依赖性

    % 衰减应随频率增加而增加（在大多数情况下）
    frequencies = [10, 20, 30, 40];
    gammas = zeros(size(frequencies));
    
    for i = 1:length(frequencies)
        gammas(i) = P838_rain_attenuation(frequencies(i), 'H', 25, 1);
    end
    
    % 验证高频衰减大于低频
    verifyGreaterThan(testCase, gammas(4), gammas(1), ...
                      '40 GHz衰减应大于10 GHz');
end

function testRainRateDependence(testCase)
% testRainRateDependence - 测试降雨率依赖性

    % 衰减应随降雨率增加而增加
    rain_rates = [10, 25, 50, 100];
    gammas = zeros(size(rain_rates));
    
    for i = 1:length(rain_rates)
        gammas(i) = P838_rain_attenuation(12, 'H', rain_rates(i), 1);
    end
    
    % 验证单调递增
    verifyTrue(testCase, all(diff(gammas) > 0), ...
               '衰减应随降雨率单调递增');
    
    % 验证是非线性关系（指数α不等于1）
    % 如果是线性，gamma(50)/gamma(25) 应该等于 2
    ratio = gammas(3) / gammas(2);  % 50/25
    verifyNotEqual(testCase, ratio, 2, ...
                   'RelTol', 0.1, ...
                   '衰减与降雨率应该是非线性关系');
end

%% 数组输入测试

function testArrayInputs_Frequency(testCase)
% testArrayInputs_Frequency - 测试频率数组输入

    % 测试频率数组
    frequencies = [10, 15, 20, 25];
    gamma_R = P838_rain_attenuation(frequencies, 'H', 25, 1);
    
    % 验证输出维度
    verifySize(testCase, gamma_R, size(frequencies), ...
               '输出维度应与频率数组相同');
    
    % 验证所有值都是正数
    verifyTrue(testCase, all(gamma_R > 0), ...
               '所有衰减值应为正数');
    
    % 验证与单独计算的结果一致
    gamma_R_individual = zeros(size(frequencies));
    for i = 1:length(frequencies)
        gamma_R_individual(i) = P838_rain_attenuation(frequencies(i), 'H', 25, 1);
    end
    
    verifyEqual(testCase, gamma_R, gamma_R_individual, ...
                'RelTol', testCase.TestData.tolerance, ...
                '数组输入应与单独计算结果一致');
end

function testArrayInputs_RainRate(testCase)
% testArrayInputs_RainRate - 测试降雨率数组输入

    % 测试降雨率数组
    rain_rates = [10, 25, 50, 100];
    gamma_R = P838_rain_attenuation(12, 'H', rain_rates, 1);
    
    % 验证输出维度
    verifySize(testCase, gamma_R, size(rain_rates), ...
               '输出维度应与降雨率数组相同');
    
    % 验证单调递增
    verifyTrue(testCase, all(diff(gamma_R) > 0), ...
               '衰减应随降雨率数组单调递增');
end

function testMatrixInputs(testCase)
% testMatrixInputs - 测试矩阵输入

    % 创建频率和降雨率的网格
    frequencies = [10; 20; 30];
    rain_rates = [10, 25, 50];
    
    % 使用meshgrid创建矩阵
    [F, R] = meshgrid(rain_rates, frequencies);
    
    % 计算衰减矩阵
    gamma_R = P838_rain_attenuation(F, 'H', R, 1);
    
    % 验证输出维度
    verifySize(testCase, gamma_R, size(F), ...
               '输出维度应与输入矩阵相同');
    
    % 验证所有值都是正数
    verifyTrue(testCase, all(gamma_R(:) > 0), ...
               '所有衰减值应为正数');
end

%% 参数验证测试

function testInvalidFrequency_TooLow(testCase)
% testInvalidFrequency_TooLow - 测试频率过低

    % 频率低于1 GHz应该抛出错误
    verifyError(testCase, ...
                @() P838_rain_attenuation(0.5, 'H', 25, 10), ...
                '', ...
                '低于1 GHz的频率应该抛出错误');
end

function testInvalidFrequency_TooHigh(testCase)
% testInvalidFrequency_TooHigh - 测试频率过高

    % 频率高于1000 GHz应该抛出错误
    verifyError(testCase, ...
                @() P838_rain_attenuation(1500, 'H', 25, 10), ...
                '', ...
                '高于1000 GHz的频率应该抛出错误');
end

function testInvalidPolarization(testCase)
% testInvalidPolarization - 测试无效极化参数

    % 无效的字符串极化应该抛出错误
    verifyError(testCase, ...
                @() P838_rain_attenuation(12, 'X', 25, 10), ...
                'P838:InvalidPolarization', ...
                '无效极化字符串应该抛出错误');
    
    % 超出范围的角度应该抛出错误
    verifyError(testCase, ...
                @() P838_rain_attenuation(12, -10, 25, 10), ...
                'P838:InvalidPolarization', ...
                '负角度应该抛出错误');
    
    verifyError(testCase, ...
                @() P838_rain_attenuation(12, 100, 25, 10), ...
                'P838:InvalidPolarization', ...
                '超过90度的角度应该抛出错误');
end

function testNegativeRainRate(testCase)
% testNegativeRainRate - 测试负降雨率

    % 负降雨率应该抛出错误
    verifyError(testCase, ...
                @() P838_rain_attenuation(12, 'H', -10, 10), ...
                '', ...
                '负降雨率应该抛出错误');
end

function testInvalidPathLength(testCase)
% testInvalidPathLength - 测试无效路径长度

    % 零或负路径长度应该抛出错误
    verifyError(testCase, ...
                @() P838_rain_attenuation(12, 'H', 25, 0), ...
                '', ...
                '零路径长度应该抛出错误');
    
    verifyError(testCase, ...
                @() P838_rain_attenuation(12, 'H', 25, -5), ...
                '', ...
                '负路径长度应该抛出错误');
end

%% 边界条件测试

function testLowFrequency(testCase)
% testLowFrequency - 测试最低频率

    % 测试1 GHz（下限）
    gamma_R = P838_rain_attenuation(1, 'H', 25, 1);
    
    verifyGreaterThan(testCase, gamma_R, 0, ...
                      '1 GHz应产生正衰减');
end

function testHighFrequency(testCase)
% testHighFrequency - 测试最高频率

    % 测试1000 GHz（上限）
    gamma_R = P838_rain_attenuation(1000, 'H', 25, 1);
    
    verifyGreaterThan(testCase, gamma_R, 0, ...
                      '1000 GHz应产生正衰减');
end

function testHighRainRate(testCase)
% testHighRainRate - 测试高降雨率

    % 测试非常高的降雨率
    gamma_R = P838_rain_attenuation(12, 'H', 200, 1);
    
    verifyGreaterThan(testCase, gamma_R, 0, ...
                      '高降雨率应产生正衰减');
    
    % 验证结果是有限的
    verifyTrue(testCase, isfinite(gamma_R), ...
               '高降雨率的结果应该是有限值');
end

%% 可选参数测试

function testOptionalTiltAngle(testCase)
% testOptionalTiltAngle - 测试可选的倾斜角参数

    % 使用tilt_angle参数应该覆盖极化字符串
    gamma_R1 = P838_rain_attenuation(12, 'H', 25, 1, 'tilt_angle', 30);
    gamma_R2 = P838_rain_attenuation(12, 30, 25, 1);
    
    verifyEqual(testCase, gamma_R1, gamma_R2, ...
                'RelTol', testCase.TestData.tolerance, ...
                'tilt_angle参数应该正确工作');
end

function testOptionalPathElevation(testCase)
% testOptionalPathElevation - 测试可选的路径仰角参数

    % 路径仰角应该影响倾斜极化的结果
    gamma_R1 = P838_rain_attenuation(12, 45, 25, 1, 'path_elevation', 0);
    gamma_R2 = P838_rain_attenuation(12, 45, 25, 1, 'path_elevation', 30);
    
    % 不同路径仰角应该产生不同结果
    verifyNotEqual(testCase, gamma_R1, gamma_R2, ...
                   'RelTol', 0.01, ...
                   '不同路径仰角应该影响结果');
end

%% 数值稳定性测试

function testNumericalStability(testCase)
% testNumericalStability - 测试数值稳定性

    % 测试极小降雨率
    gamma_R_small = P838_rain_attenuation(12, 'H', 0.01, 1);
    verifyTrue(testCase, isfinite(gamma_R_small) && gamma_R_small >= 0, ...
               '极小降雨率应产生稳定结果');
    
    % 测试极大降雨率
    gamma_R_large = P838_rain_attenuation(12, 'H', 500, 1);
    verifyTrue(testCase, isfinite(gamma_R_large) && gamma_R_large > 0, ...
               '极大降雨率应产生稳定结果');
    
    % 测试所有结果都是有限的
    frequencies = logspace(0, 3, 20);  % 1到1000 GHz
    rain_rates = logspace(-1, 2, 20);  % 0.1到100 mm/h
    
    for i = 1:length(frequencies)
        for j = 1:length(rain_rates)
            gamma_R = P838_rain_attenuation(frequencies(i), 'H', rain_rates(j), 1);
            verifyTrue(testCase, isfinite(gamma_R), ...
                       sprintf('f=%.2f GHz, R=%.2f mm/h 应产生有限结果', ...
                               frequencies(i), rain_rates(j)));
        end
    end
end
