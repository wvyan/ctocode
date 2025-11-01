function varargout = terrain_profile_utils(action, varargin)
% TERRAIN_PROFILE_UTILS 地形剖面数据处理工具集
%
% 功能描述：
%   提供一系列用于地形数据处理的实用函数，包括剖面生成、
%   DEM 数据处理、剖面平滑和可视化等功能
%
% 使用方法：
%   profile = terrain_profile_utils('generate', lat1, lon1, lat2, lon2, dem_data, spacing)
%   profile = terrain_profile_utils('smooth', profile, window_size)
%   profile = terrain_profile_utils('resample', profile, new_spacing)
%   stats = terrain_profile_utils('analyze', profile)
%   terrain_profile_utils('plot', profile, tx_height, rx_height)
%
% 输入参数：
%   action - 操作类型字符串
%   varargin - 根据操作类型的不同参数
%
% 输出参数：
%   varargout - 根据操作类型的不同输出
%
% 作者：ITM 实现团队
% 日期：2024

    switch lower(action)
        case 'generate'
            % 从 DEM 数据生成地形剖面
            varargout{1} = generateProfile(varargin{:});
            
        case 'smooth'
            % 平滑地形剖面
            varargout{1} = smoothProfile(varargin{:});
            
        case 'resample'
            % 重采样地形剖面
            varargout{1} = resampleProfile(varargin{:});
            
        case 'analyze'
            % 分析地形剖面特征
            varargout{1} = analyzeProfile(varargin{:});
            
        case 'plot'
            % 绘制地形剖面
            plotProfile(varargin{:});
            if nargout > 0
                varargout{1} = gcf;
            end
            
        case 'synthetic'
            % 生成合成地形剖面（用于测试）
            varargout{1} = generateSyntheticProfile(varargin{:});
            
        case 'load_dem'
            % 加载 DEM 数据（简化版）
            varargout{1} = loadDEMData(varargin{:});
            
        otherwise
            error('未知操作类型: %s', action);
    end
end

%% ========================================================================
%  生成地形剖面
%  ========================================================================

function profile = generateProfile(lat1, lon1, lat2, lon2, dem_data, spacing)
    % 从起点到终点的大圆路径上提取地形剖面
    %
    % 输入参数：
    %   lat1, lon1 - 起点纬度和经度（度）
    %   lat2, lon2 - 终点纬度和经度（度）
    %   dem_data   - DEM 数据结构体，包含 .lat, .lon, .elevation 网格
    %   spacing    - 采样间隔（米）
    %
    % 输出参数：
    %   profile    - 地形剖面结构体
    
    % 计算大圆距离
    earth_radius = 6371000;  % 地球半径（米）
    
    % 转换为弧度
    lat1_rad = deg2rad(lat1);
    lon1_rad = deg2rad(lon1);
    lat2_rad = deg2rad(lat2);
    lon2_rad = deg2rad(lon2);
    
    % Haversine 公式计算距离
    dlat = lat2_rad - lat1_rad;
    dlon = lon2_rad - lon1_rad;
    
    a = sin(dlat/2)^2 + cos(lat1_rad) * cos(lat2_rad) * sin(dlon/2)^2;
    c = 2 * atan2(sqrt(a), sqrt(1-a));
    total_distance = earth_radius * c;
    
    % 计算采样点数量
    num_points = ceil(total_distance / spacing) + 1;
    
    % 生成路径上的采样点
    distances = linspace(0, total_distance, num_points);
    latitudes = zeros(1, num_points);
    longitudes = zeros(1, num_points);
    elevations = zeros(1, num_points);
    
    for i = 1:num_points
        % 计算中间点位置（球面插值）
        f = distances(i) / total_distance;
        
        A = sin((1-f)*c) / sin(c);
        B = sin(f*c) / sin(c);
        
        x = A * cos(lat1_rad) * cos(lon1_rad) + B * cos(lat2_rad) * cos(lon2_rad);
        y = A * cos(lat1_rad) * sin(lon1_rad) + B * cos(lat2_rad) * sin(lon2_rad);
        z = A * sin(lat1_rad) + B * sin(lat2_rad);
        
        latitudes(i) = atan2(z, sqrt(x^2 + y^2));
        longitudes(i) = atan2(y, x);
        
        % 从 DEM 数据中插值高程
        if ~isempty(dem_data)
            elevations(i) = interpolateElevation(rad2deg(latitudes(i)), ...
                                                 rad2deg(longitudes(i)), ...
                                                 dem_data);
        end
    end
    
    % 转换回度
    latitudes = rad2deg(latitudes);
    longitudes = rad2deg(longitudes);
    
    % 创建剖面结构体
    profile = struct();
    profile.num_points = num_points;
    profile.delta_dist = spacing;
    profile.elevations = elevations;
    profile.latitudes = latitudes;
    profile.longitudes = longitudes;
    profile.total_distance = total_distance;
    profile.start_coords = [lat1, lon1];
    profile.end_coords = [lat2, lon2];
