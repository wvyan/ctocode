# 测试目录 / Tests Directory

本目录包含电波传播模型项目的所有测试文件。

This directory contains all test files for the radio wave propagation models project.

## 测试文件列表 / Test Files

### 单元测试 / Unit Tests

1. **test_freeSpacePathLoss.m** - 自由空间路径损耗模型测试
   - 测试基本计算功能
   - 测试单位转换
   - 测试边界条件和参数验证

### 集成测试 / Integration Tests

1. **test_all_models.m** - 所有模型的集成测试脚本
   - 测试所有5个电波传播模型
   - 测试工具函数
   - 提供快速验证功能

## 运行测试 / Running Tests

### 方法1：运行所有单元测试

```matlab
% 在MATLAB命令窗口中运行
cd matlab/tests
runtests

% 或者从项目根目录运行
runtests('matlab/tests')
```

### 方法2：运行集成测试脚本

```matlab
% 从项目根目录运行
cd matlab/tests
test_all_models
```

### 方法3：运行特定测试文件

```matlab
% 运行单个测试文件
runtests('test_freeSpacePathLoss')
```

## 测试覆盖率 / Test Coverage

要生成测试覆盖率报告：

```matlab
import matlab.unittest.TestRunner
import matlab.unittest.plugins.CodeCoveragePlugin

% 创建测试套件
suite = testsuite('matlab/tests');

% 创建运行器并添加覆盖率插件
runner = TestRunner.withTextOutput;
runner.addPlugin(CodeCoveragePlugin.forFolder('matlab/functions'));

% 运行测试
results = runner.run(suite);
```

## 添加新测试 / Adding New Tests

### 测试文件命名规范

- 单元测试文件应以 `test_` 开头
- 文件名应与被测试的函数名对应
- 示例：`test_functionName.m`

### 测试函数模板

```matlab
function tests = test_myFunction()
% test_myFunction - myFunction 函数的单元测试

    tests = functiontests(localfunctions);
end

function testBasicFunctionality(testCase)
% testBasicFunctionality - 测试基本功能

    % 准备测试数据
    input = ...;
    expected = ...;
    
    % 执行测试
    actual = myFunction(input);
    
    % 验证结果
    verifyEqual(testCase, actual, expected, ...
                '功能测试失败');
end

function testErrorHandling(testCase)
% testErrorHandling - 测试错误处理

    % 验证无效输入抛出错误
    verifyError(testCase, @() myFunction(invalidInput), ...
                'ExpectedErrorID', ...
                '应该抛出特定错误');
end
```

## 测试要求 / Testing Requirements

### 每个函数应该测试：

1. **基本功能** - 正常输入下的正确输出
2. **边界条件** - 边界值和极端情况
3. **参数验证** - 无效输入的错误处理
4. **输出格式** - 输出的类型和大小
5. **数值精度** - 计算结果的精确性

### 测试最佳实践：

- 使用描述性的测试函数名称
- 每个测试函数专注于单一功能点
- 提供清晰的测试失败消息
- 使用适当的容差（tolerance）进行数值比较
- 测试典型场景和边界情况

## 持续集成 / Continuous Integration

测试应该在以下情况下运行：

- 提交代码前
- Pull Request 创建时
- 合并到主分支前
- 定期的自动化构建中

## 测试结果解读 / Interpreting Test Results

### 成功标志

```
通过 1/1 测试
```

### 失败标志

```
失败 1/1 测试
```

查看详细错误信息以了解失败原因。

## 故障排除 / Troubleshooting

### 问题：找不到被测试的函数

**解决方案：** 确保已将项目路径添加到MATLAB路径

```matlab
addpath(genpath('matlab'));
savepath;
```

### 问题：测试超时

**解决方案：** 检查是否有无限循环或性能问题

### 问题：数值比较失败

**解决方案：** 使用适当的绝对或相对容差

```matlab
verifyEqual(testCase, actual, expected, 'AbsTol', 1e-10);
verifyEqual(testCase, actual, expected, 'RelTol', 1e-6);
```

## 参考资料 / References

- [MATLAB单元测试框架文档](https://www.mathworks.com/help/matlab/matlab-unit-test-framework.html)
- [编写单元测试的最佳实践](https://www.mathworks.com/help/matlab/matlab_prog/write-simple-test-case-using-functions.html)

---

**维护者：** 项目团队  
**最后更新：** 2024年
