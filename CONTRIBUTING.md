# 贡献指南 / Contributing Guide

[中文](#中文) | [English](#english)

---

## 中文

### 欢迎贡献

感谢你对本项目的关注！我们欢迎任何形式的贡献，包括但不限于：

- 提交 Bug 报告
- 提出新功能建议
- 改进文档
- 提交代码补丁
- 添加测试用例

### MATLAB 编码规范

#### 1. 文件命名规范

- **函数文件**：使用小驼峰命名法（camelCase）
  - 示例：`calculateMean.m`, `plotResults.m`
- **类文件**：使用大驼峰命名法（PascalCase）
  - 示例：`DataProcessor.m`, `ResultAnalyzer.m`
- **脚本文件**：使用下划线分隔的小写字母
  - 示例：`run_analysis.m`, `batch_process.m`
- **测试文件**：以 `test_` 开头
  - 示例：`test_calculateMean.m`, `test_DataProcessor.m`

#### 2. 函数头部文档格式

所有函数必须包含完整的中文头部文档，格式如下：

```matlab
function [output1, output2] = functionName(input1, input2, options)
% functionName - 函数功能的简短描述（一行）
%
% 详细说明：
%   这里提供函数的详细说明，包括算法原理、使用场景等。
%   可以分多行描述。
%
% 语法：
%   output1 = functionName(input1, input2)
%   [output1, output2] = functionName(input1, input2, options)
%
% 输入参数：
%   input1  - [数据类型] 参数说明
%   input2  - [数据类型] 参数说明
%   options - [struct, 可选] 选项结构体，包含以下字段：
%             .field1: [类型] 字段说明（默认值：xxx）
%             .field2: [类型] 字段说明（默认值：xxx）
%
% 输出参数：
%   output1 - [数据类型] 输出说明
%   output2 - [数据类型] 输出说明
%
% 示例：
%   % 示例 1：基本用法
%   result = functionName(data1, data2);
%
%   % 示例 2：使用可选参数
%   opts.field1 = value1;
%   [result1, result2] = functionName(data1, data2, opts);
%
% 另见：
%   relatedFunction1, relatedFunction2
%
% 作者：张三
% 日期：2024-01-01
% 版本：1.0
% 最后修改：李四 - 2024-01-15

    % 参数验证
    arguments
        input1 double
        input2 double
        options.field1 (1,1) double = 0
        options.field2 char = 'default'
    end
    
    % 函数实现
    % 使用中文注释说明关键步骤
    
end
```

#### 3. 中文注释要求

**必须使用中文注释的内容：**

1. **函数头部文档**：完整的中文说明（如上所示）
2. **代码块说明**：解释代码逻辑的注释
3. **复杂算法**：详细说明算法步骤
4. **重要变量**：说明关键变量的含义和用途

**注释示例：**

```matlab
% 计算数据的移动平均
windowSize = 10;  % 窗口大小设为 10 个采样点

% 初始化结果数组
result = zeros(size(data));

% 使用滑动窗口计算平均值
for i = 1:length(data) - windowSize + 1
    % 提取当前窗口的数据
    window = data(i:i+windowSize-1);
    
    % 计算窗口内数据的平均值
    result(i) = mean(window);
end

% 处理边界情况
% 对于窗口不完整的数据点，使用可用数据计算平均值
for i = length(data) - windowSize + 2:length(data)
    result(i) = mean(data(i:end));
end
```

#### 4. 参数验证

对于 MATLAB R2019b 及以上版本，推荐使用 `arguments` 块进行参数验证：

```matlab
function result = processData(data, threshold, options)
% processData - 数据处理函数

    % 参数验证
    arguments
        data (:,:) double                    % 输入数据必须是二维双精度数组
        threshold (1,1) double {mustBePositive}  % 阈值必须是正数标量
        options.method char {mustBeMember(options.method, ...
            {'mean', 'median', 'mode'})} = 'mean'  % 方法必须是指定的值之一
        options.normalize (1,1) logical = false    % 归一化选项，逻辑值
    end
    
    % 函数实现
    
end
```

**对于不支持 `arguments` 的旧版本：**

```matlab
function result = processData(data, threshold, varargin)
% processData - 数据处理函数

    % 解析输入参数
    p = inputParser;
    addRequired(p, 'data', @(x) isnumeric(x) && ismatrix(x));
    addRequired(p, 'threshold', @(x) isnumeric(x) && isscalar(x) && x > 0);
    addParameter(p, 'method', 'mean', @(x) ismember(x, {'mean', 'median', 'mode'}));
    addParameter(p, 'normalize', false, @islogical);
    parse(p, data, threshold, varargin{:});
    
    % 提取参数
    method = p.Results.method;
    normalize = p.Results.normalize;
    
    % 函数实现
    
end
```

#### 5. 错误处理

使用中文错误消息，提供清晰的错误信息：

```matlab
% 检查输入数据维度
if size(data, 1) ~= size(labels, 1)
    error('数据和标签的样本数量必须一致。数据样本数：%d，标签样本数：%d', ...
          size(data, 1), size(labels, 1));
end

% 使用警告提示非关键问题
if any(isnan(data))
    warning('输入数据包含 NaN 值，将被自动移除。');
    data = data(~isnan(data));
end

% 使用断言进行调试
assert(all(eigenvalues >= 0), '特征值必须非负。');
```

#### 6. 代码风格

**缩进和空格：**
- 使用 4 个空格进行缩进（不使用 Tab）
- 运算符两侧添加空格：`a = b + c`（而非 `a=b+c`）
- 逗号后添加空格：`func(a, b, c)`

**变量命名：**
- 使用有意义的变量名（中文拼音或英文均可，但要清晰）
- 避免使用单字母变量名（除了循环计数器 `i`, `j`, `k`）
- 常量使用全大写：`MAX_ITERATIONS`, `PI_VALUE`

**代码组织：**
- 相关代码块之间留一个空行
- 函数内部逻辑清晰分段，每段前添加注释说明
- 避免过长的函数（建议不超过 100 行）

#### 7. 测试要求

每个函数都应该有对应的测试文件：

```matlab
function tests = test_calculateMean()
% test_calculateMean - calculateMean 函数的单元测试

    tests = functiontests(localfunctions);
end

function testBasicCalculation(testCase)
% testBasicCalculation - 测试基本计算功能

    % 准备测试数据
    data = [1, 2, 3, 4, 5];
    expected = 3;
    
    % 执行测试
    actual = calculateMean(data);
    
    % 验证结果
    verifyEqual(testCase, actual, expected, 'AbsTol', 1e-10, ...
                '计算的平均值不正确');
end

function testEmptyInput(testCase)
% testEmptyInput - 测试空输入的处理

    % 验证空输入时抛出错误
    verifyError(testCase, @() calculateMean([]), 'MATLAB:expectedNonempty', ...
                '空输入应该抛出错误');
end

function testNaNHandling(testCase)
% testNaNHandling - 测试 NaN 值的处理

    % 准备包含 NaN 的测试数据
    data = [1, 2, NaN, 4, 5];
    
    % 执行测试并验证结果
    result = calculateMean(data, 'omitnan', true);
    expected = 3;  % (1+2+4+5)/4 = 3
    
    verifyEqual(testCase, result, expected, 'AbsTol', 1e-10, ...
                'NaN 值处理不正确');
end
```

**运行测试：**
```matlab
% 运行单个测试文件
runtests('test_calculateMean')

% 运行所有测试
runtests('matlab/tests')

% 生成测试覆盖率报告
import matlab.unittest.TestRunner
import matlab.unittest.plugins.CodeCoveragePlugin

suite = testsuite('matlab/tests');
runner = TestRunner.withTextOutput;
runner.addPlugin(CodeCoveragePlugin.forFolder('matlab/functions'));
results = runner.run(suite);
```

### 提交流程

#### 1. 分支管理

- `main` 或 `master`：主分支，保持稳定
- `develop`：开发分支
- `feature/xxx`：功能开发分支
- `bugfix/xxx`：错误修复分支

#### 2. 提交代码

```bash
# 创建新分支
git checkout -b feature/new-feature

# 添加修改
git add .

# 提交（使用清晰的中文提交信息）
git commit -m "添加：实现数据预处理功能"

# 推送到远程仓库
git push origin feature/new-feature
```

#### 3. 提交信息规范

使用以下前缀标识提交类型：

- `添加：` 或 `feat:` - 新功能
- `修复：` 或 `fix:` - Bug 修复
- `文档：` 或 `docs:` - 文档更新
- `样式：` 或 `style:` - 代码格式调整（不影响功能）
- `重构：` 或 `refactor:` - 代码重构
- `测试：` 或 `test:` - 添加或修改测试
- `性能：` 或 `perf:` - 性能优化
- `构建：` 或 `build:` - 构建系统或依赖项变更

示例：
```
添加：实现 K-means 聚类算法

- 添加 kMeansClustering.m 函数
- 支持自定义聚类数量和初始化方法
- 包含完整的参数验证和错误处理
```

#### 4. Pull Request

创建 Pull Request 时，请确保：

1. 代码通过所有测试
2. 添加了必要的测试用例
3. 更新了相关文档
4. 遵循了编码规范
5. 提供了清晰的 PR 描述

### 代码审查清单

审查代码时，请检查以下内容：

- [ ] 函数头部包含完整的中文文档
- [ ] 代码注释清晰、准确，使用中文
- [ ] 实现了参数验证
- [ ] 包含适当的错误处理
- [ ] 变量命名规范、有意义
- [ ] 代码格式符合规范
- [ ] 添加了对应的测试用例
- [ ] 测试通过
- [ ] 没有引入新的警告
- [ ] 文档已更新

### 问题反馈

如果发现 Bug 或有功能建议，请通过 GitHub Issues 提交，并包含：

1. **问题描述**：清晰描述问题或建议
2. **重现步骤**（针对 Bug）：详细的重现步骤
3. **预期行为**：期望的结果
4. **实际行为**：实际发生的情况
5. **环境信息**：MATLAB 版本、操作系统等
6. **相关代码或数据**：最小可重现示例

---

## English

### Welcome Contributors

Thank you for your interest in this project! We welcome all forms of contributions, including but not limited to:

- Bug reports
- Feature suggestions
- Documentation improvements
- Code patches
- Test case additions

### MATLAB Coding Standards

#### 1. File Naming Conventions

- **Function files**: Use camelCase
  - Example: `calculateMean.m`, `plotResults.m`
- **Class files**: Use PascalCase
  - Example: `DataProcessor.m`, `ResultAnalyzer.m`
- **Script files**: Use lowercase with underscores
  - Example: `run_analysis.m`, `batch_process.m`
- **Test files**: Prefix with `test_`
  - Example: `test_calculateMean.m`, `test_DataProcessor.m`

#### 2. Function Header Documentation Format

All functions must include complete Chinese header documentation. Please refer to the Chinese section above for the detailed format and examples.

#### 3. Chinese Comment Requirements

**Content that must use Chinese comments:**

1. **Function header documentation**: Complete Chinese explanation
2. **Code block explanations**: Comments explaining code logic
3. **Complex algorithms**: Detailed algorithm steps
4. **Important variables**: Explanation of key variables

Please refer to the Chinese section for detailed comment examples.

#### 4. Parameter Validation

For MATLAB R2019b and above, use `arguments` blocks for parameter validation. For older versions, use `inputParser`. See examples in the Chinese section above.

#### 5. Error Handling

Use Chinese error messages to provide clear error information. See examples in the Chinese section above.

#### 6. Code Style

**Indentation and spacing:**
- Use 4 spaces for indentation (no tabs)
- Add spaces around operators: `a = b + c`
- Add spaces after commas: `func(a, b, c)`

**Variable naming:**
- Use meaningful variable names
- Avoid single-letter variable names (except loop counters `i`, `j`, `k`)
- Use UPPERCASE for constants: `MAX_ITERATIONS`, `PI_VALUE`

**Code organization:**
- Leave blank lines between related code blocks
- Clearly segment function logic with comments
- Avoid overly long functions (recommended max 100 lines)

#### 7. Testing Requirements

Each function should have a corresponding test file. See the Chinese section for detailed test examples.

### Submission Process

#### 1. Branch Management

- `main` or `master`: Main branch, keep stable
- `develop`: Development branch
- `feature/xxx`: Feature development branch
- `bugfix/xxx`: Bug fix branch

#### 2. Code Submission

See the Chinese section for git commands and commit message conventions.

#### 3. Pull Request

When creating a Pull Request, ensure:

1. Code passes all tests
2. Necessary test cases added
3. Related documentation updated
4. Coding standards followed
5. Clear PR description provided

### Code Review Checklist

When reviewing code, check:

- [ ] Function header contains complete Chinese documentation
- [ ] Code comments are clear, accurate, and in Chinese
- [ ] Parameter validation implemented
- [ ] Appropriate error handling included
- [ ] Variable naming is standardized and meaningful
- [ ] Code format follows conventions
- [ ] Corresponding test cases added
- [ ] Tests pass
- [ ] No new warnings introduced
- [ ] Documentation updated

### Issue Reporting

When reporting bugs or suggesting features via GitHub Issues, include:

1. **Description**: Clear description of the issue or suggestion
2. **Reproduction steps** (for bugs): Detailed steps to reproduce
3. **Expected behavior**: What should happen
4. **Actual behavior**: What actually happens
5. **Environment**: MATLAB version, OS, etc.
6. **Related code or data**: Minimal reproducible example
