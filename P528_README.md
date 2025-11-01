# P.528 航空传播模型实现

## 简介

本次实现了完整的ITU-R P.528航空传播模型，用于预测航空移动业务和无线电导航业务的无线电传播路径损耗。

## 已创建文件

1. **docs/models/P528_航空传播.md** - 完整的模型文档
2. **matlab/functions/P528_aeronautical_propagation.m** - 主函数实现
3. **matlab/tests/test_P528_aeronautical_propagation.m** - 单元测试
4. **examples/P528_aeronautical_demo.m** - 演示脚本

## 快速开始

### 基本使用

```matlab
% 添加函数路径
addpath('matlab/functions');

% ADS-B 场景示例
frequency = 1090;    % MHz
h1 = 0.010;         % 10米地面站高度（公里）
h2 = 10.0;          % 10000米航空器高度（公里）
distance = 250;     % 250公里距离

% 计算路径损耗
pathLoss = P528_aeronautical_propagation(frequency, h1, h2, distance);
fprintf('路径损耗: %.2f dB\n', pathLoss);
```

### 运行测试

```matlab
cd matlab/tests
runtests('test_P528_aeronautical_propagation')
```

### 查看演示

```matlab
cd examples
P528_aeronautical_demo  % 运行所有演示场景
```

## 功能特性

- ✅ 频率范围：125 MHz - 15.5 GHz
- ✅ 高度范围：0 - 20,000 米
- ✅ 距离范围：0 - 1,800 公里
- ✅ 自动识别传播模式（视距/衍射/散射）
- ✅ 大气吸收计算
- ✅ 时间百分比统计
- ✅ 支持不同极化方式
- ✅ 向量化计算

## 文档

详细文档请参阅：`docs/models/P528_航空传播.md`

## 参考文献

ITU-R P.528-5 (2019): "Propagation curves for aeronautical mobile and radionavigation services using the VHF, UHF and SHF bands"
