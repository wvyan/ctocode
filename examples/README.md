# 示例代码 / Example Code

本目录包含电波传播模型项目的示例代码和使用教程，帮助你快速上手项目。

This directory contains example code and tutorials for the radio wave propagation models project to help you get started quickly.

## 内容说明 / Contents

### 实际应用示例 / Practical Examples

1. **example_usage.m** - 综合使用示例
   - 单个模型计算
   - 多模型对比
   - 接收功率计算
   - 频率影响分析
   - Log-Distance模型应用
   - 模型选择工具使用

### 编码模板 / Coding Templates

以下模板文件展示了项目的编码规范：

The following template files demonstrate the project's coding standards:

1. **example_function_template.m** - 标准函数模板
   - Standard function template with complete Chinese documentation
2. **example_analysis_script.m** - 分析脚本模板
   - Analysis script template with proper structure
3. **example_test_template.m** - 测试文件模板
   - Test file template using MATLAB testing framework

## 运行示例 / Running Examples

### 前置条件

确保已将项目路径添加到 MATLAB 路径：

Ensure the project path is added to MATLAB path:

```matlab
% 添加项目路径 / Add project path
addpath(genpath('matlab'));
savepath;
```

### 运行综合使用示例

```matlab
% 切换到示例目录 / Navigate to examples directory
cd examples

% 运行综合示例（推荐从这里开始）/ Run comprehensive example (recommended starting point)
example_usage

% 该脚本将展示：
% - 6个实际应用场景
% - 多个可视化图表
% - 详细的计算结果
```

### 运行编码模板示例

```matlab
% 查看函数模板
edit example_function_template.m

% 查看分析脚本模板
edit example_analysis_script.m

% 查看测试模板
edit example_test_template.m
```

## 贡献示例 / Contributing Examples

如果你有好的示例代码想要分享，欢迎提交！请确保：

If you have good example code to share, welcome to submit! Please ensure:

1. 代码遵循项目编码规范
2. Code follows project coding standards
3. 包含清晰的中文注释说明
4. Includes clear Chinese comments
5. 提供运行所需的示例数据（如需要）
6. Provides required sample data (if needed)
7. 在 README 中添加示例说明
8. Adds example description to README

## 帮助和支持 / Help and Support

如果示例代码有问题或不清楚的地方，请：

If you have issues or questions about example code:

- 查看 [CONTRIBUTING.md](../CONTRIBUTING.md) 了解编码规范
- Check [CONTRIBUTING.md](../CONTRIBUTING.md) for coding standards
- 查看主 [README.md](../README.md) 了解项目整体信息
- Check main [README.md](../README.md) for overall project information
- 提交 Issue 寻求帮助
- Submit an Issue for help
