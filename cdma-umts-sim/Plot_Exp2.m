function Plot_Exp2()
% PLOT_EXP2 Построение графиков для Исследования 2
%   Зависимость помехоустойчивости от SF для каналов EPA, EVA, ETU

    resultsDir = fullfile(fileparts(mfilename('fullpath')), 'Results_Exp2');
    if ~exist(resultsDir, 'dir')
        error('Директория %s не найдена. Сначала выполните расчет Setup_Exp2.', resultsDir);
    end

    channels = {'EPA', 'EVA', 'ETU'};
    chanTitles = {'EPA (модель пешехода)', 'EVA (модель транспорта)', 'ETU (городская модель)'};
    SF_list = [4, 8, 16, 32, 64, 128, 256];
    colors = lines(length(SF_list));

    for ch = 1:length(channels)
        chanName = channels{ch};
        fig = figure('Name', sprintf('Исследование 2: Канал %s', chanName), ...
               'Color', 'w', 'Position', [100 + (ch-1)*50, 100 + (ch-1)*50, 750, 550]);
        hold on; grid on; set(gca, 'YScale', 'log');

        hasData = false;
        for s = 1:length(SF_list)
            sfVal = SF_list(s);
            fname = fullfile(resultsDir, sprintf('%s_SF%03d_QPSK.mat', chanName, sfVal));
            if exist(fname, 'file')
                data = load(fname);
                h2 = data.Res.h2dBs;
                ber = data.Res.NumErBits ./ data.Res.NumTrBits;
                [h2_s, s_idx] = sort(h2);
                ber_s = ber(s_idx);

                plot(h2_s, ber_s, '-o', ...
                    'Color', colors(s, :), 'MarkerFaceColor', colors(s, :), ...
                    'LineWidth', 1.6, 'MarkerSize', 5, ...
                    'DisplayName', sprintf('SF = %d', sfVal));
                hasData = true;
            end
        end

        xlabel('ОСШ (h^2, дБ)', 'FontSize', 12, 'FontWeight', 'bold');
        ylabel('BER', 'FontSize', 12, 'FontWeight', 'bold');
        title(sprintf('Помехоустойчивость приема в канале %s при различных SF', chanTitles{ch}), ...
            'FontSize', 12, 'FontWeight', 'bold');
        legend('Location', 'southwest', 'FontSize', 10);
        ylim([1e-4, 1]);
        xlim([0, 25]);

        if hasData
            outImg = fullfile(resultsDir, sprintf('Fig_Exp2_%s_SF.png', chanName));
            saveas(fig, outImg);
            disp(['График сохранен: ', outImg]);
        end
    end
end
