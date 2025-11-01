function recommendation = modelSelectionTool(params)
% modelSelectionTool - 电波传播模型选择决策工具
%
% 详细说明：
%   基于输入的场景参数，自动推荐最适合的电波传播模型。
%   该工具考虑频率、距离、环境类型、天线高度等因素，
%   提供量化评分和详细建议。
%
% 语法：
%   recommendation = modelSelectionTool(params)
%
% 输入参数：
%   params - [struct] 场景参数结构体，包含以下字段：
%            .frequency: [double] 频率，单位：MHz
%            .distance: [double 数组] 距离范围，单位：km
%            .environment: [char] 环境类型：'urban', 'suburban', 'rural', 'indoor', 'los'
%            .txHeight: [double, 可选] 基站天线高度，单位：m
%            .rxHeight: [double, 可选] 移动台天线高度，单位：m
%            .hasMeasurements: [logical, 可选] 是否有实测数据，默认：false
%
% 输出参数：
%   recommendation - [struct] 推荐结果结构体，包含以下字段：
%                    .primaryModel: [char] 首选模型名称
%                    .alternativeModels: [cell] 备选模型列表
%                    .scores: [struct] 各模型评分（0-100）
%                    .reasoning: [char] 推荐理由
%                    .warnings: [cell] 注意事项
%
% 示例：
%   % 示例 1：城市环境GSM 900
%   params.frequency = 900;
%   params.distance = 1:10;
%   params.environment = 'urban';
%   params.txHeight = 30;
%   params.rxHeight = 1.5;
%   rec = modelSelectionTool(params);
%   fprintf('推荐模型：%s\n', rec.primaryModel);
%   fprintf('理由：%s\n', rec.reasoning);
%
%   % 示例 2：室内环境
%   params.frequency = 2400;
%   params.distance = 0.01:0.01:0.1;
%   params.environment = 'indoor';
%   rec = modelSelectionTool(params);
%
% 另见：
%   compareModels
%
% 作者：项目团队
% 日期：2024-01-01
% 版本：1.0

    % 参数验证和默认值设置
    arguments
        params.frequency (1,1) double {mustBePositive}
        params.distance (:,:) double {mustBePositive}
        params.environment char
        params.txHeight (1,1) double {mustBePositive} = 30
        params.rxHeight (1,1) double {mustBePositive} = 1.5
        params.hasMeasurements (1,1) logical = false
    end
    
    % 初始化评分结构
    scores = struct();
    scores.freeSpace = 0;
    scores.twoRay = 0;
    scores.okumuraHata = 0;
    scores.cost231Hata = 0;
    scores.logDistance = 0;
    
    % 初始化警告列表
    warnings = {};
    
    % 获取距离范围
    minDist = min(params.distance);
    maxDist = max(params.distance);
    
    fprintf('==============================================\n');
    fprintf('电波传播模型选择工具\n');
    fprintf('==============================================\n\n');
    fprintf('输入参数：\n');
    fprintf('  频率：%d MHz\n', params.frequency);
    fprintf('  距离范围：%.3f - %.3f km\n', minDist, maxDist);
    fprintf('  环境类型：%s\n', params.environment);
    if isfield(params, 'txHeight')
        fprintf('  基站高度：%.1f m\n', params.txHeight);
    end
    if isfield(params, 'rxHeight')
        fprintf('  移动台高度：%.1f m\n', params.rxHeight);
    end
    fprintf('\n');
    
    %% 评分逻辑
    
    % 如果有实测数据，Log-Distance模型得高分
    if params.hasMeasurements
        scores.logDistance = scores.logDistance + 40;
    end
    
    % 根据环境类型评分
    switch lower(params.environment)
        case 'los'  % 视距传播
            scores.freeSpace = scores.freeSpace + 50;
            scores.twoRay = scores.twoRay + 40;
            scores.logDistance = scores.logDistance + 20;
            
        case 'urban'  % 城市环境
            if params.frequency >= 150 && params.frequency <= 1500
                scores.okumuraHata = scores.okumuraHata + 50;
            elseif params.frequency > 1500 && params.frequency <= 2000
                scores.cost231Hata = scores.cost231Hata + 50;
            end
            scores.twoRay = scores.twoRay + 30;
            scores.logDistance = scores.logDistance + 35;
            
        case 'suburban'  % 郊区环境
            if params.frequency >= 150 && params.frequency <= 1500
                scores.okumuraHata = scores.okumuraHata + 45;
            elseif params.frequency > 1500 && params.frequency <= 2000
                scores.cost231Hata = scores.cost231Hata + 45;
            end
            scores.twoRay = scores.twoRay + 40;
            scores.logDistance = scores.logDistance + 35;
            
        case 'rural'  % 农村环境
            if params.frequency >= 150 && params.frequency <= 1500
                scores.okumuraHata = scores.okumuraHata + 45;
            end
            scores.twoRay = scores.twoRay + 45;
            scores.logDistance = scores.logDistance + 30;
            
        case 'indoor'  % 室内环境
            scores.logDistance = scores.logDistance + 60;
            scores.freeSpace = scores.freeSpace + 20;
            warnings{end+1} = '室内环境建议使用实测数据标定Log-Distance模型参数';
            
        otherwise
            scores.logDistance = scores.logDistance + 30;
            warnings{end+1} = sprintf('未识别的环境类型：%s', params.environment);
    end
    
    % 根据距离范围评分
    if minDist >= 1 && maxDist <= 20
        % 1-20 km范围，Hata模型最适用
        scores.okumuraHata = scores.okumuraHata + 20;
        scores.cost231Hata = scores.cost231Hata + 20;
    end
    
    if minDist < 1
        % 小于1km，双射线或Log-Distance更合适
        scores.twoRay = scores.twoRay + 20;
        scores.logDistance = scores.logDistance + 20;
        if scores.okumuraHata > 0
            warnings{end+1} = 'Okumura-Hata模型在1km以下精度可能降低';
        end
    end
    
    if maxDist > 20
        % 大于20km，超出Hata模型范围
        scores.logDistance = scores.logDistance + 15;
        if scores.okumuraHata > 0 || scores.cost231Hata > 0
            warnings{end+1} = 'Hata系列模型在20km以上精度可能降低';
        end
    end
    
    % 根据频率范围评分
    if params.frequency >= 150 && params.frequency <= 1500
        scores.okumuraHata = scores.okumuraHata + 15;
    elseif params.frequency > 1500 && params.frequency <= 2000
        scores.cost231Hata = scores.cost231Hata + 15;
    else
        % 频率超出Hata系列模型范围
        scores.logDistance = scores.logDistance + 20;
        scores.freeSpace = scores.freeSpace + 10;
        scores.twoRay = scores.twoRay + 10;
        if params.frequency < 150 || params.frequency > 2000
            warnings{end+1} = sprintf('频率 %d MHz 超出Hata系列模型适用范围', params.frequency);
        end
    end
    
    % Log-Distance模型的通用性加分
    scores.logDistance = scores.logDistance + 15;
    
    %% 确定推荐模型
    
    % 转换为数组以便排序
    modelNames = {'freeSpace', 'twoRay', 'okumuraHata', 'cost231Hata', 'logDistance'};
    modelScores = [scores.freeSpace, scores.twoRay, scores.okumuraHata, ...
                   scores.cost231Hata, scores.logDistance];
    
    % 按评分排序
    [sortedScores, sortIdx] = sort(modelScores, 'descend');
    sortedNames = modelNames(sortIdx);
    
    % 确定首选模型和备选模型
    primaryModel = sortedNames{1};
    alternativeModels = sortedNames(2:end);
    
    % 生成推荐理由
    reasoning = generateReasoning(primaryModel, params);
    
    %% 构建输出结构
    
    recommendation.primaryModel = convertModelName(primaryModel);
    recommendation.alternativeModels = cellfun(@convertModelName, ...
                                               alternativeModels, ...
                                               'UniformOutput', false);
    recommendation.scores = scores;
    recommendation.reasoning = reasoning;
    recommendation.warnings = warnings;
    
    %% 显示结果
    
    fprintf('推荐结果：\n');
    fprintf('  首选模型：%s（评分：%d）\n', ...
            recommendation.primaryModel, sortedScores(1));
    fprintf('  备选模型：\n');
    for i = 1:length(recommendation.alternativeModels)
        fprintf('    %d. %s（评分：%d）\n', i, ...
                recommendation.alternativeModels{i}, sortedScores(i+1));
    end
    fprintf('\n推荐理由：\n  %s\n', reasoning);
    
    if ~isempty(warnings)
        fprintf('\n注意事项：\n');
        for i = 1:length(warnings)
            fprintf('  - %s\n', warnings{i});
        end
    end
    
    fprintf('\n==============================================\n');

