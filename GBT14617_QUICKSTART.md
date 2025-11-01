# GB/T 14617 短波传播预测 - 快速开始指南

## 简介

本指南帮助您快速开始使用 GB/T 14617 短波传播预测模型。

## 前置要求

- MATLAB R2019b 或更高版本
- 无需额外工具箱

## 安装

1. 克隆或下载项目代码
2. 在 MATLAB 中添加路径：

```matlab
addpath(genpath('matlab'));
savepath;  % 可选：保存路径设置
```

## 5 分钟快速入门

### 1. 基本预测

```matlab
% 定义发射点（北京）
tx.lat = 39.9;
tx.lon = 116.4;

% 定义接收点（上海）
rx.lat = 31.2;
rx.lon = 121.5;

% 定义工作频率
freq = 10.0;  % MHz

% 定义时间（UTC）
dt.year = 2024;
dt.month = 1;
dt.day = 15;
dt.hour = 4;  % UTC 04:00 = 北京时间 12:00

% 定义太阳活动
solar.SSN = 80;  % 中等太阳活动

% 执行预测
results = gbt14617_shortwave(tx, rx, freq, dt, solar);

% 查看关键结果
fprintf('距离: %.0f km\n', results.pathInfo.distance);
fprintf('MUF: %.2f MHz\n', results.ionospheric.MUF);
fprintf('FOT: %.2f MHz\n', results.ionospheric.FOT);
fprintf('LOF: %.2f MHz\n', results.ionospheric.LOF);
fprintf('信噪比: %.1f dB\n', results.performance.SNR);
fprintf('可用度: %.0f%%\n', results.performance.availability * 100);
```

### 2. 频率扫描

```matlab
% 扫描多个频率
freqs = 5:1:20;  % 5-20 MHz

results = gbt14617_shortwave(tx, rx, freqs, dt, solar);

% 找出最佳频率
for i = 1:length(freqs)
    avail(i) = results.performance{i}.availability;
end
[~, bestIdx] = max(avail);
fprintf('推荐频率: %.0f MHz\n', freqs(bestIdx));
```

### 3. 运行完整示例

```matlab
% 运行示例脚本（生成可视化图形）
cd examples
GBT14617_usage_example
```

## 常见使用场景

### 场景 1：通信链路设计

```matlab
% 1. 确定链路参数
tx.lat = 40.0; tx.lon = 116.0;
rx.lat = 35.0; rx.lon = 140.0;  % 北京到东京
solar.SSN = 100;  % 高太阳活动

% 2. 扫描频率范围
freqs = 10:0.5:25;
results = gbt14617_shortwave(tx, rx, freqs, dt, solar);

% 3. 选择可用频率
usable_freqs = [];
for i = 1:length(freqs)
    if results.performance{i}.usable
        usable_freqs = [usable_freqs, freqs(i)];
    end
end

fprintf('可用频率范围: %.1f - %.1f MHz\n', ...
    min(usable_freqs), max(usable_freqs));
```

### 场景 2：24 小时覆盖分析

```matlab
% 分析一天中的传播特性
freq = 12.0;  % 固定频率
hours = 0:23;

for h = 1:length(hours)
    dt_h = dt;
    dt_h.hour = hours(h);
    res = gbt14617_shortwave(tx, rx, freq, dt_h, solar);
    
    muf_24h(h) = res.ionospheric.MUF;
    snr_24h(h) = res.performance.SNR;
end

% 绘图
figure;
subplot(2,1,1);
plot(hours, muf_24h, 'LineWidth', 2);
ylabel('MUF (MHz)');
grid on;

subplot(2,1,2);
plot(hours, snr_24h, 'LineWidth', 2);
xlabel('UTC 时间 (小时)');
ylabel('信噪比 (dB)');
grid on;
```

### 场景 3：比较不同系统参数

