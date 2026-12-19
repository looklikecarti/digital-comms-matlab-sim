function Plot_Exp4()
% PLOT_EXP4 Построение графиков для Исследования 4
%   Эффективность Rake-приемника (1..4 луча) для каналов EPA, EVA, ETU

    resultsDir = fullfile(fileparts(mfilename('fullpath')), 'Results_Exp4');
    if ~exist(resultsDir, 'dir')
        error('Директория %s не найдена. Сначала выполните расчет Setup_Exp4.', resultsDir);
    end

    channels = {'EPA', 'EVA', 'ETU'};
    chanTitles = {'EPA (модель пешехода)', 'EVA (модель транспорта)', 'ETU (городская модель)'};
    rays = [1, 2, 3, 4];
    markers = {'-o', '-s', '-^', '-d'};
    colors = lines(4);

    for ch = 1:length(channels)
        chanName = channels{ch};
        fig = figure('Name', sprintf('Исследование 4: Rake в канале %s', chanName), ...
               'Color', 'w', 'Position', [140 + (ch-1)*50, 140 + (ch-1)*50, 750, 550]);
        hold on; grid on; set(gca, 'YScale', 'log');

        hasData = false;
        for r = 1:length(rays)
            numR = rays(r);
            fname = fullfile(resultsDir, sprintf('%s_QPSK_Rake%d.mat', chanName, numR));
            if exist(fname, 'file')
                data = load(fname);
                h2 = data.Res.h2dBs;
                ber = data.Res.NumErBits ./ data.Res.NumTrBits;
                [h2_s, s_idx] = sort(h2);
                ber_s = ber(s_idx);

                plot(h2_s, ber_s, markers{r}, ...
                    'Color', colors(r, :), 'MarkerFaceColor', colors(r, :), ...
                    'LineWidth', 1.6, 'MarkerSize', 6, ...
                    'DisplayName', sprintf('Rake: %d луч(а)', numR));
                hasData = true;
            end
        end

        xlabel('ОСШ (h^2, дБ)', 'FontSize', 12, 'FontWeight', 'bold');
        ylabel('BER', 'FontSize', 12, 'FontWeight', 'bold');
        title(sprintf('Эффективность Rake-приемника в канале %s (SF = 256)', chanTitles{ch}), ...
            'FontSize', 12, 'FontWeight', 'bold');
        legend('Location', 'southwest', 'FontSize', 10);
        ylim([1e-4, 1]);
        xlim([0, 25]);

        if hasData
            outImg = fullfile(resultsDir, sprintf('Fig_Exp4_%s_Rake.png', chanName));
            saveas(fig, outImg);
            disp(['График сохранен: ', outImg]);
        end
    end
end
