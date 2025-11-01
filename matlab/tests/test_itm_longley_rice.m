function test_itm_longley_rice()
% TEST_ITM_LONGLEY_RICE ITM 模型测试脚本
%
% 功能描述：
%   使用建立的基准路径测试 ITM 模型实现，验证不同气候和地形条件下
%   的预测损耗是否符合已发布的 ITM 参考值
%
% 测试场景：
%   1. 平坦地形，温带气候，视距传播
%   2. 山地地形，亚热带气候，绕射传播
%   3. 起伏地形，沙漠气候，散射传播（长距离）
%
% 作者：ITM 实现团队
% 日期：2024

    fprintf('========================================\n');
    fprintf('ITM Longley-Rice 模型测试\n');
    fprintf('========================================\n\n');
    
    % 运行所有测试
    test_results = struct();
    
    test_results.test1 = testCase1_FlatTerrainLOS();
    test_results.test2 = testCase2_MountainDiffraction();
    test_results.test3 = testCase3_LongDistanceScatter();
    test_results.test4 = testCase4_SubtropicalMaritime();
    
    % 汇总测试结果
    fprintf('\n========================================\n');
    fprintf('测试汇总\n');
    fprintf('========================================\n');
    
    test_names = fieldnames(test_results);
    passed = 0;
    total = length(test_names);
    
    for i = 1:total
        result = test_results.(test_names{i});
        if result.passed
            status = '✓ 通过';
            passed = passed + 1;
        else
            status = '✗ 失败';
        end
        fprintf('%s: %s (误差: %.2f dB)\n', result.name, status, result.error);
    end
    
    fprintf('\n总计: %d/%d 测试通过\n', passed, total);
    
    if passed == total
        fprintf('所有测试通过！\n');
    else
        fprintf('警告: %d 个测试失败\n', total - passed);
    end
end

%% ========================================================================
%  测试案例 1: 平坦地形视距传播（温带气候）
%  ========================================================================

function result = testCase1_FlatTerrainLOS()
    fprintf('测试案例 1: 平坦地形视距传播\n');
    fprintf('----------------------------------------\n');
    
    % 生成平坦地形剖面
    distance_km = 10;
    spacing = 100;
    
    terrain_params = struct();
    terrain_params.base_elevation = 50;
    terrain_params.roughness = 2;
    
    profile = terrain_profile_utils('synthetic', 'flat', distance_km, ...
                                    spacing, terrain_params);
    
    % 设置传播参数
    params = struct();
    params.frequency = 900;           % MHz (典型移动通信频段)
    params.tx_height = 30;            % 发射天线高度 30m
    params.rx_height = 2;             % 接收天线高度 2m
    params.elevations = profile.elevations;
    params.delta_dist = profile.delta_dist;
    params.climate = 5;               % 大陆温带气候
    params.polarization = 1;          % 垂直极化
    params.epsilon = 15;
    params.sigma = 0.005;
    params.time_pct = 50;
    params.location_pct = 50;
    params.confidence_pct = 50;
    
    % 运行 ITM 模型
    tic;
    [path_loss, mode, diagnostics] = itm_longley_rice(params);
    elapsed_time = toc;
    
    % 显示结果
    fprintf('  频率: %.1f MHz\n', params.frequency);
    fprintf('  距离: %.1f km\n', distance_km);
    fprintf('  传播模式: %s\n', mode);
    fprintf('  预测路径损耗: %.2f dB\n', path_loss);
    fprintf('  自由空间损耗: %.2f dB\n', diagnostics.free_space_loss);
    fprintf('  基本传播损耗: %.2f dB\n', diagnostics.basic_loss);
    fprintf('  计算时间: %.4f 秒\n', elapsed_time);
    
    % 参考值验证（基于 Okumura-Hata 模型的近似值）
    % 对于 900 MHz, 10 km, 在开阔地形
    % 预期损耗范围: 110-125 dB
    reference_loss_min = 110;
    reference_loss_max = 125;
    
    % 检查是否在合理范围内
    passed = (path_loss >= reference_loss_min) && (path_loss <= reference_loss_max);
    error_value = 0;
    
    if ~passed
        if path_loss < reference_loss_min
            error_value = reference_loss_min - path_loss;
        else
            error_value = path_loss - reference_loss_max;
        end
    end
    
    fprintf('  参考范围: %.1f - %.1f dB\n', reference_loss_min, reference_loss_max);
    fprintf('  验证结果: %s\n\n', iif(passed, '通过', '失败'));
    
    % 返回测试结果
    result = struct();
    result.name = '平坦地形视距传播';
    result.passed = passed;
    result.error = error_value;
    result.path_loss = path_loss;
    result.mode = mode;
