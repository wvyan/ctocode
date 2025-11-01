# MATLAB 项目模板 / MATLAB Project Template

[中文](#中文) | [English](#english)

---

## 中文

### 项目简介

这是一个 MATLAB 项目模板，旨在提供清晰的目录结构和开发规范，促进团队协作和代码维护。本项目强调代码注释和文档使用中文，确保团队成员能够更好地理解和维护代码。

**当前实现：**
- ✅ GB/T 14617 短波传播预测模型（完整实现）

详见 [GB/T 14617 快速开始](GBT14617_QUICKSTART.md) 和 [实施总结](GBT14617_IMPLEMENTATION_SUMMARY.md)。

### 目录结构

```
.
├── docs/                    # 文档目录
│   ├── models/             # 模型文档（标准、算法说明等）
│   ├── figures/            # 生成的图表和可视化结果
│   └── results/            # 实验结果数据（CSV、MAT等）
├── matlab/                  # MATLAB 源代码
│   ├── functions/          # 核心功能函数
│   ├── tests/              # 单元测试和集成测试
│   ├── data/               # 支持数据和常数文件
│   └── analysis/           # 数据分析脚本
├── examples/               # 示例代码和使用教程
├── CONTRIBUTING.md         # 贡献指南和编码规范
├── README.md              # 项目说明文档（本文件）
└── .gitignore             # Git 忽略文件配置
```

### MATLAB 环境要求

#### 推荐版本
- MATLAB R2019b 或更高版本

#### 所需工具箱
根据项目需求，可能需要以下工具箱：
- Statistics and Machine Learning Toolbox
- Optimization Toolbox
- Signal Processing Toolbox
- Image Processing Toolbox

*具体工具箱需求请参考各个函数文件的说明。*

#### 环境配置

1. **克隆仓库**
   ```bash
   git clone <repository-url>
   cd <repository-name>
   ```

2. **添加路径**
   在 MATLAB 命令窗口中运行：
   ```matlab
   addpath(genpath('matlab'));
   savepath;
   ```

3. **验证安装**
   ```matlab
   % 检查是否能正常访问函数
   which <function_name>
   ```

### 快速开始

#### GB/T 14617 短波传播预测

```matlab
% 基本预测示例
tx.lat = 39.9; tx.lon = 116.4;  % 北京
rx.lat = 31.2; rx.lon = 121.5;  % 上海
freq = 10.0;  % MHz
dt.year = 2024; dt.month = 1; dt.day = 15; dt.hour = 4;
solar.SSN = 80;

results = gbt14617_shortwave(tx, rx, freq, dt, solar);
fprintf('MUF: %.2f MHz, SNR: %.1f dB\n', ...
    results.ionospheric.MUF, results.performance.SNR);
```

详细教程见 [GBT14617_QUICKSTART.md](GBT14617_QUICKSTART.md)

#### 开发新功能

1. 浏览 `examples/` 目录查看示例代码
2. 阅读 `CONTRIBUTING.md` 了解编码规范
3. 在 `matlab/functions/` 中添加你的函数
4. 在 `matlab/tests/` 中添加相应的测试
5. 在 `matlab/analysis/` 中编写分析脚本

### 贡献指南

我们欢迎所有形式的贡献！在提交代码之前，请务必阅读 [CONTRIBUTING.md](CONTRIBUTING.md) 文档，了解：

- MATLAB 编码规范
- 中文注释要求
- 函数头部格式
- 参数验证规范
- 测试要求

**重点要求：**
- 所有函数和脚本必须使用中文注释
- 函数必须包含完整的头部文档
- 遵循统一的命名约定
- 提交前运行测试确保代码质量

### 许可证

请根据项目需要添加适当的许可证信息。

### 联系方式

如有问题或建议，请通过以下方式联系：
- 提交 Issue
- 发起 Pull Request

---

## English

### Project Overview

This is a MATLAB project template designed to provide a clear directory structure and development standards to facilitate team collaboration and code maintenance. This project emphasizes the use of Chinese for code comments and documentation to ensure better understanding and maintainability among team members.

### Directory Structure

```
.
├── docs/                    # Documentation directory
│   ├── models/             # Model files (trained models, parameters, etc.)
│   ├── figures/            # Generated charts and visualization results
│   └── results/            # Experimental result data (CSV, MAT, etc.)
├── matlab/                  # MATLAB source code
│   ├── functions/          # Core functionality functions
│   ├── tests/              # Unit tests and integration tests
│   └── analysis/           # Data analysis scripts
├── examples/               # Example code and usage tutorials
├── CONTRIBUTING.md         # Contribution guidelines and coding standards
├── README.md              # Project documentation (this file)
└── .gitignore             # Git ignore file configuration
```

### MATLAB Environment Requirements

#### Recommended Version
- MATLAB R2019b or higher

#### Required Toolboxes
Depending on project requirements, the following toolboxes may be needed:
- Statistics and Machine Learning Toolbox
- Optimization Toolbox
- Signal Processing Toolbox
- Image Processing Toolbox

*Specific toolbox requirements are documented in individual function files.*

#### Environment Setup

1. **Clone the Repository**
   ```bash
   git clone <repository-url>
   cd <repository-name>
   ```

2. **Add Paths**
   Run in MATLAB Command Window:
   ```matlab
   addpath(genpath('matlab'));
   savepath;
   ```

3. **Verify Installation**
   ```matlab
   % Check if functions are accessible
   which <function_name>
   ```

### Quick Start

1. Browse the `examples/` directory for sample code
2. Read `CONTRIBUTING.md` to understand coding standards
3. Add your functions in `matlab/functions/`
4. Add corresponding tests in `matlab/tests/`
5. Write analysis scripts in `matlab/analysis/`

### Contributing

We welcome all forms of contributions! Before submitting code, please read the [CONTRIBUTING.md](CONTRIBUTING.md) document to understand:

- MATLAB coding standards
- Chinese comment requirements
- Function header format
- Parameter validation standards
- Testing requirements

**Key Requirements:**
- All functions and scripts must use Chinese comments
- Functions must include complete header documentation
- Follow unified naming conventions
- Run tests before submitting to ensure code quality

### License

Please add appropriate license information according to project needs.

### Contact

For questions or suggestions, please contact us through:
- Submit an Issue
- Create a Pull Request
