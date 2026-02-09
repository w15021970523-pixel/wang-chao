function plot_absorption(params, absorption_map, grid_x, grid_y)
% PLOT_ABSORPTION 绘制泵浦吸收分布
%   plot_absorption(params, absorption_map, grid_x, grid_y)

    R_rod = params.rod_radius;

    figure('Name', '泵浦吸收分布', 'Position', [820, 500, 900, 800]);

    %% 子图1：二维吸收分布
    subplot(2, 2, 1);
    [GX, GY] = meshgrid(grid_x * 1e3, grid_y * 1e3); % 转mm
    pcolor(GX, GY, absorption_map);
    shading interp;
    colormap(hot);
    colorbar;
    hold on;
    theta = linspace(0, 2*pi, 100);
    plot(R_rod*1e3*cos(theta), R_rod*1e3*sin(theta), 'w-', 'LineWidth', 1.5);
    hold off;
    axis equal tight;
    title('泵浦吸收分布 (2D)');
    xlabel('X (mm)');
    ylabel('Y (mm)');

    %% 子图2：三维吸收分布
    subplot(2, 2, 2);
    surf(GX, GY, absorption_map, 'EdgeColor', 'none');
    colormap(hot);
    colorbar;
    title('泵浦吸收分布 (3D)');
    xlabel('X (mm)');
    ylabel('Y (mm)');
    zlabel('归一化吸收');
    view(45, 45);

    %% 子图3：径向吸收分布
    subplot(2, 2, 3);
    % 计算径向平均
    [GX2, GY2] = meshgrid(grid_x, grid_y);
    R_grid = sqrt(GX2.^2 + GY2.^2);

    n_rbins = 50;
    r_edges = linspace(0, R_rod, n_rbins + 1);
    r_centers = (r_edges(1:end-1) + r_edges(2:end)) / 2;
    radial_avg = zeros(1, n_rbins);

    for i = 1:n_rbins
        mask = (R_grid >= r_edges(i)) & (R_grid < r_edges(i+1));
        if any(mask(:))
            radial_avg(i) = mean(absorption_map(mask));
        end
    end

    plot(r_centers * 1e3, radial_avg / max(radial_avg + eps), 'r-', 'LineWidth', 2);
    grid on;
    xlabel('半径 (mm)');
    ylabel('归一化吸收');
    title('径向吸收分布');
    xlim([0, R_rod*1e3]);

    %% 子图4：角向吸收分布
    subplot(2, 2, 4);
    n_abins = 72; % 每5度
    a_edges = linspace(0, 2*pi, n_abins + 1);
    a_centers = (a_edges(1:end-1) + a_edges(2:end)) / 2;
    angular_avg = zeros(1, n_abins);

    A_grid = atan2(GY2, GX2);
    A_grid(A_grid < 0) = A_grid(A_grid < 0) + 2*pi;

    for i = 1:n_abins
        mask = (A_grid >= a_edges(i)) & (A_grid < a_edges(i+1)) & ...
               (R_grid <= R_rod);
        if any(mask(:))
            angular_avg(i) = mean(absorption_map(mask));
        end
    end

    polarplot(a_centers, angular_avg / max(angular_avg + eps), 'r-', 'LineWidth', 2);
    title('角向吸收分布');

    drawnow;
end