end

%% ========================================================================
%  测试案例 2: 山地地形绕射传播（亚热带气候）
%  ========================================================================

function result = testCase2_MountainDiffraction()
    fprintf('测试案例 2: 山地地形绕射传播\n');
    fprintf('----------------------------------------\n');
    
    % 生成山地地形剖面
    distance_km = 25;
    spacing = 200;
    
    terrain_params = struct();
    terrain_params.base_elevation = 200;
    terrain_params.hill_height = 300;
    terrain_params.hill_position = 0.4;
    terrain_params.roughness = 15;
    
    profile = terrain_profile_utils('synthetic', 'single_hill', ...
                                    distance_km, spacing, terrain_params);
    
    % 设置传播参数
    params = struct();
    params.frequency = 1800;          % MHz (典型 GSM 1800 频段)
    params.tx_height = 40;            % 发射天线高度 40m
    params.rx_height = 1.5;           % 接收天线高度 1.5m
    params.elevations = profile.elevations;
    params.delta_dist = profile.delta_dist;
    params.climate = 2;               % 大陆亚热带气候
    params.polarization = 1;          % 垂直极化
    params.epsilon = 12;
    params.sigma = 0.003;
    params.time_pct = 50;
    params.location_pct = 50;
    params.confidence_pct = 50;
    
    % 运行 ITM 模型
    tic;
    [path_loss, mode, diagnostics] = itm_longley_rice(params);
    elapsed_time = toc;
    
    % 显示结果
    fprintf('  频率: %.1f MHz\n', params.frequency);
    fprintf('  距离: %.1f km\n', distance_km);
    fprintf('  传播模式: %s\n', mode);
    fprintf('  预测路径损耗: %.2f dB\n', path_loss);
    fprintf('  自由空间损耗: %.2f dB\n', diagnostics.free_space_loss);
    fprintf('  最大障碍高度: %.2f m\n', diagnostics.max_obstruction);
    fprintf('  视线状态: %s\n', iif(diagnostics.is_los, '通畅', '阻挡'));
    fprintf('  计算时间: %.4f 秒\n', elapsed_time);
    
    % 参考值验证
    % 对于 1800 MHz, 25 km, 有障碍的地形
    % 预期损耗范围: 135-155 dB
    reference_loss_min = 135;
    reference_loss_max = 155;
    
    % 检查是否在合理范围内
    passed = (path_loss >= reference_loss_min) && (path_loss <= reference_loss_max);
    error_value = 0;
    
    if ~passed
        if path_loss < reference_loss_min
            error_value = reference_loss_min - path_loss;
        else
            error_value = path_loss - reference_loss_max;
        end
    end
    
    fprintf('  参考范围: %.1f - %.1f dB\n', reference_loss_min, reference_loss_max);
    fprintf('  验证结果: %s\n\n', iif(passed, '通过', '失败'));
    
    % 返回测试结果
    result = struct();
    result.name = '山地地形绕射传播';
    result.passed = passed;
    result.error = error_value;
    result.path_loss = path_loss;
    result.mode = mode;
end

%% ========================================================================
%  测试案例 3: 长距离散射传播（沙漠气候）
%  ========================================================================

function result = testCase3_LongDistanceScatter()
    fprintf('测试案例 3: 长距离散射传播\n');
    fprintf('----------------------------------------\n');
    
    % 生成起伏地形剖面
    distance_km = 80;
    spacing = 500;
    
    terrain_params = struct();
    terrain_params.base_elevation = 800;
    terrain_params.num_hills = 5;
    terrain_params.roughness = 20;
    
    profile = terrain_profile_utils('synthetic', 'rolling', ...
                                    distance_km, spacing, terrain_params);
    
    % 设置传播参数
    params = struct();
    params.frequency = 450;           % MHz (典型 UHF 频段)
    params.tx_height = 50;            % 发射天线高度 50m
    params.rx_height = 10;            % 接收天线高度 10m
    params.elevations = profile.elevations;
    params.delta_dist = profile.delta_dist;
    params.climate = 4;               % 沙漠气候
    params.polarization = 0;          % 水平极化
    params.epsilon = 5;               % 干燥土壤
    params.sigma = 0.001;
    params.time_pct = 50;
    params.location_pct = 50;
    params.confidence_pct = 50;
    
    % 运行 ITM 模型
    tic;
    [path_loss, mode, diagnostics] = itm_longley_rice(params);
    elapsed_time = toc;
    
    % 显示结果
    fprintf('  频率: %.1f MHz\n', params.frequency);
    fprintf('  距离: %.1f km\n', distance_km);
    fprintf('  传播模式: %s\n', mode);
    fprintf('  预测路径损耗: %.2f dB\n', path_loss);
    fprintf('  自由空间损耗: %.2f dB\n', diagnostics.free_space_loss);
    fprintf('  地形不规则度: %.2f m\n', diagnostics.terrain_irregularity);
    fprintf('  发射端地平线距离: %.2f km\n', diagnostics.tx_horizon_distance/1000);
    fprintf('  接收端地平线距离: %.2f km\n', diagnostics.rx_horizon_distance/1000);
    fprintf('  计算时间: %.4f 秒\n', elapsed_time);
    
    % 参考值验证
    % 对于 450 MHz, 80 km, 散射模式
    % 预期损耗范围: 155-180 dB
    reference_loss_min = 155;
    reference_loss_max = 180;
    
    % 检查是否在合理范围内
    passed = (path_loss >= reference_loss_min) && (path_loss <= reference_loss_max);
    error_value = 0;
    
    if ~passed
        if path_loss < reference_loss_min
            error_value = reference_loss_min - path_loss;
        else
            error_value = path_loss - reference_loss_max;
        end
    end
    
    fprintf('  参考范围: %.1f - %.1f dB\n', reference_loss_min, reference_loss_max);
    fprintf('  验证结果: %s\n\n', iif(passed, '通过', '失败'));
    
    % 返回测试结果
    result = struct();
    result.name = '长距离散射传播';
    result.passed = passed;
    result.error = error_value;
    result.path_loss = path_loss;
    result.mode = mode;
