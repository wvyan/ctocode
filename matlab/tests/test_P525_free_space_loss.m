% test_P525_free_space_loss.m
% ITU-R P.525 自由空间路径损耗模型的单元测试
%
% 描述：
%   本测试脚本验证 P525_free_space_loss 函数的正确性，包括：
%   1. 基本功能测试：已知输入输出的确定性测试用例
%   2. 单位转换测试：不同单位组合的测试
%   3. 边界条件测试：极端值和边界情况
%   4. 错误处理测试：无效输入的错误检测
%   5. 数组运算测试：向量和矩阵输入
%
% 运行方式：
%   在 MATLAB 命令窗口中运行此脚本，或使用：
%   >> run('test_P525_free_space_loss.m')
%
% 作者: ITU-R P.525 测试套件
% 日期: 2024

% 添加函数路径
addpath('../functions');

% 初始化测试计数器
total_tests = 0;
passed_tests = 0;
failed_tests = 0;

% 设置容差（dB）
tolerance = 0.01;

fprintf('========================================\n');
fprintf('ITU-R P.525 自由空间路径损耗测试套件\n');
fprintf('========================================\n\n');

%% 测试 1: 基本功能测试 - 标准案例
fprintf('测试 1: 基本功能测试 - 标准案例\n');
fprintf('--------------------\n');

% 测试用例 1.1: 900 MHz, 10 km
% 预期结果: L = 32.45 + 20*log10(900) + 20*log10(10) = 32.45 + 59.0849 + 20 = 111.5349 dB
total_tests = total_tests + 1;
f = 900;  % MHz
d = 10;   % km
expected = 32.45 + 20*log10(900) + 20*log10(10);
result = P525_free_space_loss(f, d);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 1.1 通过: f=%g MHz, d=%g km, L=%.4f dB\n', f, d, result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 1.1 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

% 测试用例 1.2: 2400 MHz (2.4 GHz WiFi), 100 m
% 预期结果: L = 32.45 + 20*log10(2400) + 20*log10(0.1) = 32.45 + 67.6042 - 20 = 80.0542 dB
total_tests = total_tests + 1;
f = 2400;
d = 0.1;
expected = 32.45 + 20*log10(2400) + 20*log10(0.1);
result = P525_free_space_loss(f, d);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 1.2 通过: f=%g MHz, d=%g km, L=%.4f dB\n', f, d, result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 1.2 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

% 测试用例 1.3: 12 GHz 卫星通信, 36000 km (地球同步轨道)
% 预期结果: L = 32.45 + 20*log10(12000) + 20*log10(36000)
total_tests = total_tests + 1;
f = 12000;  % 12 GHz in MHz
d = 36000;  % km
expected = 32.45 + 20*log10(12000) + 20*log10(36000);
result = P525_free_space_loss(f, d);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 1.3 通过: f=%g MHz, d=%g km, L=%.4f dB\n', f, d, result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 1.3 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

% 测试用例 1.4: 28 GHz 5G 毫米波, 100 m
% 预期结果: L = 32.45 + 20*log10(28000) + 20*log10(0.1)
total_tests = total_tests + 1;
f = 28000;  % 28 GHz in MHz
d = 0.1;    % km
expected = 32.45 + 20*log10(28000) + 20*log10(0.1);
result = P525_free_space_loss(f, d);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 1.4 通过: f=%g MHz, d=%g km, L=%.4f dB\n', f, d, result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 1.4 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

fprintf('\n');

%% 测试 2: 单位转换测试
fprintf('测试 2: 单位转换测试\n');
fprintf('--------------------\n');

% 测试用例 2.1: GHz 和 km
total_tests = total_tests + 1;
result_MHz = P525_free_space_loss(2400, 1, 'MHz', 'km');
result_GHz = P525_free_space_loss(2.4, 1, 'GHz', 'km');
if abs(result_MHz - result_GHz) < tolerance
    fprintf('  ✓ 测试 2.1 通过: GHz 转换正确 (%.4f dB)\n', result_GHz);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 2.1 失败: GHz 转换错误\n');
    failed_tests = failed_tests + 1;
