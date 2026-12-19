function Plot_Exp1()
% PLOT_EXP1 Построение графиков для Исследования 1
%   Сравнение кривых помехоустойчивости CDMA в АБГШ с теоретическими кривыми

    resultsDir = fullfile(fileparts(mfilename('fullpath')), 'Results_Exp1');
    if ~exist(resultsDir, 'dir')
        error('Директория %s не найдена. Сначала выполните расчет Setup_Exp1.', resultsDir);
    end

    fig = figure('Name', 'Исследование 1: Помехоустойчивость CDMA в АБГШ', ...
           'Color', 'w', 'Position', [150, 150, 800, 600]);
    hold on; grid on; set(gca, 'YScale', 'log');

    % Теоретические кривые
    h2dB_theor = 0:0.1:16;
    h2_lin = 10.^(h2dB_theor / 10);
    ber_qpsk_theor = 0.5 * erfc(sqrt(h2_lin));
    ber_16qam_theor = (3/8) * erfc(sqrt((2/5) * h2_lin));

    plot(h2dB_theor, ber_qpsk_theor, 'k--', 'LineWidth', 1.5, 'DisplayName', 'ФМ-4 (теор.)');
    plot(h2dB_theor, ber_16qam_theor, 'r--', 'LineWidth', 1.5, 'DisplayName', 'КАМ-16 (теор.)');

    % Загрузка экспериментальных данных
    files = {
        'AWGN_QPSK_SF256', 'b-o', 'ФМ-4 (практ.)';
        'AWGN_16QAM_SF256', 'm-s', 'КАМ-16 (практ.)'
    };

    for i = 1:size(files, 1)
        fname = fullfile(resultsDir, [files{i, 1}, '.mat']);
        if exist(fname, 'file')
            data = load(fname);
            h2 = data.Res.h2dBs;
            ber = data.Res.NumErBits ./ data.Res.NumTrBits;
            % Сортировка по возрастанию h2
            [h2_sorted, sort_idx] = sort(h2);
            ber_sorted = ber(sort_idx);
            plot(h2_sorted, ber_sorted, files{i, 2}, ...
                'LineWidth', 1.8, 'MarkerFaceColor', files{i, 2}(1), ...
                'MarkerSize', 6, 'DisplayName', files{i, 3});
        else
            warning('Файл %s не найден.', fname);
        end
    end

    xlabel('ОСШ (h^2, дБ)', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('BER', 'FontSize', 12, 'FontWeight', 'bold');
    title('Помехоустойчивость приема сигналов CDMA в канале АБГШ (SF = 256)', ...
        'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 11);
    ylim([1e-6, 1]);
    xlim([0, 16]);

    % Сохранение рисунка
    outImg = fullfile(resultsDir, 'Fig_Exp1_AWGN.png');
    saveas(fig, outImg);
    disp(['График сохранен: ', outImg]);
end