end

%% ========================================================================
%  从 DEM 数据插值高程
%  ========================================================================

function elevation = interpolateElevation(lat, lon, dem_data)
    % 从 DEM 数据网格中插值指定点的高程
    
    if isempty(dem_data) || ~isfield(dem_data, 'elevation')
        elevation = 0;
        return;
    end
    
    % 使用双线性插值
    if isfield(dem_data, 'lat') && isfield(dem_data, 'lon')
        % 查找最近的网格点
        [~, lat_idx] = min(abs(dem_data.lat - lat));
        [~, lon_idx] = min(abs(dem_data.lon - lon));
        
        % 简单的最近邻插值
        elevation = dem_data.elevation(lat_idx, lon_idx);
    else
        elevation = 0;
    end
end

%% ========================================================================
%  平滑地形剖面
%  ========================================================================

function profile_smooth = smoothProfile(profile, window_size)
    % 使用移动平均平滑地形剖面
    %
    % 输入参数：
    %   profile     - 原始地形剖面结构体
    %   window_size - 平滑窗口大小（点数），默认为 5
    %
    % 输出参数：
    %   profile_smooth - 平滑后的地形剖面结构体
    
    if nargin < 2
        window_size = 5;
    end
    
    % 复制原始剖面
    profile_smooth = profile;
    
    % 应用移动平均滤波
    if window_size > 1
        profile_smooth.elevations = movmean(profile.elevations, window_size);
    end
end

%% ========================================================================
%  重采样地形剖面
%  ========================================================================

function profile_new = resampleProfile(profile, new_spacing)
    % 将地形剖面重采样到新的采样间隔
    %
    % 输入参数：
    %   profile     - 原始地形剖面结构体
    %   new_spacing - 新的采样间隔（米）
    %
    % 输出参数：
    %   profile_new - 重采样后的地形剖面结构体
    
    % 计算原始距离数组
    old_distances = (0:profile.num_points-1) * profile.delta_dist;
    
    % 计算新的采样点数量
    total_distance = profile.total_distance;
    new_num_points = ceil(total_distance / new_spacing) + 1;
    new_distances = linspace(0, total_distance, new_num_points);
    
    % 插值高程
    new_elevations = interp1(old_distances, profile.elevations, ...
                            new_distances, 'pchip');
    
    % 创建新剖面结构体
    profile_new = profile;
    profile_new.num_points = new_num_points;
    profile_new.delta_dist = new_spacing;
    profile_new.elevations = new_elevations;
    
    % 如果有坐标信息，也进行插值
    if isfield(profile, 'latitudes')
        profile_new.latitudes = interp1(old_distances, profile.latitudes, ...
                                       new_distances, 'pchip');
    end
    
    if isfield(profile, 'longitudes')
        profile_new.longitudes = interp1(old_distances, profile.longitudes, ...
                                        new_distances, 'pchip');
    end
end

%% ========================================================================
%  分析地形剖面特征
%  ========================================================================