end

% 测试用例 2.2: MHz 和 m
total_tests = total_tests + 1;
result_km = P525_free_space_loss(900, 1, 'MHz', 'km');
result_m = P525_free_space_loss(900, 1000, 'MHz', 'm');
if abs(result_km - result_m) < tolerance
    fprintf('  ✓ 测试 2.2 通过: 米转换正确 (%.4f dB)\n', result_m);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 2.2 失败: 米转换错误\n');
    failed_tests = failed_tests + 1;
end

% 测试用例 2.3: kHz
total_tests = total_tests + 1;
result_MHz = P525_free_space_loss(100, 10, 'MHz', 'km');
result_kHz = P525_free_space_loss(100000, 10, 'kHz', 'km');
if abs(result_MHz - result_kHz) < tolerance
    fprintf('  ✓ 测试 2.3 通过: kHz 转换正确 (%.4f dB)\n', result_kHz);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 2.3 失败: kHz 转换错误\n');
    failed_tests = failed_tests + 1;
end

% 测试用例 2.4: Hz
total_tests = total_tests + 1;
result_MHz = P525_free_space_loss(1000, 5, 'MHz', 'km');
result_Hz = P525_free_space_loss(1e9, 5, 'Hz', 'km');
if abs(result_MHz - result_Hz) < tolerance
    fprintf('  ✓ 测试 2.4 通过: Hz 转换正确 (%.4f dB)\n', result_Hz);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 2.4 失败: Hz 转换错误\n');
    failed_tests = failed_tests + 1;
end

fprintf('\n');

%% 测试 3: 数组运算测试
fprintf('测试 3: 数组运算测试\n');
fprintf('--------------------\n');

% 测试用例 3.1: 标量频率，向量距离
total_tests = total_tests + 1;
f = 1000;  % MHz
d_array = [1, 5, 10, 20];  % km
result_array = P525_free_space_loss(f, d_array);
expected_array = 32.45 + 20*log10(f) + 20*log10(d_array);
if all(abs(result_array - expected_array) < tolerance)
    fprintf('  ✓ 测试 3.1 通过: 标量频率，向量距离\n');
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 3.1 失败: 数组计算错误\n');
    failed_tests = failed_tests + 1;
end

% 测试用例 3.2: 向量频率，标量距离
total_tests = total_tests + 1;
f_array = [900, 1800, 2400];  % MHz
d = 10;  % km
result_array = P525_free_space_loss(f_array, d);
expected_array = 32.45 + 20*log10(f_array) + 20*log10(d);
if all(abs(result_array - expected_array) < tolerance)
    fprintf('  ✓ 测试 3.2 通过: 向量频率，标量距离\n');
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 3.2 失败: 数组计算错误\n');
    failed_tests = failed_tests + 1;
end

% 测试用例 3.3: 相同维度的向量
total_tests = total_tests + 1;
f_array = [900, 1800, 2400];  % MHz
d_array = [1, 5, 10];  % km
result_array = P525_free_space_loss(f_array, d_array);
expected_array = 32.45 + 20*log10(f_array) + 20*log10(d_array);
if all(abs(result_array - expected_array) < tolerance)
    fprintf('  ✓ 测试 3.3 通过: 相同维度的向量\n');
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 3.3 失败: 数组计算错误\n');
    failed_tests = failed_tests + 1;
end

% 测试用例 3.4: 矩阵运算
total_tests = total_tests + 1;
f_matrix = [900, 1800; 2400, 5000];  % MHz
d_matrix = [1, 5; 10, 20];  % km
result_matrix = P525_free_space_loss(f_matrix, d_matrix);
expected_matrix = 32.45 + 20*log10(f_matrix) + 20*log10(d_matrix);
if all(abs(result_matrix(:) - expected_matrix(:)) < tolerance)
    fprintf('  ✓ 测试 3.4 通过: 矩阵运算\n');
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 3.4 失败: 矩阵计算错误\n');
    failed_tests = failed_tests + 1;
