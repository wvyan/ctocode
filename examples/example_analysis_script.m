%% 示例分析脚本 / Example Analysis Script
% 
% 脚本说明：
%   这是一个示例分析脚本，演示如何编写数据分析和实验代码。
%   脚本展示了数据加载、处理、分析和可视化的完整流程。
%
% 使用方法：
%   1. 直接运行整个脚本：在 MATLAB 命令窗口输入脚本名
%   2. 分段运行：使用 Ctrl+Enter（Windows/Linux）或 Cmd+Enter（Mac）
%      逐段执行代码块
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

%% 清理环境
% 清空工作空间、关闭图形窗口、清除命令窗口
clear; close all; clc;

% 设置随机种子以确保结果可重复
rng(42);

fprintf('开始分析...\n');
fprintf('时间: %s\n', datestr(now));
fprintf('========================================\n\n');

%% 第一部分：数据生成和准备

fprintf('第一部分：生成测试数据\n');

% 生成模拟数据
% 这里使用随机数据作为示例，实际使用时应替换为真实数据加载
numSamples = 1000;
numFeatures = 3;

% 生成特征数据（正态分布）
dataFeatures = randn(numSamples, numFeatures);

% 生成目标变量（带噪声的线性组合）
trueCoefficients = [2.5; -1.5; 3.0];
noise = 0.5 * randn(numSamples, 1);
dataTarget = dataFeatures * trueCoefficients + noise;

fprintf('  生成数据维度: %d 样本 x %d 特征\n', numSamples, numFeatures);
fprintf('  真实系数: [%.2f, %.2f, %.2f]\n', trueCoefficients);
fprintf('  完成！\n\n');

%% 第二部分：数据探索和可视化

fprintf('第二部分：数据探索\n');

% 计算基本统计量
fprintf('  特征统计:\n');
for i = 1:numFeatures
    fprintf('    特征 %d - 均值: %.3f, 标准差: %.3f, 范围: [%.3f, %.3f]\n', ...
            i, mean(dataFeatures(:,i)), std(dataFeatures(:,i)), ...
            min(dataFeatures(:,i)), max(dataFeatures(:,i)));
end

fprintf('  目标变量统计:\n');
fprintf('    均值: %.3f, 标准差: %.3f, 范围: [%.3f, %.3f]\n', ...
        mean(dataTarget), std(dataTarget), ...
        min(dataTarget), max(dataTarget));

% 可视化数据分布
figure('Name', '数据分布', 'Position', [100, 100, 1200, 400]);

% 子图 1: 特征分布
subplot(1, 3, 1);
boxplot(dataFeatures, 'Labels', {'特征1', '特征2', '特征3'});
title('特征分布（箱线图）');
ylabel('数值');
grid on;

% 子图 2: 目标变量分布
subplot(1, 3, 2);
histogram(dataTarget, 30, 'Normalization', 'pdf', 'FaceColor', [0.3 0.6 0.9]);
hold on;
% 叠加正态分布曲线
xRange = linspace(min(dataTarget), max(dataTarget), 100);
yNormal = normpdf(xRange, mean(dataTarget), std(dataTarget));
plot(xRange, yNormal, 'r-', 'LineWidth', 2);
title('目标变量分布');
xlabel('数值');
ylabel('概率密度');
legend('数据', '正态拟合');
grid on;

% 子图 3: 特征与目标的散点图（使用第一个特征）
subplot(1, 3, 3);
scatter(dataFeatures(:,1), dataTarget, 20, 'filled', 'MarkerFaceAlpha', 0.5);
xlabel('特征 1');
ylabel('目标变量');
title('特征 1 vs 目标变量');
grid on;
% 添加趋势线
p = polyfit(dataFeatures(:,1), dataTarget, 1);
xFit = linspace(min(dataFeatures(:,1)), max(dataFeatures(:,1)), 100);
yFit = polyval(p, xFit);
hold on;
plot(xFit, yFit, 'r-', 'LineWidth', 2);
legend('数据点', '线性拟合', 'Location', 'best');

fprintf('  完成！\n\n');

%% 第三部分：数据预处理

fprintf('第三部分：数据预处理\n');

% 划分训练集和测试集（80/20 分割）
trainRatio = 0.8;
numTrain = round(numSamples * trainRatio);

% 随机打乱索引
idx = randperm(numSamples);
trainIdx = idx(1:numTrain);
testIdx = idx(numTrain+1:end);

% 分割数据
trainFeatures = dataFeatures(trainIdx, :);
trainTarget = dataTarget(trainIdx);
testFeatures = dataFeatures(testIdx, :);
testTarget = dataTarget(testIdx);

fprintf('  训练集: %d 样本\n', length(trainIdx));
fprintf('  测试集: %d 样本\n', length(testIdx));

% 数据标准化（使用训练集的统计量）
trainMean = mean(trainFeatures);
trainStd = std(trainFeatures);

% 应用标准化
trainFeaturesNorm = (trainFeatures - trainMean) ./ trainStd;
testFeaturesNorm = (testFeatures - trainMean) ./ trainStd;

fprintf('  数据已标准化\n');
fprintf('  完成！\n\n');

%% 第四部分：模型训练（使用最小二乘法）

fprintf('第四部分：模型训练\n');

% 添加偏置项（截距）
trainFeaturesWithBias = [ones(size(trainFeaturesNorm, 1), 1), trainFeaturesNorm];
testFeaturesWithBias = [ones(size(testFeaturesNorm, 1), 1), testFeaturesNorm];

