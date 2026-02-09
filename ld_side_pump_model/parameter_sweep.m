function parameter_sweep(params)
% PARAMETER_SWEEP 分析各参数对泵浦效率的影响
%   parameter_sweep(params) 分别扫描发散角、LD数量、棒直径、腔反射率

    % 使用较少光线数加速扫描
    sweep_params = params;
    sweep_params.num_rays_per_ld = 2000;
    sweep_params.grid_size = 50;

    figure('Name', '参数影响分析', 'Position', [200, 100, 1000, 800]);

    %% 1) 发散角对吸收效率的影响
    subplot(2, 2, 1);
    div_angles = [10, 15, 20, 25, 30, 40, 50, 60];
    eff_div = zeros(size(div_angles));

    for i = 1:length(div_angles)
        sp = sweep_params;
        sp.divergence_fwhm = div_angles(i);
        eff_div(i) = compute_efficiency(sp);
    end

    plot(div_angles, eff_div * 100, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
    grid on;
    xlabel('快轴发散角 FWHM (度)');
    ylabel('吸收效率 (%)');
    title('发散角对吸收效率的影响');

    %% 2) LD数量对吸收效率和均匀性的影响
    subplot(2, 2, 2);
    num_lds = [1, 2, 3, 4, 5, 6, 8, 10];
    eff_nld = zeros(size(num_lds));
    uni_nld = zeros(size(num_lds));

    for i = 1:length(num_lds)
        sp = sweep_params;
        sp.num_ld = num_lds(i);
        [eff_nld(i), uni_nld(i)] = compute_efficiency(sp);
    end

    yyaxis left;
    plot(num_lds, eff_nld * 100, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
    ylabel('吸收效率 (%)');
    yyaxis right;
    plot(num_lds, uni_nld, 'rs-', 'LineWidth', 2, 'MarkerSize', 8);
    ylabel('均匀性 (1-σ/μ)');
    grid on;
    xlabel('LD数量');
    title('LD数量对泵浦的影响');
    legend('吸收效率', '均匀性', 'Location', 'best');

    %% 3) 激光棒直径对吸收效率的影响
    subplot(2, 2, 3);
    rod_diameters = [3, 4, 5, 6, 7, 8, 9, 10] * 1e-3;
    eff_rod = zeros(size(rod_diameters));

    for i = 1:length(rod_diameters)
        sp = sweep_params;
        sp.rod_diameter = rod_diameters(i);
        sp.rod_radius = rod_diameters(i) / 2;
        eff_rod(i) = compute_efficiency(sp);
    end

    plot(rod_diameters * 1e3, eff_rod * 100, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
    grid on;
    xlabel('激光棒直径 (mm)');
    ylabel('吸收效率 (%)');
    title('棒直径对吸收效率的影响');

    %% 4) 腔壁反射率对吸收效率的影响
    subplot(2, 2, 4);
    reflectivities = [0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 0.98, 0.99];
    eff_ref = zeros(size(reflectivities));

    for i = 1:length(reflectivities)
        sp = sweep_params;
        sp.cavity_reflectivity = reflectivities(i);
        eff_ref(i) = compute_efficiency(sp);
    end

    plot(reflectivities * 100, eff_ref * 100, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
    grid on;
    xlabel('腔壁反射率 (%)');
    ylabel('吸收效率 (%)');
    title('腔壁反射率对吸收效率的影响');

    sgtitle('各参数对泵浦效果的影响分析');
    drawnow;
end

function [efficiency, uniformity] = compute_efficiency(params)
% 计算给定参数下的吸收效率和均匀性
    [absorption_map, ~, grid_x, grid_y] = ray_trace_pump(params);
    efficiency = sum(absorption_map(:));

    % 计算均匀性（棒内区域）
    [GX, GY] = meshgrid(grid_x, grid_y);
    mask = (GX.^2 + GY.^2) <= params.rod_radius^2;
    values = absorption_map(mask);
    if ~isempty(values) && mean(values) > 0
        uniformity = 1 - std(values) / mean(values);
    else
        uniformity = 0;
    end
end
