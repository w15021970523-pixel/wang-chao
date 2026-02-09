%% LD侧面泵浦模块光线追迹仿真主程序
% 基于光线追迹方法，模拟LD侧泵模块中泵浦光在泵浦腔内的传播、
% 在激光棒中的吸收，并分析泵浦分布。
%
% 几何模型简化：
%   - 泵浦腔为圆形，内壁镜面反射
%   - 激光棒位于腔中心，圆形截面
%   - LD近似为点光源，均匀分布在腔壁上
%   - 忽略冷却水、导流管等

clear; clc; close all;

%% ==================== 参数设置 ====================
params = struct();

% --- 几何参数 ---
params.rod_diameter   = 6e-3;      % 激光棒直径 (m)
params.rod_radius     = params.rod_diameter / 2;
params.rod_n          = 1.89;      % 激光棒折射率 (Nd:YAG @808nm)
params.cavity_diameter = 11e-3;    % 泵浦腔内径 (m)
params.cavity_radius  = params.cavity_diameter / 2;
params.ld_distance    = 6e-3;      % LD距晶体中心距离 (m)
params.num_ld         = 5;         % LD数量（均匀分布在圆周上）
params.cavity_reflectivity = 0.95; % 泵浦腔内壁反射率

% --- LD光源参数 ---
params.divergence_fwhm = 30;       % 快轴发散角FWHM (度)
params.wavelength      = 808e-9;   % 中心波长 (m)
params.spectral_fwhm   = 3e-9;    % 光谱半高全宽 (m)

% --- 吸收参数 ---
params.absorption_coeff = 4.0;     % 吸收系数 (1/cm) @808nm for Nd:YAG (1at%)

% --- 光线追迹参数 ---
params.num_rays_per_ld = 10000;    % 每个LD发射的光线数
params.max_reflections = 50;       % 最大反射次数
params.grid_size       = 100;      % 吸收分布网格尺寸

% --- 外部介质折射率 ---
params.n_medium = 1.0;             % 腔内介质折射率（空气）

%% ==================== 运行仿真 ====================
fprintf('========================================\n');
fprintf('  LD侧面泵浦模块光线追迹仿真\n');
fprintf('========================================\n\n');

% 1) 绘制几何模型
fprintf('[1/5] 绘制几何模型...\n');
plot_geometry(params);

% 2) 绘制LD光源特性
fprintf('[2/5] 绘制LD光源特性...\n');
plot_ld_source(params);

% 3) 运行光线追迹
fprintf('[3/5] 运行光线追迹 (%d条LD × %d条光线)...\n', ...
    params.num_ld, params.num_rays_per_ld);
[absorption_map, ray_paths, grid_x, grid_y] = ray_trace_pump(params);

% 4) 绘制光线追迹结果
fprintf('[4/5] 绘制光线追迹结果...\n');
plot_ray_trace(params, ray_paths);

% 5) 绘制泵浦吸收分布
fprintf('[5/5] 绘制泵浦吸收分布...\n');
plot_absorption(params, absorption_map, grid_x, grid_y);

% 6) 参数扫描分析
fprintf('\n[附加] 参数影响分析...\n');
parameter_sweep(params);

fprintf('\n仿真完成。\n');
