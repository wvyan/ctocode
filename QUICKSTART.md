# 快速入门指南 / Quick Start Guide

本指南将帮助你在5分钟内开始使用电波传播模型库。

This guide will help you start using the radio wave propagation model library in 5 minutes.

## 1. 安装 / Installation

```bash
# 克隆项目
git clone <repository-url>
cd <repository-name>
```

## 2. 配置MATLAB / Configure MATLAB

在MATLAB中运行：

Run in MATLAB:

```matlab
% 添加项目路径
addpath(genpath('matlab'));
savepath;

% 验证安装
which freeSpacePathLoss
% 应该显示函数路径
```

## 3. 第一个计算 / First Calculation

```matlab
% 计算900 MHz、1公里处的自由空间损耗
loss = freeSpacePathLoss(1, 900);
fprintf('路径损耗: %.2f dB\n', loss);
```

**输出：** `路径损耗: 91.53 dB`

## 4. 绘制路径损耗曲线 / Plot Path Loss Curve

```matlab
% 计算不同距离的损耗
distances = 0.1:0.1:10;  % 0.1到10公里
losses = freeSpacePathLoss(distances, 900);

% 绘图
figure;
plot(distances, losses, 'b-', 'LineWidth', 2);
grid on;
xlabel('距离 (km)');
ylabel('路径损耗 (dB)');
title('自由空间路径损耗 @ 900 MHz');
```

## 5. 对比多个模型 / Compare Multiple Models

```matlab
% 定义参数
d = 1:0.5:10;
f = 900;
ht = 30;   % 基站高度
hr = 1.5;  % 移动台高度

% 计算不同模型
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

## 6. 使用模型选择工具 / Use Model Selection Tool

```matlab
% 定义场景
params.frequency = 1800;
params.distance = 1:10;
params.environment = 'urban';
params.txHeight = 30;
params.rxHeight = 1.5;

% 获取推荐
rec = modelSelectionTool(params);
```

**输出示例：**
```
推荐模型：COST 231-Hata模型
理由：COST 231-Hata模型是Hata模型的高频扩展版本，特别适用于 1800 MHz 频段...
```

## 7. 运行完整示例 / Run Complete Examples

```matlab
% 运行综合示例（包含6个场景）
cd examples
example_usage
```

## 8. 运行测试 / Run Tests

```matlab
% 运行所有测试验证安装
cd matlab/tests
test_all_models
```

**预期输出：**
```
通过：7/7
失败：0/7
所有测试通过！✓
```

## 可用的模型 / Available Models

| 模型 | 函数名 | 适用场景 |
|-----|--------|---------|
| 自由空间 | `freeSpacePathLoss` | 视距传播 |
| 双射线 | `twoRayModel` | 地面移动通信 |
| Okumura-Hata | `okumuraHataModel` | 城市蜂窝网络（150-1500 MHz） |
| COST 231-Hata | `cost231HataModel` | 高频蜂窝网络（1500-2000 MHz） |
| Log-Distance | `logDistanceModel` | 通用环境（可标定） |

## 主要功能 / Key Features

- ✅ **5种经典模型** - 覆盖主要应用场景
- ✅ **智能选择** - 自动推荐最合适的模型
- ✅ **可视化分析** - 一键生成对比图表
- ✅ **完整文档** - 中文注释和详细说明
- ✅ **测试验证** - 确保计算准确性

## 下一步 / Next Steps

1. **查看详细文档**
   - 阅读 [综合研究报告](docs/电波传播模型研究报告.md)
   - 了解模型理论和选择指南

2. **运行分析工具**
   ```matlab
   cd matlab/analysis
   compareModels  % 生成完整的对比分析
   ```

3. **学习编码规范**
   - 查看 [CONTRIBUTING.md](CONTRIBUTING.md)
   - 了解如何添加新模型

4. **探索高级功能**
   - 使用阴影衰落模拟
   - 自定义路径损耗指数
   - 批量场景分析

## 常见问题 / FAQ

**Q: 需要哪个MATLAB版本？**  
A: 最低 R2019b（支持arguments块），推荐 R2020a+

**Q: 需要额外的工具箱吗？**  
A: 不需要，基础MATLAB即可运行所有功能

**Q: 如何选择合适的模型？**  
A: 使用 `modelSelectionTool` 函数自动推荐，或查看[模型选择指南](docs/电波传播模型研究报告.md#模型选择指南)

**Q: 计算结果准确吗？**  
A: 所有模型都基于经典理论和实测数据，在推荐参数范围内精度可靠

## 获取帮助 / Get Help

- 查看函数文档：`help functionName`
- 查看项目README：[README.md](README.md)
- 提交Issue：GitHub Issues
- 查看示例：`examples/` 目录

---

**开始探索吧！/ Start exploring!** 🚀

如有问题，请参考完整文档或提交Issue。
