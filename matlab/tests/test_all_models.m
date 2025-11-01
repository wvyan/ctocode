% test_all_models - 运行所有模型的集成测试
%
% 详细说明：
%   本脚本运行所有电波传播模型的基本测试，
%   验证各模型在典型参数下能够正常工作。
%
% 使用方法：
%   直接运行此脚本：test_all_models
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

clear; clc;

fprintf('==============================================\n');
fprintf('电波传播模型集成测试\n');
fprintf('==============================================\n\n');

testsPassed = 0;
testsFailed = 0;
errorMessages = {};

%% 测试1：自由空间模型

fprintf('测试 1/7: 自由空间模型...');
try
    loss = freeSpacePathLoss(1, 900);
    assert(isfinite(loss) && loss > 0, '结果无效');
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('自由空间模型: %s', ME.message);
end

%% 测试2：双射线模型

fprintf('测试 2/7: 双射线模型...');
try
    loss = twoRayModel(1, 900, 30, 1.5);
    assert(isfinite(loss) && loss > 0, '结果无效');
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('双射线模型: %s', ME.message);
end

%% 测试3：Okumura-Hata模型（城市）

fprintf('测试 3/7: Okumura-Hata模型（城市）...');
try
    loss = okumuraHataModel(5, 900, 30, 1.5, 'urban');
    assert(isfinite(loss) && loss > 0, '结果无效');
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('Okumura-Hata（城市）: %s', ME.message);
end

%% 测试4：Okumura-Hata模型（郊区）

fprintf('测试 4/7: Okumura-Hata模型（郊区）...');
try
    loss = okumuraHataModel(5, 900, 30, 1.5, 'suburban');
    assert(isfinite(loss) && loss > 0, '结果无效');
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('Okumura-Hata（郊区）: %s', ME.message);
end

%% 测试5：COST 231-Hata模型

fprintf('测试 5/7: COST 231-Hata模型...');
try
    loss = cost231HataModel(5, 1800, 30, 1.5, 'urban');
    assert(isfinite(loss) && loss > 0, '结果无效');
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('COST 231-Hata: %s', ME.message);
end

%% 测试6：Log-Distance模型

fprintf('测试 6/7: Log-Distance模型...');
try
    loss = logDistanceModel(100, 3.0, 1, 40);
    assert(isfinite(loss) && loss > 0, '结果无效');
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('Log-Distance: %s', ME.message);
end

%% 测试7：工具函数

fprintf('测试 7/7: 工具函数（功率转换）...');
try
    % 测试 dBm 到 Watt 转换
    p_watt = dBmToWatt(30);
    assert(abs(p_watt - 1) < 0.001, 'dBm到Watt转换错误');
    
    % 测试 Watt 到 dBm 转换
    p_dbm = wattTodBm(1);
    assert(abs(p_dbm - 30) < 0.001, 'Watt到dBm转换错误');
    
    % 测试接收功率计算
    rxPower = calculateReceivedPower(30, 100);
    assert(isfinite(rxPower), '接收功率计算错误');
    
    fprintf(' 通过 ✓\n');
    testsPassed = testsPassed + 1;
catch ME
    fprintf(' 失败 ✗\n');
    testsFailed = testsFailed + 1;
    errorMessages{end+1} = sprintf('工具函数: %s', ME.message);
end

%% 测试总结

fprintf('\n==============================================\n');
fprintf('测试总结\n');
fprintf('==============================================\n');
fprintf('通过：%d/%d\n', testsPassed, testsPassed + testsFailed);
fprintf('失败：%d/%d\n', testsFailed, testsPassed + testsFailed);

if testsFailed > 0
    fprintf('\n失败详情：\n');
    for i = 1:length(errorMessages)
        fprintf('  %d. %s\n', i, errorMessages{i});
    end
    fprintf('\n');
    error('部分测试失败，请检查上述错误信息');
else
    fprintf('\n所有测试通过！✓\n');
end

fprintf('==============================================\n');
