# ITU-R P.1546 点对区域预测模型实现

## 概述

本实现提供了 ITU-R P.1546 建议书中定义的点对区域传播预测方法，适用于 30-3000 MHz 频段的陆地移动和广播业务规划。

## 文件组成

### 主函数
- **P1546_point_to_area.m** - 主预测函数
  - 实现完整的 P.1546 预测算法
  - 支持多种修正因子和环境类型
  - 包含详细的中文文档和参数验证

### 数据文件
- **data/P1546_field_strength_land.mat** - 陆地路径场强数据
  - 包含标称场强曲线
  - 三个频率点：100, 600, 2000 MHz
  - 八个天线高度：10, 20, 37.5, 75, 150, 300, 600, 1200 m
  - 32个距离点：1-1000 km

## 使用方法

### 基本用法

```matlab
% 添加路径
addpath('matlab/functions');

% 基本预测
frequency = 900;  % MHz
distance = 10;    % km
h1 = 30;          % 发射天线高度 (m)
h2 = 1.5;         % 接收天线高度 (m)

E = P1546_point_to_area(frequency, distance, h1, h2);
fprintf('预测场强: %.2f dB(μV/m)\n', E);
```

### 高级用法

```matlab
% 指定环境和修正参数
opts.clutter_type = 'Urban';           % 城市环境
opts.time_percentage = 10;              % 10% 时间百分比
opts.location_percentage = 90;          % 90% 位置百分比
opts.effective_height = 45;             % 有效天线高度
opts.terrain_slope = -0.5;              % 地形起伏角

[E, info] = P1546_point_to_area(frequency, distance, h1, h2, opts);

% 查看详细信息
fprintf('基本场强: %.2f dB\n', info.E_basic);
fprintf('杂波损耗: %.2f dB\n', info.clutter_loss);
```

### 批量计算

```matlab
% 计算多个距离点
distances = 1:1:50;
E = P1546_point_to_area(900, distances, 30, 1.5);

% 绘制覆盖曲线
plot(distances, E);
xlabel('距离 (km)');
ylabel('场强 (dB(μV/m))');
```

## 输入参数

| 参数 | 类型 | 范围 | 说明 |
|------|------|------|------|
| frequency | double | 30-3000 MHz | 工作频率 |
| distance | double | 0.1-1000 km | 传播距离 |
| h1 | double | 10-1200 m | 发射天线高度 |
| h2 | double | >0 m | 接收天线高度（默认10m） |

## 可选参数

| 参数 | 可选值 | 默认值 | 说明 |
|------|--------|--------|------|
| path_type | 'Land', 'ColdSea', 'WarmSea' | 'Land' | 路径类型 |
| clutter_type | 'Urban', 'Suburban', 'Rural', 'Open' | 'Rural' | 杂波类型 |
| time_percentage | 1-50 % | 50 | 时间百分比 |
| location_percentage | 1-99 % | 50 | 位置百分比 |
| effective_height | >0 m | h1 | 有效天线高度 |
| terrain_slope | -10 到 10 度 | 0 | 地形起伏角 |

## 输出

### 基本输出
- **E_total** - 预测场强 (dB(μV/m))

### 详细信息（可选）
- **info.E_basic** - 基本场强
- **info.correction_heff** - 有效高度修正
- **info.correction_h2** - 接收高度修正
- **info.correction_terrain** - 地形修正
- **info.clutter_loss** - 杂波损耗
- **info.correction_time** - 时间百分比修正
- **info.correction_location** - 位置百分比修正

## 测试

运行单元测试：

```matlab
runtests('matlab/tests/test_P1546_point_to_area')
```

## 示例

查看完整示例：

```matlab
run('examples/P1546_usage_example.m')
```

示例包括：
1. 城市环境 GSM 900 MHz 基站覆盖预测
2. 郊区环境 FM 广播覆盖预测
3. 多频率对比分析
4. 天线高度影响分析
5. 地形和杂波影响对比
6. 覆盖区域热力图生成

## 文档

详细技术文档：`docs/models/P1546_点对区域预测.md`

内容包括：
- 模型原理和适用范围
- 计算流程和数学公式
- 修正因子说明
- 参考文献

## 注意事项

1. **频率范围**：模型最准确的频率范围是 30-3000 MHz
2. **距离范围**：短距离（<1 km）和超远距离（>1000 km）结果可能不够准确
3. **数据插值**：在标称频率和高度之间使用对数插值
4. **修正因子**：所有修正以 dB 为单位累加
5. **不确定性**：实际预测精度取决于地形、环境等因素

## 局限性

- 海上路径（ColdSea, WarmSea）当前使用陆地数据近似
- 不包含建筑物绕射的详细模型
- 不考虑大气折射和对流层散射
- 超出标称参数范围时使用外推（精度降低）

## 参考文献

1. ITU-R P.1546-6: Method for point-to-area predictions for terrestrial services in the frequency range 30 MHz to 4000 MHz
2. ITU-R Recommendation P.1546 Annexes 1-7

## 版本历史

- v1.0 (2024-11-01) - 初始实现
  - 基本预测功能
  - 陆地路径数据
  - 所有主要修正因子
  - 完整测试和示例

## 联系方式

如有问题或建议，请提交 Issue 或 Pull Request。
