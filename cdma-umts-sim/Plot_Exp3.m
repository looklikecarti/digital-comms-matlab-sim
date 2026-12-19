function Plot_Exp3()
% PLOT_EXP3 Построение графиков для Исследования 3
%   Влияние наличия скремблирующей последовательности на BER

    resultsDir = fullfile(fileparts(mfilename('fullpath')), 'Results_Exp3');
    if ~exist(resultsDir, 'dir')
        error('Директория %s не найдена. Сначала выполните расчет Setup_Exp3.', resultsDir);
    end

    % График 1: EPA, EVA, ETU для ФМ-4 (со скремблированием и без)
    fig1 = figure('Name', 'Исследование 3: Влияние скремблирования (ФМ-4)', ...
           'Color', 'w', 'Position', [120, 120, 800, 600]);
    hold on; grid on; set(gca, 'YScale', 'log');

    files1 = {
        'EPA_QPSK_NoScr',   'b--x', 'EPA без скрембл.';
        'EPA_QPSK_WithScr', 'b-o',  'EPA со скрембл.';
        'EVA_QPSK_NoScr',   'k--x', 'EVA без скрембл.';
        'EVA_QPSK_WithScr', 'k-o',  'EVA со скрембл.';
        'ETU_QPSK_NoScr',   'r--x', 'ETU без скрембл.';
        'ETU_QPSK_WithScr', 'r-o',  'ETU со скрембл.'
    };

    hasData1 = false;
    for i = 1:size(files1, 1)
        fname = fullfile(resultsDir, [files1{i, 1}, '.mat']);
        if exist(fname, 'file')
            data = load(fname);
            h2 = data.Res.h2dBs;
            ber = data.Res.NumErBits ./ data.Res.NumTrBits;
            [h2_s, s_idx] = sort(h2);
            ber_s = ber(s_idx);

            plot(h2_s, ber_s, files1{i, 2}, ...
                'LineWidth', 1.6, 'MarkerSize', 6, ...
                'DisplayName', files1{i, 3});
            hasData1 = true;
        end
    end

    xlabel('ОСШ (h^2, дБ)', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('BER', 'FontSize', 12, 'FontWeight', 'bold');
    title('Помехоустойчивость приема со скремблирующим кодом и без него (SF = 256)', ...
        'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'southwest', 'FontSize', 10);
    ylim([1e-4, 1]);
    xlim([0, 25]);

    if hasData1
        outImg1 = fullfile(resultsDir, 'Fig_Exp3_Scrambling_QPSK.png');
        saveas(fig1, outImg1);
        disp(['График сохранен: ', outImg1]);
    end

    % График 2: Канал ETU для ФМ-4 и КАМ-16
    fname_qam_w = fullfile(resultsDir, 'ETU_16QAM_WithScr.mat');
    fname_qam_no = fullfile(resultsDir, 'ETU_16QAM_NoScr.mat');
    if exist(fname_qam_w, 'file') || exist(fname_qam_no, 'file')
        fig2 = figure('Name', 'Исследование 3: ETU (ФМ-4 и КАМ-16)', ...
               'Color', 'w', 'Position', [180, 180, 800, 600]);
        hold on; grid on; set(gca, 'YScale', 'log');

        files2 = {
            'ETU_QPSK_NoScr',    'r--x', 'ETU ФМ-4 без скрембл.';
            'ETU_QPSK_WithScr',  'r-o',  'ETU ФМ-4 со скрембл.';
            'ETU_16QAM_NoScr',   'm--x', 'ETU КАМ-16 без скрембл.';
            'ETU_16QAM_WithScr', 'm-s',  'ETU КАМ-16 со скрембл.'
        };
        for i = 1:size(files2, 1)
            fname = fullfile(resultsDir, [files2{i, 1}, '.mat']);
            if exist(fname, 'file')
                data = load(fname);
                h2 = data.Res.h2dBs;
                ber = data.Res.NumErBits ./ data.Res.NumTrBits;
                [h2_s, s_idx] = sort(h2);
                ber_s = ber(s_idx);

                plot(h2_s, ber_s, files2{i, 2}, ...
                    'LineWidth', 1.6, 'MarkerSize', 6, ...
                    'DisplayName', files2{i, 3});
            end
        end
        xlabel('ОСШ (h^2, дБ)', 'FontSize', 12, 'FontWeight', 'bold');
        ylabel('BER', 'FontSize', 12, 'FontWeight', 'bold');
        title('Канал ETU: влияние скремблирования для модуляций ФМ-4 и КАМ-16', ...
            'FontSize', 12, 'FontWeight', 'bold');
        legend('Location', 'southwest', 'FontSize', 10);
        ylim([1e-4, 1]);
        xlim([0, 25]);

        outImg2 = fullfile(resultsDir, 'Fig_Exp3_ETU_Modulations.png');
        saveas(fig2, outImg2);
        disp(['График сохранен: ', outImg2]);
    end
end
