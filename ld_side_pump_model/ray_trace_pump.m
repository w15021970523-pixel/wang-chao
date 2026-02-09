function [absorption_map, ray_paths, grid_x, grid_y] = ray_trace_pump(params)
% RAY_TRACE_PUMP 光线追迹计算泵浦吸收分布
%   [absorption_map, ray_paths, grid_x, grid_y] = ray_trace_pump(params)
%
%   输入: params - 参数结构体
%   输出:
%     absorption_map - 吸收功率密度分布 (grid_size x grid_size)
%     ray_paths      - 用于可视化的部分光线路径 (cell数组)
%     grid_x, grid_y - 网格坐标

    R_rod = params.rod_radius;
    R_cav = params.cavity_radius;
    n_rod = params.rod_n;
    n_med = params.n_medium;
    alpha = params.absorption_coeff * 100; % 1/cm -> 1/m
    refl  = params.cavity_reflectivity;
    max_ref = params.max_reflections;

    N_rays = params.num_rays_per_ld;
    N_ld   = params.num_ld;
    gs     = params.grid_size;

    % 发散角参数
    fwhm_rad = deg2rad(params.divergence_fwhm);
    sigma_rad = fwhm_rad / (2 * sqrt(2 * log(2)));

    % 初始化吸收分布网格
    grid_range = R_rod * 1.05;
    x_edges = linspace(-grid_range, grid_range, gs + 1);
    y_edges = linspace(-grid_range, grid_range, gs + 1);
    grid_x = (x_edges(1:end-1) + x_edges(2:end)) / 2;
    grid_y = (y_edges(1:end-1) + y_edges(2:end)) / 2;
    dx = x_edges(2) - x_edges(1);
    dy = y_edges(2) - y_edges(1);
    absorption_map = zeros(gs, gs);

    % LD角度位置
    ld_angles = linspace(0, 2*pi, N_ld + 1);
    ld_angles = ld_angles(1:end-1);

    % 保存部分光线用于可视化（每个LD保存少量光线）
    max_vis_rays = min(50, N_rays);
    ray_paths = {};

    total_rays = N_ld * N_rays;
    absorbed_count = 0;

    for ild = 1:N_ld
        % LD位置
        ld_r = params.ld_distance;
        ld_x = ld_r * cos(ld_angles(ild));
        ld_y = ld_r * sin(ld_angles(ild));

        % 指向圆心的方向角
        dir_to_center = atan2(-ld_y, -ld_x);

        for iray = 1:N_rays
            % 生成随机发散角（高斯分布）
            theta_dev = sigma_rad * randn();
            ray_angle = dir_to_center + theta_dev;

            % 光线起点和方向
            ox = ld_x;
            oy = ld_y;
            dx_ray = cos(ray_angle);
            dy_ray = sin(ray_angle);

            % 光线能量（初始为1）
            energy = 1.0;

            % 保存光线路径
            save_path = (iray <= max_vis_rays);
            if save_path
                path_x = [ox];
                path_y = [oy];
            end

            % 追迹循环
            for iref = 1:max_ref
                if energy < 1e-4
                    break;
                end

                % 判断光线与激光棒的交点
                [t_rod, hit_rod] = intersect_circle(ox, oy, dx_ray, dy_ray, ...
                                                     0, 0, R_rod);

                % 判断光线与泵浦腔壁的交点
                [t_cav, hit_cav] = intersect_circle(ox, oy, dx_ray, dy_ray, ...
                                                     0, 0, R_cav);

                % 确定下一个交点
                if hit_rod && t_rod > 1e-10
                    % 光线打到激光棒
                    % 交点坐标
                    hx = ox + t_rod * dx_ray;
                    hy = oy + t_rod * dy_ray;

                    if save_path
                        path_x(end+1) = hx;
                        path_y(end+1) = hy;
                    end

                    % 计算法线（指向外侧）
                    nx = hx / R_rod;
                    ny = hy / R_rod;

                    % 入射角
                    cos_i = -(dx_ray * nx + dy_ray * ny);
                    if cos_i < 0
                        % 光线从棒内部射出
                        nx = -nx; ny = -ny;
                        cos_i = -cos_i;
                        % 从棒内到外的折射
                        [refracted, dx_new, dy_new, R_fresnel] = ...
                            refract_ray(dx_ray, dy_ray, nx, ny, n_rod, n_med);
                    else
                        % 从外部射入棒内，考虑折射
                        [refracted, dx_new, dy_new, R_fresnel] = ...
                            refract_ray(dx_ray, dy_ray, nx, ny, n_med, n_rod);
                    end

                    if refracted
                        % 菲涅尔反射部分继续在腔内
                        energy_reflected = energy * R_fresnel;
                        energy_transmitted = energy * (1 - R_fresnel);

                        % 折射光线进入棒内，计算在棒内的传播
                        [abs_energy, exit_x, exit_y, exit_dx, exit_dy, exited] = ...
                            trace_in_rod(hx, hy, dx_new, dy_new, ...
                                        R_rod, n_rod, n_med, alpha);

                        % 记录吸收
                        absorbed_count = absorbed_count + energy_transmitted * abs_energy;
                        record_absorption(hx, hy, dx_new, dy_new, ...
                                         R_rod, alpha, energy_transmitted, ...
                                         x_edges, y_edges, gs);

                        if exited
                            if save_path
                                path_x(end+1) = exit_x;
                                path_y(end+1) = exit_y;
                            end
                            % 继续追迹从棒出射的光线
                            ox = exit_x;
                            oy = exit_y;
                            dx_ray = exit_dx;
                            dy_ray = exit_dy;
                            energy = energy_transmitted * (1 - abs_energy);
                            % 加上反射部分（简化处理：忽略反射光线的单独追迹）
                        else
                            % 光线完全被吸收在棒内
                            energy = energy_reflected;
                            % 反射光线继续
                            [dx_ray, dy_ray] = reflect_ray(dx_ray, dy_ray, nx, ny);
                            ox = hx;
                            oy = hy;
                        end
                    else
                        % 全反射
                        [dx_ray, dy_ray] = reflect_ray(dx_ray, dy_ray, nx, ny);
                        ox = hx;
                        oy = hy;
                    end

                elseif hit_cav && t_cav > 1e-10
                    % 光线打到泵浦腔壁
                    hx = ox + t_cav * dx_ray;
                    hy = oy + t_cav * dy_ray;

                    if save_path
                        path_x(end+1) = hx;
                        path_y(end+1) = hy;
                    end

                    % 腔壁法线（指向内侧）
                    nx = -hx / R_cav;
                    ny = -hy / R_cav;

                    % 镜面反射，考虑反射损耗
                    [dx_ray, dy_ray] = reflect_ray(dx_ray, dy_ray, nx, ny);
                    energy = energy * refl;
                    ox = hx;
                    oy = hy;
                else
                    % 无交点（不应发生）
                    break;
                end
            end

            if save_path
                ray_paths{end+1} = struct('x', path_x, 'y', path_y, 'ld', ild);
            end
        end

        fprintf('  LD %d/%d 完成\n', ild, N_ld);
    end

    % 归一化吸收分布
    total_input = total_rays;
    absorption_map = absorption_map / total_input;

    % 将网格外激光棒区域置零
    [GX, GY] = meshgrid(grid_x, grid_y);
    mask = (GX.^2 + GY.^2) > R_rod^2;
    absorption_map(mask) = 0;

    % 统计
    fprintf('\n  总光线数: %d\n', total_rays);
    fprintf('  总吸收效率: %.1f%%\n', absorbed_count / total_rays * 100);

    % ---- 嵌套函数：记录吸收分布 ----
    function record_absorption(hx, hy, dx, dy, R, alp, eng, xe, ye, N)
        % 沿折射光线在棒内的路径记录吸收到网格
        % 简化：将吸收沿路径均匀分配到经过的网格

        % 计算光线在棒内的传播长度
        [t_exit, found] = intersect_circle_from_inside(hx, hy, dx, dy, 0, 0, R);
        if ~found
            return;
        end

        total_len = t_exit;
        if total_len < 1e-12
            return;
        end

        % 沿路径采样
        n_samples = max(10, round(total_len / (xe(2) - xe(1))));
        t_samples = linspace(0, total_len, n_samples);

        for k = 1:n_samples-1
            t_mid = (t_samples(k) + t_samples(k+1)) / 2;
            dt = t_samples(k+1) - t_samples(k);
            sx = hx + t_mid * dx;
            sy = hy + t_mid * dy;

            % Beer-Lambert局部吸收
            absorbed_here = eng * alp * exp(-alp * t_mid) * dt;

            % 找到对应网格
            ix = floor((sx - xe(1)) / (xe(2) - xe(1))) + 1;
            iy = floor((sy - ye(1)) / (ye(2) - ye(1))) + 1;

            if ix >= 1 && ix <= N && iy >= 1 && iy <= N
                absorption_map(iy, ix) = absorption_map(iy, ix) + absorbed_here;
            end
        end
    end
