function plot_geometry(params)
% PLOT_GEOMETRY 绘制LD侧泵模块的几何模型
%   plot_geometry(params) 绘制泵浦腔、激光棒和LD位置

    figure('Name', '几何模型', 'Position', [100, 100, 600, 600]);
    hold on; axis equal; grid on;

    % 绘制泵浦腔（外圆）
    theta = linspace(0, 2*pi, 200);
    R_cav = params.cavity_radius * 1e3; % 转换为mm
    plot(R_cav*cos(theta), R_cav*sin(theta), 'k-', 'LineWidth', 1.5);

    % 绘制激光棒（内圆）
    R_rod = params.rod_radius * 1e3;
    plot(R_rod*cos(theta), R_rod*sin(theta), 'b-', 'LineWidth', 2);

    % 绘制LD位置
    ld_r = params.ld_distance * 1e3;
    ld_angles = linspace(0, 2*pi, params.num_ld + 1);
    ld_angles = ld_angles(1:end-1); % 去除最后一个重复点
    ld_x = ld_r * cos(ld_angles);
    ld_y = ld_r * sin(ld_angles);
    plot(ld_x, ld_y, 'r.', 'MarkerSize', 20);

    % 绘制窗口标记
    for i = 1:params.num_ld
        % 从LD位置画发散角示意
        angle_center = ld_angles(i) + pi; % 指向圆心方向
        half_div = deg2rad(params.divergence_fwhm / 2);
        ray_len = 2; % mm
        a1 = angle_center - half_div;
        a2 = angle_center + half_div;
        plot([ld_x(i), ld_x(i) + ray_len*cos(a1)], ...
             [ld_y(i), ld_y(i) + ray_len*sin(a1)], 'r-', 'LineWidth', 0.5);
        plot([ld_x(i), ld_x(i) + ray_len*cos(a2)], ...
             [ld_y(i), ld_y(i) + ray_len*sin(a2)], 'r-', 'LineWidth', 0.5);
    end

    % 标注
    title('几何模型');
    xlabel('X (mm)');
    ylabel('Y (mm)');
    legend('泵浦腔 (D=11mm)', '激光棒 (D=6mm)', 'LD光源', ...
           'Location', 'northeastoutside');

    % 添加尺寸标注文字
    text(0, 0, sprintf('n=%.2f', params.rod_n), ...
         'HorizontalAlignment', 'center', 'FontSize', 10, 'Color', 'b');

    hold off;
    drawnow;
end
