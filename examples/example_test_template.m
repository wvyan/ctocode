function tests = test_exampleFunction()
% test_exampleFunction - exampleFunction 的单元测试模板
%
% 详细说明：
%   这是一个测试文件模板，演示如何为 MATLAB 函数编写单元测试。
%   使用 MATLAB 的函数测试框架（functiontests）。
%
% 运行测试：
%   runtests('test_exampleFunction')
%
% 另见：
%   exampleFunction, functiontests
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    tests = functiontests(localfunctions);
end

%% 测试初始化和清理函数

function setupOnce(testCase)
% setupOnce - 在所有测试开始前执行一次
%
% 用于准备测试环境，例如：
% - 添加必要的路径
% - 加载测试数据
% - 初始化全局变量

    % 添加函数路径（如果需要）
    % addpath('../matlab/functions');
    
    % 可以在 testCase.TestData 中存储共享数据
    testCase.TestData.tolerance = 1e-10;
    
    fprintf('测试环境初始化完成\n');
end

function teardownOnce(testCase)
% teardownOnce - 在所有测试结束后执行一次
%
% 用于清理测试环境

    fprintf('测试环境清理完成\n');
end

function setup(testCase)
% setup - 在每个测试前执行
%
% 用于准备每个测试所需的数据

    % 生成测试数据
    rng(42);  % 设置随机种子以确保可重复性
    testCase.TestData.sampleData = randn(100, 1);
end

function teardown(testCase)
% teardown - 在每个测试后执行
%
% 用于清理每个测试产生的临时数据

    % 清理临时变量
    if isfield(testCase.TestData, 'tempFile')
        if exist(testCase.TestData.tempFile, 'file')
            delete(testCase.TestData.tempFile);
        end
    end
end

%% 基本功能测试

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能
%
% 验证函数在标准输入下能正常工作

    % 准备测试数据
    input1 = testCase.TestData.sampleData;
    input2 = 1.0;
    
    % 执行函数
    output1 = exampleFunction(input1, input2);
    
    % 验证输出维度正确
    verifySize(testCase, output1, size(input1), ...
               '输出数据维度应与输入相同');
    
    % 验证输出是数值类型
    verifyClass(testCase, output1, 'double', ...
                '输出应为 double 类型');
    
    % 验证没有 NaN 或 Inf
    verifyFalse(testCase, any(isnan(output1)), ...
                '输出不应包含 NaN 值');
    verifyFalse(testCase, any(isinf(output1)), ...
                '输出不应包含 Inf 值');
end

function testWithStatistics(testCase)
% testWithStatistics - 测试统计输出功能
%
% 验证函数能正确返回统计信息

    % 准备测试数据
    input1 = testCase.TestData.sampleData;
    input2 = 1.0;
    
    % 执行函数并获取统计信息
    [output1, stats] = exampleFunction(input1, input2);
    
    % 验证统计结构体包含必要的字段
    verifyTrue(testCase, isfield(stats, 'mean'), ...
               '统计结构体应包含 mean 字段');
    verifyTrue(testCase, isfield(stats, 'std'), ...
               '统计结构体应包含 std 字段');
    verifyTrue(testCase, isfield(stats, 'min'), ...
               '统计结构体应包含 min 字段');
    verifyTrue(testCase, isfield(stats, 'max'), ...
               '统计结构体应包含 max 字段');
    
    % 验证统计值的合理性
    verifyGreaterThanOrEqual(testCase, stats.max, stats.min, ...
                             '最大值应大于或等于最小值');
    verifyGreaterThanOrEqual(testCase, stats.std, 0, ...
                             '标准差应为非负值');
end

%% 参数验证测试

function testPositiveThreshold(testCase)
% testPositiveThreshold - 测试阈值参数验证
%
% 验证函数能正确拒绝非正数阈值

    % 准备测试数据
    input1 = testCase.TestData.sampleData;
    
    % 验证负数阈值会抛出错误
    verifyError(testCase, ...
                @() exampleFunction(input1, -1.0), ...
                'MATLAB:validators:mustBePositive', ...
                '负数阈值应该抛出错误');
    
    % 验证零阈值会抛出错误
    verifyError(testCase, ...
                @() exampleFunction(input1, 0), ...
                'MATLAB:validators:mustBePositive', ...
                '零阈值应该抛出错误');
end