function stats = analyzeProfile(profile)
    % 计算地形剖面的统计特征
    %
    % 输入参数：
    %   profile - 地形剖面结构体
    %
    % 输出参数：
    %   stats   - 统计信息结构体
    
    elevations = profile.elevations;
    
    stats = struct();
    stats.min_elevation = min(elevations);
    stats.max_elevation = max(elevations);
    stats.mean_elevation = mean(elevations);
    stats.std_elevation = std(elevations);
    stats.elevation_range = stats.max_elevation - stats.min_elevation;
    
    % 计算地形坡度
    distances = (0:profile.num_points-1) * profile.delta_dist;
    gradients = diff(elevations) ./ diff(distances);
    
    stats.mean_gradient = mean(abs(gradients));
    stats.max_gradient = max(abs(gradients));
    stats.mean_slope_deg = atan(stats.mean_gradient) * 180 / pi;
    stats.max_slope_deg = atan(stats.max_gradient) * 180 / pi;
    
    % 计算起点和终点的高程差
    stats.elevation_difference = elevations(end) - elevations(1);
    
    % 计算地形崎岖度指数（基于方差）
    stats.roughness_index = std(gradients);
end

%% ========================================================================
%  绘制地形剖面
%  ========================================================================

function plotProfile(profile, tx_height, rx_height, options)
    % 绘制地形剖面图，可选显示天线位置和视线
    %
    % 输入参数：
    %   profile   - 地形剖面结构体
    %   tx_height - 发射天线高度（米），可选
    %   rx_height - 接收天线高度（米），可选
    %   options   - 绘图选项结构体，可选
    
    if nargin < 2
        tx_height = [];
    end
    
    if nargin < 3
        rx_height = [];
    end
    
    if nargin < 4
        options = struct();
    end
    
    % 设置默认选项
    if ~isfield(options, 'show_antennas')
        options.show_antennas = true;
    end
    
    if ~isfield(options, 'show_los')
        options.show_los = true;
    end
    
    % 计算距离数组（转换为公里）
    distances = (0:profile.num_points-1) * profile.delta_dist / 1000;
    elevations = profile.elevations;
    
    % 创建图形
    figure('Position', [100, 100, 1200, 500]);
    
    % 绘制地形剖面
    fill([distances, fliplr(distances)], ...
         [elevations, zeros(size(elevations))], ...
         [0.8, 0.7, 0.6], 'EdgeColor', [0.5, 0.4, 0.3], 'LineWidth', 1.5);
    hold on;
    
    % 绘制天线位置
    if ~isempty(tx_height) && ~isempty(rx_height) && options.show_antennas
        tx_total_height = elevations(1) + tx_height;
        rx_total_height = elevations(end) + rx_height;
        
        % 发射天线
        plot(distances(1), tx_total_height, 'r^', 'MarkerSize', 12, ...
             'MarkerFaceColor', 'r', 'DisplayName', '发射天线');
        
        % 接收天线
        plot(distances(end), rx_total_height, 'bv', 'MarkerSize', 12, ...
             'MarkerFaceColor', 'b', 'DisplayName', '接收天线');
        
        % 绘制视线
        if options.show_los
            plot([distances(1), distances(end)], ...
                 [tx_total_height, rx_total_height], ...
                 'g--', 'LineWidth', 2, 'DisplayName', '视线');
        end
    end
    
    % 设置图形属性
    xlabel('距离 (km)', 'FontSize', 12);
    ylabel('高程 (m)', 'FontSize', 12);
    title('地形剖面图', 'FontSize', 14, 'FontWeight', 'bold');
    grid on;
    
    if ~isempty(tx_height) && ~isempty(rx_height)
        legend('Location', 'best');
    end
    
    % 设置 Y 轴范围，留出天线高度的空间
    if ~isempty(tx_height) && ~isempty(rx_height)
        y_max = max([elevations, tx_total_height, rx_total_height]) * 1.1;
    else
        y_max = max(elevations) * 1.1;
    end
    ylim([0, y_max]);
    
    hold off;
end

%% ========================================================================
%  生成合成地形剖面
%  ========================================================================