end

%% ==================== 辅助函数 ====================

function [t, hit] = intersect_circle(ox, oy, dx, dy, cx, cy, R)
% 计算光线与圆的最近正向交点
% 光线: P = O + t*D, 圆心(cx,cy), 半径R
    ex = ox - cx;
    ey = oy - cy;
    a = dx^2 + dy^2;
    b = 2 * (ex*dx + ey*dy);
    c = ex^2 + ey^2 - R^2;
    disc = b^2 - 4*a*c;

    if disc < 0
        t = inf; hit = false;
        return;
    end

    sq = sqrt(disc);
    t1 = (-b - sq) / (2*a);
    t2 = (-b + sq) / (2*a);

    % 取最小正值
    tol = 1e-10;
    if t1 > tol
        t = t1; hit = true;
    elseif t2 > tol
        t = t2; hit = true;
    else
        t = inf; hit = false;
    end
end

function [t, found] = intersect_circle_from_inside(ox, oy, dx, dy, cx, cy, R)
% 从圆内部出发，计算光线与圆的交点（取正向较远的交点）
    ex = ox - cx;
    ey = oy - cy;
    a = dx^2 + dy^2;
    b = 2 * (ex*dx + ey*dy);
    c = ex^2 + ey^2 - R^2;
    disc = b^2 - 4*a*c;

    if disc < 0
        t = inf; found = false;
        return;
    end

    sq = sqrt(disc);
    t2 = (-b + sq) / (2*a);

    if t2 > 1e-10
        t = t2; found = true;
    else
        t = inf; found = false;
    end
