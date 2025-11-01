# ITU-R 传播模型文档 / ITU-R Propagation Models Documentation

本目录包含已实现的ITU-R传播模型的详细文档。

This directory contains detailed documentation for implemented ITU-R propagation models.

## 已实现模型 / Implemented Models

### P.618 - 地空通信传播预测
**文档**: [P618_地空通信.md](P618_地空通信.md)  
**函数**: `matlab/functions/P618_earth_space.m`  
**测试**: `matlab/tests/test_P618_earth_space.m`  
**示例**: `examples/P618_link_budget_example.m`

**功能简介**:
- 地球-空间路径总衰减计算
- 气体衰减(基于P.676)
- 云雾衰减(基于P.840)
- 降雨衰减(基于P.838)
- 对流层闪烁效应
- 时间百分比统计建模

**适用范围**:
- 频率: 1-50 GHz
- 仰角: 5-90°
- 应用: 卫星通信链路预算

---

## 模型间关系 / Model Relationships

P.618是一个综合性模型,调用或参考以下子模型:
- **P.676**: 大气气体衰减
- **P.838**: 降雨比衰减系数
- **P.840**: 云雾衰减
- **P.837**: 降雨率统计
- **P.839**: 雨高模型
- **P.836**: 水汽含量
- **P.835**: 标准大气

## 使用指南 / Usage Guide

### 基本用法

```matlab
% 添加路径
addpath(genpath('matlab'));

% 定义参数
frequency = 12;      % GHz
elevation = 30;      % 度
latitude = 35;       % 度
longitude = 120;     % 度
height = 100;        % 米
timePercent = 0.01;  % %

% 计算衰减
[A_total, components] = P618_earth_space(frequency, elevation, ...
                                         latitude, longitude, ...
                                         height, timePercent);

fprintf('总衰减: %.2f dB\n', A_total);
fprintf('降雨衰减: %.2f dB\n', components.rain);
```

### 完整示例

运行完整的链路预算示例:

```matlab
run('examples/P618_link_budget_example.m')
```

### 运行测试

验证模型实现:

```matlab
runtests('matlab/tests/test_P618_earth_space.m')
```

## 参考文献 / References

1. ITU-R P.618-13 (2017): "Propagation data and prediction methods required for the design of Earth-space telecommunication systems"
2. ITU-R P.676-12 (2019): "Attenuation by atmospheric gases and related effects"
3. ITU-R P.838-3 (2005): "Specific attenuation model for rain for use in prediction methods"
4. ITU-R P.840-8 (2019): "Attenuation due to clouds and fog"

## 贡献 / Contributing

如需添加新的传播模型或改进现有模型,请参考 [CONTRIBUTING.md](../../CONTRIBUTING.md)。

For adding new propagation models or improving existing ones, please refer to [CONTRIBUTING.md](../../CONTRIBUTING.md).

## 更新日志 / Change Log

### 2024-11-01
- 添加 P.618 地空通信传播预测模型
- 包含完整的文档、实现、测试和示例