function profile = generateSyntheticProfile(terrain_type, distance_km, spacing, params)
    % 生成用于测试的合成地形剖面
    %
    % 输入参数：
    %   terrain_type - 地形类型: 'flat', 'single_hill', 'rolling', 'mountain'
    %   distance_km  - 总距离（公里）
    %   spacing      - 采样间隔（米）
    %   params       - 地形参数结构体（可选）
    %
    % 输出参数：
    %   profile - 合成地形剖面结构体
    
    if nargin < 4
        params = struct();
    end
    
    % 设置默认参数
    if ~isfield(params, 'base_elevation')
        params.base_elevation = 100;
    end
    
    if ~isfield(params, 'roughness')
        params.roughness = 10;
    end
    
    % 计算采样点数量
    total_distance = distance_km * 1000;
    num_points = ceil(total_distance / spacing) + 1;
    distances = linspace(0, total_distance, num_points);
    
    % 根据地形类型生成高程数据
    switch lower(terrain_type)
        case 'flat'
            % 平坦地形，加少量随机扰动
            elevations = params.base_elevation + ...
                        params.roughness * randn(1, num_points) * 0.1;
            
        case 'single_hill'
            % 单个山丘
            if ~isfield(params, 'hill_height')
                params.hill_height = 200;
            end
            
            if ~isfield(params, 'hill_position')
                params.hill_position = 0.5;  % 中间位置
            end
            
            hill_center = total_distance * params.hill_position;
            hill_width = total_distance * 0.2;
            
            elevations = params.base_elevation + ...
                        params.hill_height * exp(-((distances - hill_center) / hill_width).^2) + ...
                        params.roughness * randn(1, num_points) * 0.1;
            
        case 'rolling'
            % 起伏地形（正弦波叠加）
            if ~isfield(params, 'num_hills')
                params.num_hills = 3;
            end
            
            elevations = params.base_elevation * ones(1, num_points);
            
            for i = 1:params.num_hills
                wavelength = total_distance / (i * 0.5);
                amplitude = 50 / i;
                phase = rand() * 2 * pi;
                elevations = elevations + amplitude * sin(2*pi*distances/wavelength + phase);
            end
            
            elevations = elevations + params.roughness * randn(1, num_points);
            
        case 'mountain'
            % 山地地形
            if ~isfield(params, 'peak_height')
                params.peak_height = 1000;
            end
            
            % 使用多个高斯峰模拟山地
            num_peaks = 2 + randi(3);
            elevations = params.base_elevation * ones(1, num_points);
            
            for i = 1:num_peaks
                peak_pos = rand() * total_distance;
                peak_height = params.peak_height * (0.5 + rand() * 0.5);
                peak_width = total_distance * (0.1 + rand() * 0.15);
                
                elevations = elevations + ...
                            peak_height * exp(-((distances - peak_pos) / peak_width).^2);
            end
            
            elevations = elevations + params.roughness * randn(1, num_points) * 2;
            
        otherwise
            error('未知地形类型: %s', terrain_type);
    end
    
    % 确保高程非负
    elevations = max(elevations, 0);
    
    % 创建剖面结构体
    profile = struct();
    profile.num_points = num_points;
    profile.delta_dist = spacing;
    profile.elevations = elevations;
    profile.total_distance = total_distance;
    profile.terrain_type = terrain_type;
end

%% ========================================================================
%  加载 DEM 数据（简化版）
%  ========================================================================

function dem_data = loadDEMData(filename)
    % 加载 DEM 数据文件（简化实现）
    %
    % 输入参数：
    %   filename - DEM 数据文件路径
    %
    % 输出参数：
    %   dem_data - DEM 数据结构体
    
    % 这是一个简化的实现框架
    % 实际应用中应根据具体的 DEM 数据格式进行解析
    
    dem_data = struct();
    
    [~, ~, ext] = fileparts(filename);
    
    switch lower(ext)
        case '.mat'
            % MATLAB 格式
            loaded = load(filename);
            if isfield(loaded, 'dem_data')
                dem_data = loaded.dem_data;
            else
                dem_data = loaded;
            end
            
        case {'.tif', '.tiff'}
            % GeoTIFF 格式（需要 Mapping Toolbox）
            try
                [elevation, R] = readgeoraster(filename);
                dem_data.elevation = elevation;
                dem_data.lat = R.LatitudeLimits;
                dem_data.lon = R.LongitudeLimits;
            catch
                warning('无法读取 GeoTIFF 文件，需要 Mapping Toolbox');
                dem_data = struct();
            end
            
        otherwise
            warning('不支持的 DEM 数据格式: %s', ext);
            dem_data = struct();
    end
end
