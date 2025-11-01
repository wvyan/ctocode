# MATLAB 源代码目录 / MATLAB Source Code Directory

本目录包含项目的所有 MATLAB 源代码，包括核心函数、测试和分析脚本。

This directory contains all MATLAB source code for the project, including core functions, tests, and analysis scripts.

## 目录结构 / Directory Structure

### functions/
核心功能函数库。

Core functionality functions library.

**组织原则 / Organization principles:**
- 每个函数一个文件
- One function per file
- 按功能模块分组（可创建子目录）
- Group by functional modules (subdirectories can be created)
- 包含完整的中文文档和参数验证
- Include complete Chinese documentation and parameter validation

**示例 / Example:**
```
functions/
├── dataProcessing/
│   ├── loadData.m
│   ├── preprocessData.m
│   └── normalizeData.m
├── algorithms/
│   ├── kMeansClustering.m
│   └── linearRegression.m
└── visualization/
    ├── plotResults.m
    └── generateReport.m
```

### tests/
单元测试和集成测试文件。

Unit tests and integration test files.

**测试要求 / Testing requirements:**
- 每个函数都应有对应的测试文件
- Each function should have a corresponding test file
- 测试文件命名：`test_<函数名>.m`
- Test file naming: `test_<function_name>.m`
- 使用 MATLAB 测试框架（`functiontests` 或 `matlab.unittest`）
- Use MATLAB testing framework (`functiontests` or `matlab.unittest`)

**运行测试 / Running tests:**
```matlab
% 运行所有测试 / Run all tests
runtests('matlab/tests')

% 运行特定测试 / Run specific test
runtests('test_functionName')
```

### analysis/
数据分析脚本和实验代码。

Data analysis scripts and experimental code.

**使用场景 / Use cases:**
- 数据探索和可视化
- Data exploration and visualization
- 实验脚本和参数调优
- Experimental scripts and parameter tuning
- 结果分析和报告生成
- Result analysis and report generation

**命名规范 / Naming convention:**
- 使用描述性名称，小写字母加下划线
- Use descriptive names, lowercase with underscores
- 示例 / Example: `analyze_performance.m`, `compare_algorithms.m`

## 开发指南 / Development Guidelines

### 添加新函数 / Adding New Functions

1. 在 `functions/` 目录下创建新的 `.m` 文件
2. 按照 [CONTRIBUTING.md](../CONTRIBUTING.md) 中的规范编写函数
3. 在 `tests/` 目录下创建对应的测试文件
4. 运行测试确保功能正常
5. 更新相关文档

### 代码质量检查 / Code Quality Checks

```matlab
% 检查代码问题 / Check code issues
checkcode('functionName.m')

% 分析代码复杂度 / Analyze code complexity
mlint('functionName.m')
```

### 性能分析 / Performance Profiling

```matlab
% 启动性能分析器 / Start profiler
profile on

% 运行你的代码 / Run your code
result = yourFunction(data);

% 查看分析结果 / View profiling results
profile viewer
```

## 依赖管理 / Dependency Management

如果函数依赖特定的工具箱，请在函数头部文档中明确说明：

If a function depends on specific toolboxes, clearly state this in the function header documentation:

```matlab
function result = myFunction(data)
% myFunction - 函数简短描述
%
% 依赖工具箱：
%   - Statistics and Machine Learning Toolbox
%   - Optimization Toolbox
%
% ...其余文档
```

## 最佳实践 / Best Practices

1. **模块化设计**
   - 函数职责单一，易于测试和维护
   - Functions should have single responsibility, easy to test and maintain

2. **参数验证**
   - 使用 `arguments` 块或 `inputParser` 验证输入
   - Use `arguments` blocks or `inputParser` to validate inputs

3. **错误处理**
   - 提供清晰的中文错误消息
   - Provide clear Chinese error messages

4. **性能优化**
   - 向量化操作代替循环
   - Use vectorized operations instead of loops
   - 预分配数组空间
   - Pre-allocate arrays

5. **文档完整**
   - 包含使用示例和边界情况说明
   - Include usage examples and edge case descriptions

## 示例模板 / Example Templates

查看 `examples/` 目录获取完整的函数和脚本模板。

See the `examples/` directory for complete function and script templates.
