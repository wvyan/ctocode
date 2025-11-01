# ITU-R P.525 自由空间路径损耗模型

本项目实现了 ITU-R P.525 建议书中定义的自由空间基本传输损耗计算模型。

## 项目结构

```
.
├── docs/
│   └── models/
│       └── P525_自由空间衰减.md    # 详细的模型文档
├── matlab/
│   ├── functions/
│   │   └── P525_free_space_loss.m  # 主函数实现
│   ├── tests/
│   │   └── test_P525_free_space_loss.m  # 单元测试
│   └── examples/
│       └── P525_free_space_loss_example.m  # 使用示例
└── README.md
```

## 功能特性

- ✅ 完整实现 ITU-R P.525-4 自由空间路径损耗计算
- ✅ 支持多种频率单位（Hz, kHz, MHz, GHz）
- ✅ 支持多种距离单位（m, km）
- ✅ 完善的输入验证和错误处理
- ✅ 支持标量和数组运算
- ✅ 详细的中文注释和文档
- ✅ 全面的单元测试套件
- ✅ 丰富的使用示例和可视化

## 快速开始

### 基本使用

```matlab
% 添加函数路径
addpath('matlab/functions');

% 计算 900 MHz, 10 km 的路径损耗
loss = P525_free_space_loss(900, 10);
fprintf('路径损耗: %.2f dB\n', loss);
```

### 使用不同单位

```matlab
% 使用 GHz 和 m 作为单位
loss = P525_free_space_loss(2.4, 100, 'GHz', 'm');
```

### 批量计算

```matlab
% 计算多个距离的路径损耗
distances = [1, 5, 10, 20, 50];  % km
losses = P525_free_space_loss(900, distances);
```

## 运行测试

在 MATLAB 或 Octave 中运行测试套件：

```matlab
cd matlab/tests
run('test_P525_free_space_loss.m')
```

## 运行示例

查看完整的使用示例和可视化：

```matlab
cd matlab/examples
run('P525_free_space_loss_example.m')
```

示例包括：
1. 基本单点计算
2. 不同单位的使用
3. 典型无线通信系统的路径损耗
4. 路径损耗随距离变化曲线
5. 路径损耗随频率变化曲线
6. 多频率多距离的路径损耗热图
7. 链路预算计算
8. 最大通信距离计算
9. 批量距离计算
10. 不同频段的路径损耗比较

## 文档

详细的模型文档位于 `docs/models/P525_自由空间衰减.md`，包含：

- 模型背景和物理原理
- 数学公式推导
- 变量定义和单位说明
- 应用场景和示例
- 模型局限性
- 参考文献

## 公式

自由空间基本传输损耗的计算公式：

```
L_bf = 32.45 + 20*log10(f_MHz) + 20*log10(d_km)
```

其中：
- L_bf：自由空间基本传输损耗（dB）
- f_MHz：频率（MHz）
- d_km：距离（km）

## 系统要求

- MATLAB R2016b 或更高版本
- 或 GNU Octave 4.0 或更高版本

## 参考文献

ITU-R Recommendation P.525-4 (08/2019): "Calculation of free-space attenuation"

## 许可证

本项目遵循 ITU-R 建议书的使用规范。

## 作者

ITU-R P.525 实现团队

## 更新日志

### 版本 1.0.0 (2024)
- 初始版本发布
- 实现基本的自由空间路径损耗计算
- 添加完整的测试套件和示例
- 提供中文文档