end

fprintf('\n');

%% 测试 4: 边界条件测试
fprintf('测试 4: 边界条件测试\n');
fprintf('--------------------\n');

% 测试用例 4.1: 非常小的距离 (1 m)
total_tests = total_tests + 1;
f = 2400;  % MHz
d = 1;     % m
result = P525_free_space_loss(f, d, 'MHz', 'm');
expected = -27.55 + 20*log10(2400) + 20*log10(1);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 4.1 通过: 极小距离 (1 m), L=%.4f dB\n', result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 4.1 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

% 测试用例 4.2: 非常大的距离 (100000 km)
total_tests = total_tests + 1;
f = 1000;    % MHz
d = 100000;  % km
result = P525_free_space_loss(f, d);
expected = 32.45 + 20*log10(1000) + 20*log10(100000);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 4.2 通过: 极大距离 (100000 km), L=%.4f dB\n', result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 4.2 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

% 测试用例 4.3: 非常低的频率 (1 MHz)
total_tests = total_tests + 1;
f = 1;   % MHz
d = 10;  % km
result = P525_free_space_loss(f, d);
expected = 32.45 + 20*log10(1) + 20*log10(10);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 4.3 通过: 极低频率 (1 MHz), L=%.4f dB\n', result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 4.3 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

% 测试用例 4.4: 非常高的频率 (300 GHz)
total_tests = total_tests + 1;
f = 300000;  % 300 GHz in MHz
d = 1;       % km
result = P525_free_space_loss(f, d);
expected = 32.45 + 20*log10(300000) + 20*log10(1);
if abs(result - expected) < tolerance
    fprintf('  ✓ 测试 4.4 通过: 极高频率 (300 GHz), L=%.4f dB\n', result);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 4.4 失败: 预期 %.4f dB, 得到 %.4f dB\n', expected, result);
    failed_tests = failed_tests + 1;
end

fprintf('\n');

%% 测试 5: 错误处理测试
fprintf('测试 5: 错误处理测试\n');
fprintf('--------------------\n');