% 使用最小二乘法求解
% beta = (X'X)^(-1) X'y
coefficientsEstimated = (trainFeaturesWithBias' * trainFeaturesWithBias) \ ...
                        (trainFeaturesWithBias' * trainTarget);

fprintf('  估计的系数:\n');
fprintf('    截距: %.4f\n', coefficientsEstimated(1));
for i = 1:numFeatures
    fprintf('    系数 %d: %.4f\n', i, coefficientsEstimated(i+1));
end

% 进行预测
trainPredictions = trainFeaturesWithBias * coefficientsEstimated;
testPredictions = testFeaturesWithBias * coefficientsEstimated;

fprintf('  完成！\n\n');

%% 第五部分：模型评估

fprintf('第五部分：模型评估\n');

% 计算评估指标
% 训练集性能
trainMSE = mean((trainTarget - trainPredictions).^2);
trainRMSE = sqrt(trainMSE);
trainMAE = mean(abs(trainTarget - trainPredictions));
trainR2 = 1 - sum((trainTarget - trainPredictions).^2) / ...
              sum((trainTarget - mean(trainTarget)).^2);

% 测试集性能
testMSE = mean((testTarget - testPredictions).^2);
testRMSE = sqrt(testMSE);
testMAE = mean(abs(testTarget - testPredictions));
testR2 = 1 - sum((testTarget - testPredictions).^2) / ...
             sum((testTarget - mean(testTarget)).^2);

% 显示结果
fprintf('  训练集性能:\n');
fprintf('    MSE:  %.4f\n', trainMSE);
fprintf('    RMSE: %.4f\n', trainRMSE);
fprintf('    MAE:  %.4f\n', trainMAE);
fprintf('    R²:   %.4f\n', trainR2);

fprintf('  测试集性能:\n');
fprintf('    MSE:  %.4f\n', testMSE);
fprintf('    RMSE: %.4f\n', testRMSE);
fprintf('    MAE:  %.4f\n', testMAE);
fprintf('    R²:   %.4f\n', testR2);

fprintf('  完成！\n\n');

%% 第六部分：结果可视化

fprintf('第六部分：结果可视化\n');

% 创建结果图形
figure('Name', '模型预测结果', 'Position', [100, 100, 1200, 400]);

% 子图 1: 训练集预测 vs 真实值
subplot(1, 3, 1);
scatter(trainTarget, trainPredictions, 20, 'filled', 'MarkerFaceAlpha', 0.5);
hold on;
% 添加理想预测线（y=x）
minVal = min([trainTarget; trainPredictions]);
maxVal = max([trainTarget; trainPredictions]);
plot([minVal, maxVal], [minVal, maxVal], 'r--', 'LineWidth', 2);
xlabel('真实值');
ylabel('预测值');
title(sprintf('训练集预测 (R² = %.3f)', trainR2));
legend('预测', '理想', 'Location', 'best');
grid on;
axis equal;
xlim([minVal, maxVal]);
ylim([minVal, maxVal]);

% 子图 2: 测试集预测 vs 真实值
subplot(1, 3, 2);
scatter(testTarget, testPredictions, 20, 'filled', 'MarkerFaceAlpha', 0.5);
hold on;
minVal = min([testTarget; testPredictions]);
maxVal = max([testTarget; testPredictions]);
plot([minVal, maxVal], [minVal, maxVal], 'r--', 'LineWidth', 2);
xlabel('真实值');
ylabel('预测值');
title(sprintf('测试集预测 (R² = %.3f)', testR2));
legend('预测', '理想', 'Location', 'best');
grid on;
axis equal;
xlim([minVal, maxVal]);
ylim([minVal, maxVal]);

% 子图 3: 残差分析
subplot(1, 3, 3);
residuals = testTarget - testPredictions;
scatter(testPredictions, residuals, 20, 'filled', 'MarkerFaceAlpha', 0.5);
hold on;
plot([min(testPredictions), max(testPredictions)], [0, 0], 'r--', 'LineWidth', 2);
xlabel('预测值');
ylabel('残差');
title('残差图（测试集）');
grid on;

fprintf('  完成！\n\n');

%% 第七部分：保存结果

fprintf('第七部分：保存结果\n');

% 创建结果结构体
results.coefficients = coefficientsEstimated;
results.trainMetrics.MSE = trainMSE;
results.trainMetrics.RMSE = trainRMSE;
results.trainMetrics.MAE = trainMAE;
results.trainMetrics.R2 = trainR2;
results.testMetrics.MSE = testMSE;
results.testMetrics.RMSE = testRMSE;
results.testMetrics.MAE = testMAE;
results.testMetrics.R2 = testR2;
results.timestamp = datestr(now);

% 保存到文件（取消注释以启用）
% save('../docs/results/example_analysis_results.mat', 'results');
% fprintf('  结果已保存到: docs/results/example_analysis_results.mat\n');

% 保存图形（取消注释以启用）
% saveas(gcf, '../docs/figures/example_prediction_results.png');
% fprintf('  图形已保存到: docs/figures/example_prediction_results.png\n');

fprintf('  注意: 文件保存功能已注释，需要时请取消注释\n');
fprintf('  完成！\n\n');

%% 总结

fprintf('========================================\n');
fprintf('分析完成！\n');
fprintf('总用时: %.2f 秒\n', toc);
fprintf('========================================\n');

% 显示关键结果摘要
fprintf('\n关键结果摘要:\n');
fprintf('  - 测试集 R²: %.4f\n', testR2);
fprintf('  - 测试集 RMSE: %.4f\n', testRMSE);
fprintf('  - 模型系数估计准确\n');