function testInvalidMethod(testCase)
% testInvalidMethod - 测试无效方法参数
%
% 验证函数能正确拒绝无效的方法参数

    % 准备测试数据
    input1 = testCase.TestData.sampleData;
    input2 = 1.0;
    
    % 验证无效方法会抛出错误
    verifyError(testCase, ...
                @() exampleFunction(input1, input2, 'method', 'invalid'), ...
                'MATLAB:validators:mustBeMember', ...
                '无效方法应该抛出错误');
end

%% 不同选项测试

function testMeanMethod(testCase)
% testMeanMethod - 测试均值方法

    input1 = testCase.TestData.sampleData;
    input2 = 1.0;
    
    output = exampleFunction(input1, input2, 'method', 'mean');
    
    verifySize(testCase, output, size(input1), ...
               '使用 mean 方法时输出维度应正确');
end

function testMedianMethod(testCase)
% testMedianMethod - 测试中位数方法

    input1 = testCase.TestData.sampleData;
    input2 = 1.0;
    
    output = exampleFunction(input1, input2, 'method', 'median');
    
    verifySize(testCase, output, size(input1), ...
               '使用 median 方法时输出维度应正确');
end

function testNormalization(testCase)
% testNormalization - 测试归一化功能

    input1 = testCase.TestData.sampleData;
    input2 = 1.0;
    
    output = exampleFunction(input1, input2, 'normalize', true);
    
    % 验证归一化后的数据在 [0, 1] 范围内
    verifyGreaterThanOrEqual(testCase, min(output(:)), 0, ...
                             '归一化后最小值应 >= 0');
    verifyLessThanOrEqual(testCase, max(output(:)), 1, ...
                          '归一化后最大值应 <= 1');
end

%% 边界情况测试

function testEmptyInput(testCase)
% testEmptyInput - 测试空输入

    input1 = [];
    input2 = 1.0;
    
    % 空输入应该返回空输出
    output = exampleFunction(input1, input2);
    
    verifyEmpty(testCase, output, ...
                '空输入应返回空输出');
end

function testSingleValue(testCase)
% testSingleValue - 测试单个值输入

    input1 = 5.0;
    input2 = 1.0;
    
    output = exampleFunction(input1, input2);
    
    verifyEqual(testCase, numel(output), 1, ...
                '单值输入应返回单值输出');
end

function testMatrixInput(testCase)
% testMatrixInput - 测试矩阵输入

    input1 = randn(10, 5);
    input2 = 1.0;
    
    output = exampleFunction(input1, input2);
    
    verifySize(testCase, output, size(input1), ...
               '矩阵输入的输出维度应正确');
end

function testNaNHandling(testCase)
% testNaNHandling - 测试 NaN 值处理

    input1 = [1, 2, NaN, 4, 5];
    input2 = 1.0;
    
    % 函数应该发出警告但继续执行
    verifyWarning(testCase, ...
                  @() exampleFunction(input1, input2), ...
                  'MATLAB:exampleFunction:NaNDetected', ...
                  '包含 NaN 的输入应该发出警告');
end

%% 性能测试

function testPerformance(testCase)
% testPerformance - 测试函数性能
%
% 验证函数在大数据集上的性能

    % 生成大数据集
    largeData = randn(10000, 100);
    input2 = 1.0;
    
    % 计时
    tic;
    output = exampleFunction(largeData, input2);
    elapsedTime = toc;
    
    % 验证在合理时间内完成（例如 1 秒）
    verifyLessThan(testCase, elapsedTime, 1.0, ...
                   '大数据集处理应在 1 秒内完成');
    
    % 验证输出正确
    verifySize(testCase, output, size(largeData), ...
               '大数据集输出维度应正确');
end

%% 数值精度测试

function testNumericalAccuracy(testCase)
% testNumericalAccuracy - 测试数值精度
%
% 验证函数的数值计算精度

    % 创建已知结果的测试数据
    input1 = [1, 2, 3, 4, 5];
    input2 = 0.5;
    
    % 执行函数
    output = exampleFunction(input1, input2, 'method', 'mean');
    
    % 均值应该是 3
    centerValue = 3;
    
    % 验证结果在预期范围内
    expectedOutput = input1;
    % 超出阈值的值会被调整
    expectedOutput(input1 > centerValue + input2) = centerValue + input2;
    expectedOutput(input1 < centerValue - input2) = centerValue - input2;
    
    verifyEqual(testCase, output, expectedOutput, ...
                'AbsTol', testCase.TestData.tolerance, ...
                '数值计算结果应该准确');
end