```matlab
freq = 15.0;

% 低功率系统
opts1.txPower = 0;   % 1W (0 dBW)
opts1.txGain = 0;
results1 = gbt14617_shortwave(tx, rx, freq, dt, solar, opts1);

% 高功率系统
opts2.txPower = 20;  % 100W (20 dBW)
opts2.txGain = 10;   % 10 dBi
results2 = gbt14617_shortwave(tx, rx, freq, dt, solar, opts2);

fprintf('低功率 SNR: %.1f dB\n', results1.performance.SNR);
fprintf('高功率 SNR: %.1f dB\n', results2.performance.SNR);
fprintf('改善: %.1f dB\n', ...
    results2.performance.SNR - results1.performance.SNR);
```

## 输出参数说明

### results 结构体

```matlab
results.pathInfo          % 路径信息
    .distance             % 大圆距离 (km)
    .azimuth              % 方位角 (度)
    .midpoint             % 中点坐标
    .hops                 % 跳数

results.ionospheric       % 电离层参数
    .f0F2                 % F2 层临界频率 (MHz)
    .virtualHeight        % 虚高 (km)
    .MUF                  % 最高可用频率 (MHz)
    .FOT                  % 最佳工作频率 (MHz)
    .LOF                  % 最低可用频率 (MHz)

results.propagation       % 传播特性
    .freeSpaceLoss        % 自由空间损耗 (dB)
    .absorptionLoss       % 吸收损耗 (dB)
    .totalLoss            % 总损耗 (dB)

results.performance       % 性能指标
    .fieldStrength        % 场强 (dBµV/m)
    .SNR                  % 信噪比 (dB)
    .availability         % 可用度 (0-1)
    .usable               % 是否可用 (logical)

results.warnings          % 警告信息 (cell array)
```

## 运行测试

```matlab
% 运行所有测试
runtests('test_gbt14617_shortwave')

% 运行特定测试
runtests('test_gbt14617_shortwave/testBasicFunctionality')
```

## 常见问题

### Q1: 如何选择太阳活动参数？

**A**: 可以使用以下方法：
- 访问 [NOAA Space Weather](https://www.swpc.noaa.gov/) 获取实时 SSN
- 访问 [Solar Flux Data](https://spaceweather.gc.ca/forecast-prevision/solar-solaire/solarflux/sx-en.php) 获取 F10.7
- 对于规划，可以使用典型值：
  - 太阳活动低年：SSN = 20
  - 太阳活动中年：SSN = 80
  - 太阳活动高年：SSN = 150

### Q2: 为什么预测的频率不可用？

**A**: 可能的原因：
- 频率超过 MUF（信号穿透电离层）
- 频率低于 LOF（吸收损耗过大）
- 信噪比低于 10 dB
- 查看 `results.warnings` 了解具体原因

### Q3: 如何提高链路性能？

**A**: 可以考虑：
- 增加发射功率（`options.txPower`）
- 使用定向天线（`options.txGain`, `options.rxGain`）
- 选择最佳工作频率（接近 FOT）
- 避开磁暴期间
- 选择合适的通信时间

### Q4: 预测精度如何？

**A**: 预测精度取决于多个因素：
- 太阳活动参数的准确性
- 电离层状态（宁静期精度较高）
- 地理位置（中纬度精度较高）
- 传播距离（短距离精度较高）

通常情况下：
- MUF 预测误差：±15%
- 传播损耗误差：±10 dB
- 极区和磁暴期精度降低

### Q5: 支持哪些传播距离？

**A**: 
- 推荐范围：100-10000 km
- 短距离（< 100 km）：可能不适用电离层模型
- 长距离（> 10000 km）：预测精度降低
- 超长距离会收到警告信息

## 更多资源

- **详细文档**: `docs/models/GBT14617_短波传播标准.md`
- **函数文档**: `matlab/functions/gbt14617_shortwave.m`
- **完整示例**: `examples/GBT14617_usage_example.m`
- **测试代码**: `matlab/tests/test_gbt14617_shortwave.m`
- **实施总结**: `GBT14617_IMPLEMENTATION_SUMMARY.md`

## 技术支持

如有问题或建议，请：
- 查看文档和示例代码
- 运行测试验证环境
- 提交 Issue 或 Pull Request

## 参考标准

- GB/T 14617-1993《短波天线与传播预测方法》
- ITU-R P.533《短波电路性能预测方法》

---

**祝使用愉快！**
