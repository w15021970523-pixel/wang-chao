function plot_ld_source(params)
% PLOT_LD_SOURCE 绘制LD光源的角分布和光谱分布
%   plot_ld_source(params) 绘制快轴发散角分布和光谱分布

    figure('Name', 'LD光源特性', 'Position', [720, 100, 900, 400]);

    %% 子图1：角分布（高斯分布）
    subplot(1, 2, 1);
    fwhm_deg = params.divergence_fwhm;
    sigma_deg = fwhm_deg / (2 * sqrt(2 * log(2)));

    theta_deg = linspace(-3*fwhm_deg, 3*fwhm_deg, 500);
    intensity = exp(-theta_deg.^2 / (2 * sigma_deg^2));

    plot(theta_deg, intensity, 'r-', 'LineWidth', 2);
    hold on;
    % 标注FWHM
    plot([-fwhm_deg/2, fwhm_deg/2], [0.5, 0.5], 'b--', 'LineWidth', 1);
    plot([-fwhm_deg/2, -fwhm_deg/2], [0, 0.5], 'b:', 'LineWidth', 0.5);
    plot([fwhm_deg/2, fwhm_deg/2], [0, 0.5], 'b:', 'LineWidth', 0.5);
    text(0, 0.55, sprintf('FWHM = %d°', fwhm_deg), ...
         'HorizontalAlignment', 'center', 'Color', 'b', 'FontSize', 10);
    hold off;
    grid on;
    xlabel('发散角 (度)');
    ylabel('归一化强度');
    title(sprintf('快轴发散角分布 (FWHM = %d°)', fwhm_deg));
    xlim([-3*fwhm_deg, 3*fwhm_deg]);
    ylim([0, 1.1]);

    %% 子图2：光谱分布（高斯分布）
    subplot(1, 2, 2);
    lambda_center = params.wavelength * 1e9; % 转nm
    spectral_fwhm_nm = params.spectral_fwhm * 1e9;
    sigma_nm = spectral_fwhm_nm / (2 * sqrt(2 * log(2)));

    lambda_nm = linspace(lambda_center - 5*spectral_fwhm_nm, ...
                         lambda_center + 5*spectral_fwhm_nm, 500);
    spectrum = exp(-(lambda_nm - lambda_center).^2 / (2 * sigma_nm^2));

    plot(lambda_nm, spectrum, 'r-', 'LineWidth', 2);
    hold on;
    plot([lambda_center - spectral_fwhm_nm/2, lambda_center + spectral_fwhm_nm/2], ...
         [0.5, 0.5], 'b--', 'LineWidth', 1);
    text(lambda_center, 0.55, sprintf('FWHM = %.1f nm', spectral_fwhm_nm), ...
         'HorizontalAlignment', 'center', 'Color', 'b', 'FontSize', 10);
    hold off;
    grid on;
    xlabel('波长 (nm)');
    ylabel('归一化强度');
    title(sprintf('光谱分布 (\\lambda = %d nm)', round(lambda_center)));
    xlim([lambda_center - 5*spectral_fwhm_nm, lambda_center + 5*spectral_fwhm_nm]);
    ylim([0, 1.1]);

    drawnow;
end
