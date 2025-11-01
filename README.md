# 电波传播模型研究与实现 / Radio Wave Propagation Models Research and Implementation

[中文](#中文) | [English](#english)

---

## 中文

### 项目简介

本项目是一个系统性的电波传播模型研究与实现平台，提供了多种经典电波传播模型的MATLAB实现、详细的比较分析工具以及智能的模型选择决策系统。项目强调代码注释和文档使用中文，确保国内团队成员能够更好地理解和维护代码。

**主要特点：**
- ✅ 实现5种经典电波传播模型
- ✅ 完整的中文文档和代码注释
- ✅ 智能模型选择决策工具
- ✅ 可视化比较分析功能
- ✅ 完善的单元测试和集成测试
- ✅ 符合MATLAB最佳实践

**适用场景：**
- 蜂窝网络覆盖规划
- 无线局域网设计
- 物联网部署优化
- 电波传播教学与研究

### 实现的模型

1. **自由空间路径损耗模型** (Free Space Path Loss)
   - 适用于视距传播、无障碍环境
   - 最基本的电波传播模型

2. **双射线地面反射模型** (Two-Ray Ground Reflection)
   - 考虑地面反射影响
   - 适用于移动通信基站覆盖

3. **Okumura-Hata模型**
   - 基于实测数据的经验模型
   - 适用于150-1500 MHz城市/郊区/农村环境

4. **COST 231-Hata扩展模型**
   - Hata模型的高频扩展
   - 适用于1500-2000 MHz，支持GSM 1800、UMTS

5. **Log-Distance路径损耗模型**
   - 通用灵活的经验模型
   - 可通过实测数据标定参数

### 目录结构

```
.
├── docs/                           # 文档目录
│   ├── 电波传播模型研究报告.md      # 综合研究报告（含理论、分析、选择指南）
│   ├── final_delivery_checklist.md # 最终交付清单
│   ├── figures/                    # 生成的图表和可视化结果
│   ├── models/                     # 模型文件存储
│   └── results/                    # 实验结果数据
├── matlab/                         # MATLAB 源代码
│   ├── functions/                  # 核心功能函数
│   │   ├── models/                # 电波传播模型实现
│   │   │   ├── freeSpacePathLoss.m          # 自由空间模型
│   │   │   ├── twoRayModel.m                # 双射线模型
│   │   │   ├── okumuraHataModel.m           # Okumura-Hata模型
│   │   │   ├── cost231HataModel.m           # COST 231-Hata模型
│   │   │   └── logDistanceModel.m           # Log-Distance模型
│   │   └── utils/                 # 工具函数
│   │       ├── dBmToWatt.m                  # 功率单位转换
│   │       ├── wattTodBm.m                  # 功率单位转换
│   │       └── calculateReceivedPower.m     # 接收功率计算
│   ├── analysis/                  # 数据分析脚本
│   │   ├── compareModels.m                  # 模型比较分析
│   │   └── modelSelectionTool.m             # 模型选择决策工具
│   └── tests/                     # 单元测试和集成测试
│       ├── test_freeSpacePathLoss.m         # 自由空间模型测试
│       └── test_all_models.m                # 集成测试脚本
├── examples/                       # 示例代码和使用教程
│   ├── example_function_template.m          # 函数模板
│   ├── example_analysis_script.m            # 分析脚本模板
│   └── example_test_template.m              # 测试模板
├── CONTRIBUTING.md                 # 贡献指南和编码规范
├── README.md                      # 项目说明文档（本文件）
└── .gitignore                     # Git 忽略文件配置
```

### MATLAB 环境要求

#### 版本要求
- **最低版本：** MATLAB R2019b（支持arguments块）
- **推荐版本：** MATLAB R2020a 或更高版本

#### 所需工具箱
- ✅ 基础MATLAB（无需额外工具箱）
- ⚠️ 可选：Statistics and Machine Learning Toolbox（用于高级统计分析）

#### 环境配置

1. **克隆仓库**
   ```bash
   git clone <repository-url>
   cd <repository-name>
   ```

2. **添加路径到MATLAB**
   ```matlab
   % 在 MATLAB 命令窗口中运行
   addpath(genpath('matlab'));
   savepath;
   ```

3. **验证安装**
   ```matlab
   % 检查函数是否可访问
   which freeSpacePathLoss
   
   % 应该显示：
   % /path/to/project/matlab/functions/models/freeSpacePathLoss.m
   ```

### 快速开始

#### 1. 计算路径损耗

```matlab
% 示例：计算900 MHz下不同距离的自由空间损耗
distances = 0.1:0.1:10;  % 0.1到10公里
frequency = 900;         % MHz
losses = freeSpacePathLoss(distances, frequency);

% 绘制结果
figure;
plot(distances, losses, 'LineWidth', 2);
grid on;
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('自由空间路径损耗 @ 900 MHz');
```

#### 2. 比较不同模型

```matlab
% 定义参数
d = 1:0.5:10;  % km
f = 1800;      % MHz
ht = 30;       % 基站高度 (m)
hr = 1.5;      % 移动台高度 (m)

% 计算不同模型的损耗
loss_fs = freeSpacePathLoss(d, f);
loss_2ray = twoRayModel(d, f, ht, hr);
loss_hata = okumuraHataModel(d, f, ht, hr, 'urban');

% 绘制对比图
figure;
plot(d, loss_fs, 'b-', d, loss_2ray, 'r--', d, loss_hata, 'g-.', 'LineWidth', 2);
legend('自由空间', '双射线', 'Okumura-Hata');
grid on;
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('电波传播模型对比');
```

#### 3. 使用模型选择工具

```matlab
% 定义场景参数
params.frequency = 900;        % MHz
params.distance = 1:10;        % km
params.environment = 'urban';  % 城市环境
params.txHeight = 30;          % m
params.rxHeight = 1.5;         % m

% 获取模型推荐
recommendation = modelSelectionTool(params);

% 查看推荐结果
fprintf('推荐模型：%s\n', recommendation.primaryModel);
fprintf('理由：%s\n', recommendation.reasoning);
```

#### 4. 运行完整的模型比较分析

```matlab
% 切换到分析目录
cd matlab/analysis

% 运行比较分析脚本
compareModels

% 脚本将：
% - 分析多个场景
% - 生成可视化图表（保存到 docs/figures/）
% - 保存分析结果（保存到 docs/results/）
```

### 运行测试

#### 运行所有单元测试

```matlab
% 从项目根目录运行
runtests('matlab/tests')
```

#### 运行集成测试

```matlab
% 切换到测试目录
cd matlab/tests

% 运行集成测试脚本
test_all_models
```

#### 预期测试结果

```
==============================================
电波传播模型集成测试
==============================================

测试 1/7: 自由空间模型... 通过 ✓
测试 2/7: 双射线模型... 通过 ✓
测试 3/7: Okumura-Hata模型（城市）... 通过 ✓
测试 4/7: Okumura-Hata模型（郊区）... 通过 ✓
测试 5/7: COST 231-Hata模型... 通过 ✓
测试 6/7: Log-Distance模型... 通过 ✓
测试 7/7: 工具函数（功率转换）... 通过 ✓

==============================================
测试总结
==============================================
通过：7/7
失败：0/7

所有测试通过！✓
==============================================
```

### 主要功能说明

#### 模型计算函数

所有模型函数遵循统一的调用接口：

```matlab
% 基本调用
loss = modelFunction(distance, frequency, ...);

% 带可选参数
loss = modelFunction(distance, frequency, ..., options);
```

**主要模型函数：**
- `freeSpacePathLoss(distance, frequency, options)` - 自由空间模型
- `twoRayModel(distance, frequency, txHeight, rxHeight, options)` - 双射线模型
- `okumuraHataModel(distance, frequency, txHeight, rxHeight, environment, options)` - Hata模型
- `cost231HataModel(distance, frequency, txHeight, rxHeight, environment, options)` - COST 231模型
- `logDistanceModel(distance, pathLossExponent, referenceDistance, referenceLoss, options)` - Log-Distance模型

#### 工具函数

```matlab
% 功率单位转换
powerWatt = dBmToWatt(powerDBm);      % dBm → Watt
powerDBm = wattTodBm(powerWatt);      % Watt → dBm

% 接收功率计算
rxPower = calculateReceivedPower(txPower, pathLoss, txGain, rxGain);
```

#### 分析工具

```matlab
% 模型比较分析（脚本）
compareModels  % 生成多场景对比图表

% 模型选择工具（函数）
recommendation = modelSelectionTool(params);
```

### 文档资源

- **[综合研究报告](docs/电波传播模型研究报告.md)** - 详细的理论说明、公式推导、比较分析和选择指南
- **[最终交付清单](docs/final_delivery_checklist.md)** - 完整的交付物清单和验证状态
- **[贡献指南](CONTRIBUTING.md)** - 编码规范、注释要求、测试规范
- **[测试文档](matlab/tests/README.md)** - 测试说明和运行指南

### 贡献指南

我们欢迎所有形式的贡献！在提交代码之前，请务必阅读 [CONTRIBUTING.md](CONTRIBUTING.md) 文档，了解：

- MATLAB 编码规范
- 中文注释要求（所有函数和脚本必须使用中文注释）
- 函数头部格式
- 参数验证规范（使用arguments块）
- 测试要求

**重点要求：**
- ✅ 所有函数和脚本必须使用中文注释
- ✅ 函数必须包含完整的头部文档
- ✅ 遵循统一的命名约定
- ✅ 提交前运行测试确保代码质量

### 常见问题

#### Q: 模型在参数范围外是否仍然有效？

A: 每个模型都有其推荐的参数范围。当参数超出范围时，函数会发出警告但仍会计算结果。建议在推荐范围内使用以保证精度。

#### Q: 如何为特定场景选择合适的模型？

A: 使用 `modelSelectionTool` 函数，它会根据频率、距离、环境等参数自动推荐最合适的模型并给出详细理由。

#### Q: 是否可以添加自定义模型？

A: 可以。请参照现有模型的格式在 `matlab/functions/models/` 目录下创建新的模型函数，并遵循编码规范。

#### Q: 测试失败怎么办？

A: 首先确认MATLAB版本是否满足要求（R2019b+），然后检查路径是否正确添加。如果问题持续，请提交Issue。

### 许可证

请根据项目需要添加适当的许可证信息。

### 联系方式

如有问题或建议，请通过以下方式联系：
- 提交 Issue
- 发起 Pull Request
- 查看项目文档

---

## English

### Project Overview

This is a systematic radio wave propagation model research and implementation platform, providing MATLAB implementations of multiple classical propagation models, detailed comparative analysis tools, and an intelligent model selection decision system. The project emphasizes the use of Chinese for code comments and documentation to ensure better understanding and maintainability among Chinese-speaking team members.

**Key Features:**
- ✅ Implementation of 5 classical propagation models
- ✅ Complete Chinese documentation and code comments
- ✅ Intelligent model selection decision tool
- ✅ Visual comparative analysis functionality
- ✅ Comprehensive unit and integration tests
- ✅ Follows MATLAB best practices

**Application Scenarios:**
- Cellular network coverage planning
- Wireless LAN design
- IoT deployment optimization
- Radio wave propagation teaching and research

### Implemented Models

1. **Free Space Path Loss Model**
   - For line-of-sight propagation with no obstacles
   - Most basic propagation model

2. **Two-Ray Ground Reflection Model**
   - Considers ground reflection effects
   - Suitable for mobile communication base station coverage

3. **Okumura-Hata Model**
   - Empirical model based on measurement data
   - For 150-1500 MHz in urban/suburban/rural environments

4. **COST 231-Hata Extension Model**
   - High-frequency extension of Hata model
   - For 1500-2000 MHz, supports GSM 1800, UMTS

5. **Log-Distance Path Loss Model**
   - General and flexible empirical model
   - Can be calibrated with measurement data

### Directory Structure

See the Chinese section above for the complete directory tree.

### MATLAB Environment Requirements

#### Version Requirements
- **Minimum:** MATLAB R2019b (supports arguments block)
- **Recommended:** MATLAB R2020a or higher

#### Required Toolboxes
- ✅ Base MATLAB (no additional toolboxes required)
- ⚠️ Optional: Statistics and Machine Learning Toolbox (for advanced analysis)

#### Environment Setup

1. **Clone the Repository**
   ```bash
   git clone <repository-url>
   cd <repository-name>
   ```

2. **Add Paths in MATLAB**
   ```matlab
   % Run in MATLAB Command Window
   addpath(genpath('matlab'));
   savepath;
   ```

3. **Verify Installation**
   ```matlab
   % Check if functions are accessible
   which freeSpacePathLoss
   ```

### Quick Start

#### 1. Calculate Path Loss

```matlab
% Example: Calculate free space loss at different distances at 900 MHz
distances = 0.1:0.1:10;  % 0.1 to 10 km
frequency = 900;         % MHz
losses = freeSpacePathLoss(distances, frequency);

% Plot results
figure;
plot(distances, losses, 'LineWidth', 2);
grid on;
xlabel('Distance (km)');
ylabel('Path Loss (dB)');
title('Free Space Path Loss @ 900 MHz');
```

#### 2. Compare Different Models

```matlab
% Define parameters
d = 1:0.5:10;  % km
f = 1800;      % MHz
ht = 30;       % Base station height (m)
hr = 1.5;      % Mobile station height (m)

% Calculate losses with different models
loss_fs = freeSpacePathLoss(d, f);
loss_2ray = twoRayModel(d, f, ht, hr);
loss_hata = okumuraHataModel(d, f, ht, hr, 'urban');

% Plot comparison
figure;
plot(d, loss_fs, 'b-', d, loss_2ray, 'r--', d, loss_hata, 'g-.', 'LineWidth', 2);
legend('Free Space', 'Two-Ray', 'Okumura-Hata');
grid on;
xlabel('Distance (km)');
ylabel('Path Loss (dB)');
title('Propagation Models Comparison');
```

#### 3. Use Model Selection Tool

```matlab
% Define scenario parameters
params.frequency = 900;        % MHz
params.distance = 1:10;        % km
params.environment = 'urban';  % Urban environment
params.txHeight = 30;          % m
params.rxHeight = 1.5;         % m

% Get model recommendation
recommendation = modelSelectionTool(params);

% View recommendation
fprintf('Recommended model: %s\n', recommendation.primaryModel);
fprintf('Reasoning: %s\n', recommendation.reasoning);
```

### Running Tests

#### Run All Unit Tests

```matlab
% From project root directory
runtests('matlab/tests')
```

#### Run Integration Tests

```matlab
% Navigate to test directory
cd matlab/tests

% Run integration test script
test_all_models
```

### Documentation Resources

- **[Comprehensive Research Report](docs/电波传播模型研究报告.md)** (in Chinese) - Detailed theory, formulas, comparative analysis, and selection guide
- **[Final Delivery Checklist](docs/final_delivery_checklist.md)** (in Chinese) - Complete deliverables list and verification status
- **[Contributing Guide](CONTRIBUTING.md)** - Coding standards, comment requirements, testing specifications
- **[Test Documentation](matlab/tests/README.md)** - Test instructions and execution guide

### Contributing

We welcome all forms of contributions! Before submitting code, please read the [CONTRIBUTING.md](CONTRIBUTING.md) document to understand:

- MATLAB coding standards
- Chinese comment requirements (all functions and scripts must use Chinese comments)
- Function header format
- Parameter validation standards (using arguments blocks)
- Testing requirements

**Key Requirements:**
- ✅ All functions and scripts must use Chinese comments
- ✅ Functions must include complete header documentation
- ✅ Follow unified naming conventions
- ✅ Run tests before submitting to ensure code quality

### License

Please add appropriate license information according to project needs.

### Contact

For questions or suggestions, please contact us through:
- Submit an Issue
- Create a Pull Request
- Check project documentation

---

**Version:** 1.0  
**Last Updated:** 2024  
**Maintainers:** Project Team