end

%% 辅助函数

function fullName = convertModelName(shortName)
    % 将简短模型名称转换为完整名称
    switch shortName
        case 'freeSpace'
            fullName = '自由空间模型 (Free Space Path Loss)';
        case 'twoRay'
            fullName = '双射线模型 (Two-Ray Ground Reflection)';
        case 'okumuraHata'
            fullName = 'Okumura-Hata模型';
        case 'cost231Hata'
            fullName = 'COST 231-Hata模型';
        case 'logDistance'
            fullName = 'Log-Distance路径损耗模型';
        otherwise
            fullName = shortName;
    end
end

function reasoning = generateReasoning(modelName, params)
    % 生成推荐理由
    switch modelName
        case 'freeSpace'
            reasoning = sprintf('自由空间模型适用于视距传播环境，计算简单快速。' ...
                              '当前场景频率为 %d MHz，环境为 %s。', ...
                              params.frequency, params.environment);
            
        case 'twoRay'
            reasoning = sprintf('双射线模型考虑了地面反射，适用于平坦地面的移动通信。' ...
                              '当前场景天线高度配置合理（基站：%.1f m，移动台：%.1f m）。', ...
                              params.txHeight, params.rxHeight);
            
        case 'okumuraHata'
            reasoning = sprintf('Okumura-Hata模型基于大量实测数据，' ...
                              '在城市/郊区环境的 %d MHz 频段表现优秀。' ...
                              '距离范围 %.1f-%.1f km 在模型推荐范围内。', ...
                              params.frequency, min(params.distance), max(params.distance));
            
        case 'cost231Hata'
            reasoning = sprintf('COST 231-Hata模型是Hata模型的高频扩展版本，' ...
                              '特别适用于 %d MHz 频段。' ...
                              '该模型经过验证，适合 GSM 1800、UMTS 等系统规划。', ...
                              params.frequency);
            
        case 'logDistance'
            reasoning = sprintf('Log-Distance模型具有高度灵活性，适应各种环境。' ...
                              '对于 %s 环境，建议通过实测数据标定路径损耗指数。', ...
                              params.environment);
            
        otherwise
            reasoning = '基于输入参数的综合评估结果。';
    end
end