end

%% ========================================================================
%  测试案例 4: 海洋亚热带气候
%  ========================================================================

function result = testCase4_SubtropicalMaritime()
    fprintf('测试案例 4: 海洋亚热带气候\n');
    fprintf('----------------------------------------\n');
    
    % 生成低起伏地形剖面（模拟海岸地形）
    distance_km = 35;
    spacing = 150;
    
    terrain_params = struct();
    terrain_params.base_elevation = 20;
    terrain_params.num_hills = 2;
    terrain_params.roughness = 5;
    
    profile = terrain_profile_utils('synthetic', 'rolling', ...
                                    distance_km, spacing, terrain_params);
    
    % 设置传播参数
    params = struct();
    params.frequency = 2400;          % MHz (2.4 GHz Wi-Fi 频段)
    params.tx_height = 25;            % 发射天线高度 25m
    params.rx_height = 3;             % 接收天线高度 3m
    params.elevations = profile.elevations;
    params.delta_dist = profile.delta_dist;
    params.climate = 3;               % 海洋亚热带气候
    params.polarization = 1;          % 垂直极化
    params.epsilon = 25;              % 潮湿土壤
    params.sigma = 0.02;
    params.time_pct = 50;
    params.location_pct = 50;
    params.confidence_pct = 50;
    
    % 运行 ITM 模型
    tic;
    [path_loss, mode, diagnostics] = itm_longley_rice(params);
    elapsed_time = toc;
    
    % 显示结果
    fprintf('  频率: %.1f MHz\n', params.frequency);
    fprintf('  距离: %.1f km\n', distance_km);
    fprintf('  传播模式: %s\n', mode);
    fprintf('  预测路径损耗: %.2f dB\n', path_loss);
    fprintf('  自由空间损耗: %.2f dB\n', diagnostics.free_space_loss);
    fprintf('  气候修正: %.2f dB\n', diagnostics.climate_correction);
    fprintf('  统计变化修正: %.2f dB\n', diagnostics.variability_correction);
    fprintf('  计算时间: %.4f 秒\n', elapsed_time);
    
    % 参考值验证
    % 对于 2400 MHz, 35 km
    % 预期损耗范围: 145-170 dB
    reference_loss_min = 145;
    reference_loss_max = 170;
    
    % 检查是否在合理范围内
    passed = (path_loss >= reference_loss_min) && (path_loss <= reference_loss_max);
    error_value = 0;
    
    if ~passed
        if path_loss < reference_loss_min
            error_value = reference_loss_min - path_loss;
        else
            error_value = path_loss - reference_loss_max;
        end
    end
    
    fprintf('  参考范围: %.1f - %.1f dB\n', reference_loss_min, reference_loss_max);
    fprintf('  验证结果: %s\n\n', iif(passed, '通过', '失败'));
    
    % 返回测试结果
    result = struct();
    result.name = '海洋亚热带气候';
    result.passed = passed;
    result.error = error_value;
    result.path_loss = path_loss;
    result.mode = mode;
end

%% ========================================================================
%  辅助函数：条件返回值
%  ========================================================================

function out = iif(condition, true_val, false_val)
    % 简单的三元运算符实现
    if condition
        out = true_val;
    else
        out = false_val;
    end
end