% 测试用例 5.1: 负频率
total_tests = total_tests + 1;
try
    result = P525_free_space_loss(-900, 10);
    fprintf('  ✗ 测试 5.1 失败: 应当检测到负频率错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'InvalidFrequency'))
        fprintf('  ✓ 测试 5.1 通过: 正确检测到负频率错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.1 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

% 测试用例 5.2: 零距离
total_tests = total_tests + 1;
try
    result = P525_free_space_loss(900, 0);
    fprintf('  ✗ 测试 5.2 失败: 应当检测到零距离错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'InvalidDistance'))
        fprintf('  ✓ 测试 5.2 通过: 正确检测到零距离错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.2 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

% 测试用例 5.3: 负距离
total_tests = total_tests + 1;
try
    result = P525_free_space_loss(900, -10);
    fprintf('  ✗ 测试 5.3 失败: 应当检测到负距离错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'InvalidDistance'))
        fprintf('  ✓ 测试 5.3 通过: 正确检测到负距离错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.3 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

% 测试用例 5.4: 无效的频率单位
total_tests = total_tests + 1;
try
    result = P525_free_space_loss(900, 10, 'THz', 'km');
    fprintf('  ✗ 测试 5.4 失败: 应当检测到无效频率单位错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'InvalidFreqUnit'))
        fprintf('  ✓ 测试 5.4 通过: 正确检测到无效频率单位错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.4 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

% 测试用例 5.5: 无效的距离单位
total_tests = total_tests + 1;
try
    result = P525_free_space_loss(900, 10, 'MHz', 'miles');
    fprintf('  ✗ 测试 5.5 失败: 应当检测到无效距离单位错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'InvalidDistUnit'))
        fprintf('  ✓ 测试 5.5 通过: 正确检测到无效距离单位错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.5 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

% 测试用例 5.6: 维度不匹配
total_tests = total_tests + 1;
try
    f_array = [900, 1800, 2400];
    d_array = [1, 5];
    result = P525_free_space_loss(f_array, d_array);
    fprintf('  ✗ 测试 5.6 失败: 应当检测到维度不匹配错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'DimensionMismatch'))
        fprintf('  ✓ 测试 5.6 通过: 正确检测到维度不匹配错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.6 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

% 测试用例 5.7: 参数不足
total_tests = total_tests + 1;
try
    result = P525_free_space_loss(900);
    fprintf('  ✗ 测试 5.7 失败: 应当检测到参数不足错误\n');
    failed_tests = failed_tests + 1;
catch ME
    if ~isempty(strfind(ME.identifier, 'NotEnoughInputs'))
        fprintf('  ✓ 测试 5.7 通过: 正确检测到参数不足错误\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('  ✗ 测试 5.7 失败: 错误标识符不正确\n');
        failed_tests = failed_tests + 1;
    end
end

fprintf('\n');

%% 测试 6: 物理一致性验证
fprintf('测试 6: 物理一致性验证\n');
fprintf('--------------------\n');

% 测试用例 6.1: 距离加倍，损耗增加约 6 dB
total_tests = total_tests + 1;
f = 1000;
d1 = 10;
d2 = 20;
L1 = P525_free_space_loss(f, d1);
L2 = P525_free_space_loss(f, d2);
delta_L = L2 - L1;
expected_delta = 20 * log10(2);  % 约 6.02 dB
if abs(delta_L - expected_delta) < tolerance
    fprintf('  ✓ 测试 6.1 通过: 距离加倍，损耗增加 %.4f dB (理论值 %.4f dB)\n', delta_L, expected_delta);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 6.1 失败: 预期增加 %.4f dB, 实际增加 %.4f dB\n', expected_delta, delta_L);
    failed_tests = failed_tests + 1;
end

% 测试用例 6.2: 频率加倍，损耗增加约 6 dB
total_tests = total_tests + 1;
f1 = 1000;
f2 = 2000;
d = 10;
L1 = P525_free_space_loss(f1, d);
L2 = P525_free_space_loss(f2, d);
delta_L = L2 - L1;
expected_delta = 20 * log10(2);  % 约 6.02 dB
if abs(delta_L - expected_delta) < tolerance
    fprintf('  ✓ 测试 6.2 通过: 频率加倍，损耗增加 %.4f dB (理论值 %.4f dB)\n', delta_L, expected_delta);
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 6.2 失败: 预期增加 %.4f dB, 实际增加 %.4f dB\n', expected_delta, delta_L);
    failed_tests = failed_tests + 1;
end

% 测试用例 6.3: 损耗总是正值
total_tests = total_tests + 1;
f_test = [100, 1000, 10000, 100000];  % MHz
d_test = [0.001, 0.1, 1, 10, 100];    % km
all_positive = true;
for fi = f_test
    for di = d_test
        L = P525_free_space_loss(fi, di);
        if L <= 0
            all_positive = false;
            break;
        end
    end
end
if all_positive
    fprintf('  ✓ 测试 6.3 通过: 所有测试情况下损耗均为正值\n');
    passed_tests = passed_tests + 1;
else
    fprintf('  ✗ 测试 6.3 失败: 存在非正损耗值\n');
    failed_tests = failed_tests + 1;
end

fprintf('\n');

%% 测试总结
fprintf('========================================\n');
fprintf('测试总结\n');
fprintf('========================================\n');
fprintf('总测试数: %d\n', total_tests);
fprintf('通过测试: %d\n', passed_tests);
fprintf('失败测试: %d\n', failed_tests);
fprintf('通过率: %.1f%%\n', 100 * passed_tests / total_tests);
fprintf('========================================\n');

if failed_tests == 0
    fprintf('\n✓ 所有测试通过！\n\n');
else
    fprintf('\n✗ 存在 %d 个失败的测试，请检查实现。\n\n', failed_tests);
end
