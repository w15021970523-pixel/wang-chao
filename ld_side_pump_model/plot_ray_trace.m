function plot_ray_trace(params, ray_paths)
% PLOT_RAY_TRACE 绘制光线追迹可视化
%   plot_ray_trace(params, ray_paths) 绘制部分光线路径

    figure('Name', '光线追迹', 'Position', [100, 500, 700, 700]);
    hold on; axis equal; grid on;

    % 绘制泵浦腔和激光棒
    theta = linspace(0, 2*pi, 200);
    R_cav = params.cavity_radius * 1e3;
    R_rod = params.rod_radius * 1e3;
    plot(R_cav*cos(theta), R_cav*sin(theta), 'k-', 'LineWidth', 2);
    plot(R_rod*cos(theta), R_rod*sin(theta), 'b-', 'LineWidth', 2);

    % 颜色映射（不同LD用不同颜色）
    colors = lines(params.num_ld);

    % 绘制光线路径
    for i = 1:length(ray_paths)
        rp = ray_paths{i};
        px = rp.x * 1e3; % 转mm
        py = rp.y * 1e3;
        c = colors(rp.ld, :);
        plot(px, py, '-', 'Color', [c, 0.3], 'LineWidth', 0.3);
    end

    % 绘制LD位置
    ld_angles = linspace(0, 2*pi, params.num_ld + 1);
    ld_angles = ld_angles(1:end-1);
    ld_r = params.ld_distance * 1e3;
    for i = 1:params.num_ld
        plot(ld_r*cos(ld_angles(i)), ld_r*sin(ld_angles(i)), ...
             '.', 'Color', colors(i,:), 'MarkerSize', 25);
    end

    title('光线追迹 (部分光线)');
    xlabel('X (mm)');
    ylabel('Y (mm)');
    xlim([-R_cav*1.2, R_cav*1.2]);
    ylim([-R_cav*1.2, R_cav*1.2]);
    hold off;
    drawnow;
end