end

function [dx_r, dy_r] = reflect_ray(dx, dy, nx, ny)
% 镜面反射
    dot_dn = dx*nx + dy*ny;
    dx_r = dx - 2*dot_dn*nx;
    dy_r = dy - 2*dot_dn*ny;
    % 归一化
    len = sqrt(dx_r^2 + dy_r^2);
    dx_r = dx_r / len;
    dy_r = dy_r / len;
end

function [refracted, dx_t, dy_t, R_fresnel] = refract_ray(dx, dy, nx, ny, n1, n2)
% 折射计算（Snell定律）+ 菲涅尔反射系数
% nx,ny: 法线指向入射侧
    cos_i = -(dx*nx + dy*ny);
    if cos_i < 0
        nx = -nx; ny = -ny;
        cos_i = -cos_i;
    end

    ratio = n1 / n2;
    sin2_t = ratio^2 * (1 - cos_i^2);

    if sin2_t > 1
        % 全内反射
        refracted = false;
        dx_t = 0; dy_t = 0;
        R_fresnel = 1.0;
        return;
    end

    cos_t = sqrt(1 - sin2_t);

    % 折射方向
    dx_t = ratio * dx + (ratio * cos_i - cos_t) * nx;
    dy_t = ratio * dy + (ratio * cos_i - cos_t) * ny;
    len = sqrt(dx_t^2 + dy_t^2);
    dx_t = dx_t / len;
    dy_t = dy_t / len;

    % 菲涅尔反射系数（非偏振光取平均）
    Rs = ((n1*cos_i - n2*cos_t) / (n1*cos_i + n2*cos_t))^2;
    Rp = ((n1*cos_t - n2*cos_i) / (n1*cos_t + n2*cos_i))^2;
    R_fresnel = (Rs + Rp) / 2;

    refracted = true;
end

function [abs_frac, ex, ey, edx, edy, exited] = trace_in_rod(hx, hy, dx, dy, ...
                                                               R, n_rod, n_med, alpha)
% 追迹光线在棒内的传播
% 返回吸收比例和出射信息
    [t_exit, found] = intersect_circle_from_inside(hx, hy, dx, dy, 0, 0, R);

    if ~found
        abs_frac = 1.0;
        ex = hx; ey = hy; edx = dx; edy = dy;
        exited = false;
        return;
    end

    % Beer-Lambert吸收
    path_len = t_exit;
    transmitted = exp(-alpha * path_len);
    abs_frac = 1 - transmitted;

    % 出射点
    ex = hx + t_exit * dx;
    ey = hy + t_exit * dy;

    % 出射点法线（指向外侧）
    nx = ex / R;
    ny = ey / R;

    % 从棒内到外的折射
    [refracted, edx, edy, ~] = refract_ray(dx, dy, -nx, -ny, n_rod, n_med);

    if refracted
        exited = true;
    else
        % 全内反射 - 简化处理为全部吸收
        exited = false;
        abs_frac = 1.0;
    end
end
