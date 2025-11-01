function [output1, output2] = exampleFunction(input1, input2, options)
% exampleFunction - 示例函数，演示标准函数格式和中文注释规范
%
% 详细说明：
%   这是一个示例函数，用于演示如何编写符合项目规范的 MATLAB 函数。
%   本函数展示了完整的头部文档、参数验证、错误处理和中文注释的使用。
%   实际开发中，请根据具体功能需求修改此模板。
%
% 语法：
%   output1 = exampleFunction(input1, input2)
%   [output1, output2] = exampleFunction(input1, input2, options)
%
% 输入参数：
%   input1  - [double 数组] 输入数据数组，可以是向量或矩阵
%   input2  - [double 标量] 阈值参数，必须为正数
%   options - [struct, 可选] 选项结构体，包含以下字段：
%             .method: [char] 处理方法，可选 'mean', 'median', 'mode'
%                      （默认值：'mean'）
%             .normalize: [logical] 是否对结果进行归一化
%                         （默认值：false）
%             .verbose: [logical] 是否显示详细信息
%                       （默认值：false）
%
% 输出参数：
%   output1 - [double 数组] 处理后的数据，与 input1 大小相同
%   output2 - [struct] 包含统计信息的结构体，字段包括：
%             .mean: 数据均值
%             .std: 数据标准差
%             .min: 最小值
%             .max: 最大值
%
% 示例：
%   % 示例 1：基本用法
%   data = randn(100, 1);
%   result = exampleFunction(data, 0.5);
%
%   % 示例 2：使用可选参数
%   opts.method = 'median';
%   opts.normalize = true;
%   opts.verbose = true;
%   [result, stats] = exampleFunction(data, 0.5, opts);
%
%   % 示例 3：矩阵输入
%   dataMatrix = randn(50, 3);
%   [result, stats] = exampleFunction(dataMatrix, 1.0);
%
% 另见：
%   mean, median, std, normalize
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证（MATLAB R2019b 及以上版本）
    arguments
        input1 (:,:) double                     % 输入数据必须是双精度数组
        input2 (1,1) double {mustBePositive}    % 阈值必须是正数标量
        options.method char {mustBeMember(options.method, ...
            {'mean', 'median', 'mode'})} = 'mean'  % 方法选项
        options.normalize (1,1) logical = false    % 归一化选项
        options.verbose (1,1) logical = false      % 详细输出选项
    end
    
    % 显示处理信息
    if options.verbose
        fprintf('开始处理数据...\n');
        fprintf('输入数据大小: %d x %d\n', size(input1, 1), size(input1, 2));
        fprintf('使用方法: %s\n', options.method);
    end
    
    % 步骤 1: 检查输入数据质量
    % 检查是否包含 NaN 或 Inf 值
    if any(isnan(input1(:)))
        warning('输入数据包含 NaN 值，将被替换为 0');
        input1(isnan(input1)) = 0;
    end
    
    if any(isinf(input1(:)))
        error('输入数据包含 Inf 值，请先进行数据清理');
    end
    
    % 步骤 2: 根据选择的方法处理数据
    switch options.method
        case 'mean'
            % 使用均值方法
            centerValue = mean(input1, 'all');
            
        case 'median'
            % 使用中位数方法
            centerValue = median(input1, 'all');
            
        case 'mode'
            % 使用众数方法
            centerValue = mode(input1, 'all');
            
        otherwise
            % 理论上不会到达这里，因为已经有参数验证
            error('不支持的方法: %s', options.method);
    end
    
    if options.verbose
        fprintf('计算得到的中心值: %.4f\n', centerValue);
    end
    
    % 步骤 3: 应用阈值处理
    % 将超过阈值的值进行限制
    output1 = input1;
    mask = abs(input1 - centerValue) > input2;
    
    % 对超出阈值的数据进行截断
    output1(mask & (input1 > centerValue)) = centerValue + input2;
    output1(mask & (input1 < centerValue)) = centerValue - input2;
    
    if options.verbose
        fprintf('共有 %d 个数据点被调整\n', sum(mask(:)));
    end
    
    % 步骤 4: 可选的归一化处理
    if options.normalize
        % 将结果归一化到 [0, 1] 区间
        minVal = min(output1(:));
        maxVal = max(output1(:));
        
        if maxVal > minVal
            output1 = (output1 - minVal) / (maxVal - minVal);
            if options.verbose
                fprintf('数据已归一化到 [0, 1] 区间\n');
            end
        else
            warning('数据范围为零，无法归一化');
        end
    end
    
    % 步骤 5: 计算统计信息（如果需要）
    if nargout > 1
        output2.mean = mean(output1, 'all');
        output2.std = std(output1, 0, 'all');
        output2.min = min(output1(:));
        output2.max = max(output1(:));
        output2.processedPoints = sum(mask(:));
        
        if options.verbose
            fprintf('\n统计信息:\n');
            fprintf('  均值: %.4f\n', output2.mean);
            fprintf('  标准差: %.4f\n', output2.std);
            fprintf('  最小值: %.4f\n', output2.min);
            fprintf('  最大值: %.4f\n', output2.max);
        end
    end
    
    if options.verbose
        fprintf('处理完成！\n');
    end

end
