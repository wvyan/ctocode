# ITM Longley-Rice 不规则地形模型实现

## 项目简介

本项目实现了 ITM（Irregular Terrain Model，不规则地形模型），也称为 Longley-Rice 模型，用于预测电磁波在不规则地形上的传播损耗。该模型适用于 20 MHz 至 20 GHz 频率范围内的点对点通信链路预测。

## 功能特性

- ✅ 支持三种传播模式：视距（LOS）、绕射（Diffraction）、对流层散射（Scatter）
- ✅ 支持七种气候类型（赤道、亚热带、沙漠、温带等）
- ✅ 完整的地形剖面处理工具集
- ✅ 统计变化修正（时间、位置、置信度）
- ✅ 全中文注释和文档
- ✅ 完整的测试用例和使用示例

## 目录结构

```
.
├── README.md                           # 项目说明文档
├── docs/                               # 文档目录
│   └── models/
│       └── ITM_不规则地形模型.md       # ITM 模型理论文档
├── matlab/                             # MATLAB 代码目录
│   ├── functions/                      # 函数库
│   │   ├── itm_longley_rice.m         # ITM 主函数
│   │   └── terrain_profile_utils.m    # 地形数据处理工具
│   └── tests/                          # 测试脚本
│       └── test_itm_longley_rice.m    # ITM 模型测试
└── examples/                           # 使用示例
    └── ITM_usage_example.m            # 综合使用示例
```

## 快速开始

### 1. 基本使用

```matlab
% 添加函数路径
addpath('matlab/functions');

% 生成地形剖面（或从 DEM 数据加载）
profile = terrain_profile_utils('synthetic', 'rolling', 20, 100);

% 设置传播参数
params = struct();
params.frequency = 900;              % 频率 (MHz)
params.tx_height = 30;               % 发射天线高度 (m)
params.rx_height = 2;                % 接收天线高度 (m)
params.elevations = profile.elevations;
params.delta_dist = profile.delta_dist;
params.climate = 5;                  % 大陆温带气候
params.polarization = 1;             % 垂直极化

% 运行 ITM 模型
[path_loss, mode, diagnostics] = itm_longley_rice(params);

% 显示结果
fprintf('路径损耗: %.2f dB\n', path_loss);
fprintf('传播模式: %s\n', mode);
```

### 2. 运行测试

```matlab
% 切换到项目根目录
cd('/path/to/project');

% 运行测试
addpath('matlab/functions');
cd('matlab/tests');
test_itm_longley_rice();
```

### 3. 运行示例

```matlab
% 切换到示例目录
cd('/path/to/project/examples');

% 运行综合示例
ITM_usage_example;
```

## 主要函数说明

### itm_longley_rice.m

ITM 模型主函数，计算路径损耗。

**输入参数（结构体）：**
- `frequency`: 频率 (MHz)，范围 20-20000
- `tx_height`: 发射天线高度 (m)
- `rx_height`: 接收天线高度 (m)
- `elevations`: 地形剖面高程数组 (m)
- `delta_dist`: 采样间隔 (m)
- `climate`: 气候类型 (1-7)
- `polarization`: 极化方式 (0=水平, 1=垂直)
- `epsilon`: 地介电常数（可选，默认 15）
- `sigma`: 地电导率 (S/m)（可选，默认 0.005）
- `time_pct`: 时间可用度 %（可选，默认 50）
- `location_pct`: 位置可用度 %（可选，默认 50）
- `confidence_pct`: 置信度 %（可选，默认 50）

**输出参数：**
- `path_loss`: 路径损耗 (dB)
- `mode`: 传播模式字符串 ('LOS', 'Diffraction', 'Scatter')
- `diagnostics`: 诊断信息结构体

### terrain_profile_utils.m

地形数据处理工具集。

**主要功能：**
- `generate`: 从 DEM 数据生成地形剖面
- `synthetic`: 生成合成地形剖面（用于测试）
- `smooth`: 平滑地形剖面
- `resample`: 重采样地形剖面
- `analyze`: 分析地形剖面特征
- `plot`: 绘制地形剖面图

## 气候类型说明

| 代码 | 气候类型 | 说明 |
|-----|---------|------|
| 1 | 赤道 | 高湿度，强折射 |
| 2 | 大陆亚热带 | 中等湿度 |
| 3 | 海洋亚热带 | 高湿度，海洋环境 |
| 4 | 沙漠 | 低湿度，干燥 |
| 5 | 大陆温带 | 中等湿度，温和气候 |
| 6 | 海洋温带（陆地）| 中高湿度 |
| 7 | 海洋温带（海洋）| 高湿度，海上传播 |

## 测试结果

运行 `test_itm_longley_rice.m` 将执行四个测试场景：

1. **平坦地形视距传播**：温带气候，900 MHz，10 km
2. **山地地形绕射传播**：亚热带气候，1800 MHz，25 km
3. **长距离散射传播**：沙漠气候，450 MHz，80 km
4. **海洋亚热带气候**：2400 MHz，35 km

所有测试用例均应通过，验证模型在不同条件下的准确性。

## 示例说明

`ITM_usage_example.m` 包含七个完整示例：

1. 基本使用 - 平坦地形
2. 山地地形绕射
3. 频率敏感性分析
4. 距离-损耗曲线
5. 气候类型比较
6. 天线高度优化
7. 地形剖面分析和可视化

运行示例将生成多个图形，展示不同参数对路径损耗的影响。

## 理论文档

详细的理论说明、公式推导和使用指南请参阅：
- [ITM_不规则地形模型.md](docs/models/ITM_不规则地形模型.md)

文档包含：
- 模型理论基础
- 传播模式分类
- 关键参数说明
- 核心方程（LaTeX 格式）
- 地形数据准备指南
- 使用限制和精度考虑

## 依赖要求

- MATLAB R2016b 或更高版本
- 基础工具箱（Statistics and Machine Learning Toolbox 用于统计函数）
- 可选：Mapping Toolbox（用于读取 GeoTIFF 格式的 DEM 数据）

## 参考文献

1. Longley, A.G., and P.L. Rice, "Prediction of Tropospheric Radio Transmission Loss Over Irregular Terrain: A Computer Method-1968," ESSA Technical Report ERL 79-ITS 67, 1968.

2. Hufford, G.A., "The ITS Irregular Terrain Model, version 1.2.2: The Algorithm," Institute for Telecommunication Sciences, 1995.

3. ITU-R Recommendation P.1546, "Method for point-to-area predictions for terrestrial services in the frequency range 30 MHz to 3000 MHz."

## 许可证

本项目遵循 MIT 许可证。

## 贡献

欢迎提交问题报告和改进建议。

## 联系方式

如有问题或建议，请通过项目的 Issue 跟踪系统联系。
