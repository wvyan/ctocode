# 文档目录 / Documentation Directory

本目录包含项目的所有文档、模型、图表和结果文件。

This directory contains all project documentation, models, figures, and result files.

## 子目录说明 / Subdirectory Description

### models/
存储训练好的模型文件、模型参数和配置。

Stores trained model files, model parameters, and configurations.

**示例文件 / Example files:**
- `trained_model.mat` - 训练好的模型
- `model_params.mat` - 模型参数
- `config.json` - 模型配置

### figures/
存储生成的图表、可视化结果和图形文件。

Stores generated charts, visualization results, and graphic files.

**支持的格式 / Supported formats:**
- PNG, JPG, SVG - 栅格和矢量图形
- FIG - MATLAB 图形文件
- EPS, PDF - 出版质量图形

### results/
存储实验结果、数据输出和分析报告。

Stores experimental results, data outputs, and analysis reports.

**示例文件 / Example files:**
- `experiment_results.mat` - 实验结果数据
- `analysis_output.csv` - CSV 格式的分析输出
- `performance_metrics.txt` - 性能指标报告

## 使用说明 / Usage Guidelines

1. **版本控制 / Version Control**
   - 大型二进制文件（模型、数据）建议使用 Git LFS
   - Large binary files (models, data) should use Git LFS
   - 图形文件通常不纳入版本控制（已在 .gitignore 中配置）
   - Figure files are typically not version controlled (configured in .gitignore)

2. **文件命名 / File Naming**
   - 使用描述性的文件名 / Use descriptive filenames
   - 包含日期或版本号（如适用）/ Include dates or version numbers (if applicable)
   - 示例 / Example: `model_v1.0_20240101.mat`

3. **文档更新 / Documentation Updates**
   - 添加新结果时，更新相关的 README 或报告
   - When adding new results, update relevant README or reports
   - 保持文档与代码同步
   - Keep documentation in sync with code
