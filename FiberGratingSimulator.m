function FiberGratingSimulator()
% FiberGratingSimulator - Uniform Fiber Bragg Grating Simulator
% Based on Coupled-Mode Theory (CMT)
% Compatible with MATLAB 2020b, using uicontrol GUI
%
% Calculates and displays:
%   - Grating period
%   - Grating length
%   - Reflectivity spectrum within +/-1nm of center wavelength
%   - Peak reflectivity
%   - FWHM bandwidth
%
% Usage: FiberGratingSimulator()

    % Close existing figure if any
    hExist = findobj('Type', 'figure', 'Tag', 'FBG_Simulator');
    if ~isempty(hExist)
        close(hExist);
    end

    % =====================================================================
    % Create Main Figure
    % =====================================================================
    fig = figure('Name', 'Uniform Fiber Bragg Grating Simulator', ...
        'Tag', 'FBG_Simulator', ...
        'NumberTitle', 'off', ...
        'Position', [150, 80, 960, 680], ...
        'MenuBar', 'none', ...
        'ToolBar', 'none', ...
        'Resize', 'off', ...
        'Color', [0.94 0.94 0.94]);

    % =====================================================================
    % Left Panel - Input Parameters
    % =====================================================================
    uipanel('Parent', fig, ...
        'Title', 'Input Parameters', ...
        'FontSize', 11, ...
        'FontWeight', 'bold', ...
        'Units', 'pixels', ...
        'Position', [15, 430, 310, 235]);

    % Center wavelength
    uicontrol('Style', 'text', ...
        'String', 'Center Wavelength (nm):', ...
        'Position', [25, 615, 160, 20], ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', [0.94 0.94 0.94]);
    hLambda = uicontrol('Style', 'edit', ...
        'String', '980', ...
        'Position', [210, 613, 100, 25], ...
        'BackgroundColor', 'white');

    % Effective refractive index
    uicontrol('Style', 'text', ...
        'String', 'Effective Ref. Index (n_eff):', ...
        'Position', [25, 580, 180, 20], ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', [0.94 0.94 0.94]);
    hNeff = uicontrol('Style', 'edit', ...
        'String', '1.45', ...
        'Position', [210, 578, 100, 25], ...
        'BackgroundColor', 'white');

    % Refractive index modulation
    uicontrol('Style', 'text', ...
        'String', 'Index Modulation (dn):', ...
        'Position', [25, 545, 160, 20], ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', [0.94 0.94 0.94]);
    hDn = uicontrol('Style', 'edit', ...
        'String', '5e-5', ...
        'Position', [210, 543, 100, 25], ...
        'BackgroundColor', 'white');

    % Number of periods
    uicontrol('Style', 'text', ...
        'String', 'Number of Periods (N):', ...
        'Position', [25, 510, 160, 20], ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', [0.94 0.94 0.94]);
    hN = uicontrol('Style', 'edit', ...
        'String', '10000', ...
        'Position', [210, 508, 100, 25], ...
        'BackgroundColor', 'white');

    % Buttons
    uicontrol('Style', 'pushbutton', ...
        'String', 'Calculate', ...
        'Position', [25, 448, 130, 40], ...
        'FontSize', 11, ...
        'FontWeight', 'bold', ...
        'BackgroundColor', [0.2 0.5 0.8], ...
        'ForegroundColor', 'white', ...
        'Callback', @onCalculate);

    uicontrol('Style', 'pushbutton', ...
        'String', 'Reset', ...
        'Position', [175, 448, 130, 40], ...
        'FontSize', 11, ...
        'BackgroundColor', [0.75 0.75 0.75], ...
        'Callback', @onReset);

    % =====================================================================
    % Left Panel - Calculated Results
    % =====================================================================
    uipanel('Parent', fig, ...
        'Title', 'Calculated Results', ...
        'FontSize', 11, ...
        'FontWeight', 'bold', ...
        'Units', 'pixels', ...
        'Position', [15, 190, 310, 225]);

    resultLabels = { ...
        'Grating Period (nm):', ...
        'Grating Length (mm):', ...
        'Peak Reflectivity (%):', ...
        'Peak Reflectivity (dB):', ...
        'FWHM Bandwidth (nm):'};

    hResults = zeros(1, length(resultLabels));
    for k = 1:length(resultLabels)
        yPos = 370 - (k - 1) * 35;
        uicontrol('Style', 'text', ...
            'String', resultLabels{k}, ...
            'Position', [25, yPos, 170, 20], ...
            'HorizontalAlignment', 'left', ...
            'BackgroundColor', [0.94 0.94 0.94]);
        hResults(k) = uicontrol('Style', 'text', ...
            'String', '--', ...
            'Position', [200, yPos, 115, 20], ...
            'HorizontalAlignment', 'left', ...
            'FontWeight', 'bold', ...
            'ForegroundColor', [0.1 0.1 0.6], ...
            'BackgroundColor', [0.94 0.94 0.94]);
    end

    % =====================================================================
    % Left Panel - Formulas
    % =====================================================================
    uipanel('Parent', fig, ...
        'Title', 'Key Formulas', ...
        'FontSize', 10, ...
        'FontWeight', 'bold', ...
        'Units', 'pixels', ...
        'Position', [15, 15, 310, 165]);

    formulaStr = { ...
        'Bragg Condition:', ...
        '  lambda_B = 2 * n_eff * Lambda', ...
        '', ...
        'Coupling Coefficient:', ...
        '  kappa = pi * dn / lambda_B', ...
        '', ...
        'Peak Reflectivity:', ...
        '  R_max = tanh^2(kappa * L)', ...
        '', ...
        'L = N * Lambda'};
    uicontrol('Style', 'text', ...
        'String', formulaStr, ...
        'Position', [25, 22, 290, 145], ...
        'HorizontalAlignment', 'left', ...
        'FontName', 'FixedWidth', ...
        'FontSize', 9, ...
        'BackgroundColor', [0.94 0.94 0.94]);

    % =====================================================================
    % Right Panel - Plots
    % =====================================================================
    hAx1 = axes('Parent', fig, ...
        'Units', 'pixels', ...
        'Position', [390, 390, 545, 265]);
    title(hAx1, 'Reflectivity Spectrum (Linear Scale)');
    xlabel(hAx1, 'Wavelength (nm)');
    ylabel(hAx1, 'Reflectivity');
    grid(hAx1, 'on');
    box(hAx1, 'on');

    hAx2 = axes('Parent', fig, ...
        'Units', 'pixels', ...
        'Position', [390, 55, 545, 265]);
    title(hAx2, 'Reflectivity Spectrum (dB Scale)');
    xlabel(hAx2, 'Wavelength (nm)');
    ylabel(hAx2, 'Reflectivity (dB)');
    grid(hAx2, 'on');
    box(hAx2, 'on');

    % =====================================================================
    % Run initial calculation with default parameters
    % =====================================================================
    onCalculate([], []);

    % =================================================================
    % Callback: Calculate
    % =================================================================
    function onCalculate(~, ~)
        % --- Read parameters ---
        lambda_B_nm = str2double(get(hLambda, 'String'));
        n_eff      = str2double(get(hNeff, 'String'));
        dn         = str2double(get(hDn, 'String'));
        N          = str2double(get(hN, 'String'));

        % --- Validate ---
        if any(isnan([lambda_B_nm, n_eff, dn, N]))
            errordlg('All inputs must be valid numbers.', 'Input Error');
            return;
        end
        if lambda_B_nm <= 0 || n_eff <= 0 || dn <= 0 || N <= 0
            errordlg('All inputs must be positive.', 'Input Error');
            return;
        end
        N = round(N);

        % --- Physical parameters (SI units) ---
        lambda_B = lambda_B_nm * 1e-9;           % Bragg wavelength [m]
        Lambda   = lambda_B / (2 * n_eff);       % Grating period [m]
        L        = N * Lambda;                    % Grating length [m]
        kappa    = pi * dn / lambda_B;            % Coupling coefficient [1/m]

        % --- Wavelength sweep: center +/- 1 nm ---
        nPts   = 4001;
        lambda = linspace(lambda_B - 1e-9, lambda_B + 1e-9, nPts);  % [m]

        % --- Coupled-Mode Theory calculation ---
        % Detuning parameter
        delta = 2 * pi * n_eff ./ lambda - pi / Lambda;

        % gamma (may be complex when |delta| > kappa)
        gamma = sqrt(kappa^2 - delta.^2);

        % Complex reflection coefficient
        numerator   = -kappa * sinh(gamma * L);
        denominator = delta .* sinh(gamma * L) + 1i * gamma .* cosh(gamma * L);
        rho = numerator ./ denominator;

        % Power reflectivity
        R = abs(rho).^2;

        % --- Peak reflectivity (analytical) ---
        R_peak = tanh(kappa * L)^2;

        % --- FWHM bandwidth (numerical from spectrum) ---
        FWHM_nm = computeFWHM(lambda, R, R_peak);

        % --- Update results display ---
        set(hResults(1), 'String', sprintf('%.4f', Lambda * 1e9));
        set(hResults(2), 'String', sprintf('%.4f', L * 1e3));
        set(hResults(3), 'String', sprintf('%.4f', R_peak * 100));
        if R_peak > 0
            set(hResults(4), 'String', sprintf('%.2f', 10 * log10(R_peak)));
        else
            set(hResults(4), 'String', '-Inf');
        end
        set(hResults(5), 'String', sprintf('%.6f', FWHM_nm));

        % --- Plot: linear scale ---
        lambda_nm = lambda * 1e9;
        halfMax = R_peak / 2;

        cla(hAx1);
        plot(hAx1, lambda_nm, R, 'b-', 'LineWidth', 1.5);
        hold(hAx1, 'on');
        plot(hAx1, [lambda_nm(1), lambda_nm(end)], [halfMax, halfMax], ...
            'r--', 'LineWidth', 1);
        hold(hAx1, 'off');
        xlabel(hAx1, 'Wavelength (nm)');
        ylabel(hAx1, 'Reflectivity');
        title(hAx1, 'Reflectivity Spectrum (Linear Scale)');
        legend(hAx1, 'Reflectivity', 'Half Maximum', 'Location', 'northeast');
        grid(hAx1, 'on');
        box(hAx1, 'on');
        xlim(hAx1, [lambda_nm(1), lambda_nm(end)]);
        ylim(hAx1, [0, min(1, R_peak * 1.3 + 0.05)]);

        % --- Plot: dB scale ---
        R_dB = 10 * log10(max(R, 1e-15));

        cla(hAx2);
        plot(hAx2, lambda_nm, R_dB, 'b-', 'LineWidth', 1.5);
        xlabel(hAx2, 'Wavelength (nm)');
        ylabel(hAx2, 'Reflectivity (dB)');
        title(hAx2, 'Reflectivity Spectrum (dB Scale)');
        grid(hAx2, 'on');
        box(hAx2, 'on');
        xlim(hAx2, [lambda_nm(1), lambda_nm(end)]);
    end

    % =================================================================
    % Callback: Reset to defaults
    % =================================================================
    function onReset(~, ~)
        set(hLambda, 'String', '980');
        set(hNeff, 'String', '1.45');
        set(hDn, 'String', '5e-5');
        set(hN, 'String', '10000');
        onCalculate([], []);
    end

    % =================================================================
    % Helper: Compute FWHM from reflectivity spectrum
    % =================================================================
    function fwhm_nm = computeFWHM(lam, Rspec, Rpeak)
        halfMax = Rpeak / 2;

        % Find peak index
        [~, idxPeak] = max(Rspec);

        % Search left from peak: find first index where R drops below halfMax
        idxLeft = [];
        for ii = idxPeak:-1:2
            if Rspec(ii) >= halfMax && Rspec(ii-1) < halfMax
                % Linear interpolation for sub-sample accuracy
                frac = (halfMax - Rspec(ii-1)) / (Rspec(ii) - Rspec(ii-1));
                lamLeft = lam(ii-1) + frac * (lam(ii) - lam(ii-1));
                idxLeft = ii;
                break;
            end
        end

        % Search right from peak: find first index where R drops below halfMax
        idxRight = [];
        for ii = idxPeak:1:(length(Rspec)-1)
            if Rspec(ii) >= halfMax && Rspec(ii+1) < halfMax
                frac = (halfMax - Rspec(ii+1)) / (Rspec(ii) - Rspec(ii+1));
                lamRight = lam(ii) + frac * (lam(ii+1) - lam(ii));
                idxRight = ii;
                break;
            end
        end

        if ~isempty(idxLeft) && ~isempty(idxRight)
            fwhm_nm = (lamRight - lamLeft) * 1e9;
        else
            % Fallback: analytical approximation for uniform FBG
            kL = acosh(1 / sqrt(1 - Rpeak));  % kappa*L from R_peak = tanh^2(kL)
            lam_B = lam(idxPeak);
            n_eff_val = str2double(get(hNeff, 'String'));
            Lgrating = str2double(get(hN, 'String')) * lam_B / (2 * n_eff_val);
            fwhm_nm = lam_B^2 / (pi * n_eff_val * Lgrating) * ...
                      sqrt(kL^2 + pi^2) * 1e9;
        end
    end

end
