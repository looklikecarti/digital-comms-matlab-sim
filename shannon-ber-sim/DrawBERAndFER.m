function DrawBERAndFER(DirName)
% Функция прорисовки кривых вероятности битовой и кадровой ошибок

    if nargin == 0
        DirName = 'Results';
    end

    Listing = dir(DirName);
    Names = cell(0);

    for k = 1:length(Listing)
        if ~Listing(k).isdir
            FName = Listing(k).name;
            if length(FName) > 4
                if isequal(FName(end-3:end), '.mat')
                    Names{end+1} = FName(1:end-4); %#ok<AGROW>
                end
            end
        end
    end

    if isempty(Names)
        error('Не найдены файлы с результатами!');
    end

    f  = cell(2, 1);
    ax = cell(2, 1);
    for k = 1:2
        f{k} = figure('Color', 'w');
        ax{k} = axes;
    end

    % Стили линий, маркеры и цвета
    lineStyles = {'-', '--', '-.', ':', '-', '--', '-.', ':'};
    markers = {'o', 's', '^', 'd', 'v', 'p', 'h', '*'};
    colors = lines(max(7, length(Names)));

    for k = 1:length(Names)
        load(fullfile(DirName, [Names{k}, '.mat']), 'Res');
        
        ls = lineStyles{mod(k-1, length(lineStyles)) + 1};
        mk = markers{mod(k-1, length(markers)) + 1};
        col = colors(mod(k-1, size(colors, 1)) + 1, :);

        if contains(Names{k}, 'Approx', 'IgnoreCase', true)
            ls = '--';
        elseif contains(Names{k}, 'Exact', 'IgnoreCase', true)
            ls = '-';
        end

        ber = Res.NumErBits ./ Res.NumTrBits;
        fer = Res.NumErFrames ./ Res.NumTrFrames;

        % Красивое краткое имя для подписи
        labelName = strrep(Names{k}, '_', ' ');
        labelName = strrep(labelName, 'Conv', '');
        labelName = strrep(labelName, 'BlockLen', 'N=');

        % 1. ГРАФИК BER
        figure(f{1}); hold on;
        plot(Res.h2dBs, ber, ...
            'LineStyle', ls, 'LineWidth', 1.8, 'MarkerSize', 6, ...
            'Marker', mk, 'Color', col, 'DisplayName', strrep(Names{k}, '_', ' '));

        validIdx = find(ber > 0 & isfinite(ber));
        if ~isempty(validIdx)
            [~, bestPos] = min(abs(log10(ber(validIdx)) - (-2.5 - mod(k*0.4, 1.2))));
            idxP = validIdx(bestPos);
            text(Res.h2dBs(idxP) + 0.15, ber(idxP), labelName, ...
                'FontSize', 9, 'FontWeight', 'bold', 'Color', col * 0.8, ...
                'Interpreter', 'none');
        end

        % 2. ГРАФИК FER
        figure(f{2}); hold on;
        plot(Res.h2dBs, fer, ...
            'LineStyle', ls, 'LineWidth', 1.8, 'MarkerSize', 6, ...
            'Marker', mk, 'Color', col, 'DisplayName', strrep(Names{k}, '_', ' '));

        validIdxFer = find(fer > 0 & isfinite(fer));
        if ~isempty(validIdxFer)
            [~, bestPosFer] = min(abs(log10(fer(validIdxFer)) - (-1.2 - mod(k*0.35, 1.2))));
            idxPFer = validIdxFer(bestPosFer);
            text(Res.h2dBs(idxPFer) + 0.15, fer(idxPFer), labelName, ...
                'FontSize', 9, 'FontWeight', 'bold', 'Color', col * 0.8, ...
                'Interpreter', 'none');
        end
    end

    for k = 1:2
        figure(f{k});
        grid on; grid minor; box on;
        set(ax{k}, 'YScale', 'log');

        if k == 1
            title('Битовая помехоустойчивость (BER)', 'FontSize', 13, 'FontWeight', 'bold');
            ylabel('BER (Вероятность битовой ошибки)', 'FontSize', 11);
            ylim([1e-6, 1]);

            % Теоретические кривые для QPSK и 16-QAM без кодирования
            if exist('berawgn', 'file')
                h2dB_q = 0:0.2:11;
                plot(h2dB_q, berawgn(h2dB_q, 'psk', 4, 'nondiff'), 'k:', 'LineWidth', 1.5, 'DisplayName', 'QPSK (теория)');
                text(8.5, 1e-4, ' QPSK теор.', 'FontSize', 9, 'Color', 'k');

                h2dB_16 = 0:0.2:15;
                plot(h2dB_16, berawgn(h2dB_16, 'qam', 16), 'k--', 'LineWidth', 1.5, 'DisplayName', '16-QAM (теория)');
                text(12.2, 1e-4, ' 16-QAM теор.', 'FontSize', 9, 'Color', 'k');
            end
        else
            title('Кадровая помехоустойчивость (FER)', 'FontSize', 13, 'FontWeight', 'bold');
            ylabel('FER (Вероятность кадровой ошибки)', 'FontSize', 11);
            ylim([1e-3, 1.5]);
        end
        xlabel('{\ith}^2 = E_b / N_0 (дБ)', 'FontSize', 11, 'FontWeight', 'bold');

        legend('Location', 'southwest', 'FontSize', 9, 'Interpreter', 'none');
    end
end
