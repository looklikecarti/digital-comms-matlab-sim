function [TableResults, FigHandle] = PlotShannonPlane(ResultDirs)
% PlotShannonPlane - Построение плоскости шенноновской эффективности:
% зависимость спектральной эффективности R (бит/с/Гц) от удельных 
% энергетических затрат Eb/N0 (дБ) при вероятности ошибки BER = 10^-4.
%
% Входные параметры:
%   ResultDirs - cell-массив строк с именами директорий результатов
%                (по умолчанию: {'Results_Exp1', 'Results_Exp2', 'Results_Exp3'})

    if nargin == 0 || isempty(ResultDirs)
        ResultDirs = {'Results_Exp1', 'Results_Exp2', 'Results_Exp3'};
    elseif ischar(ResultDirs)
        ResultDirs = {ResultDirs};
    end

    TargetBER = 1e-4;

    % Сбор всех mat-файлов
    AllFiles = {};
    for d = 1:length(ResultDirs)
        dirName = ResultDirs{d};
        if exist(dirName, 'dir')
            listing = dir(fullfile(dirName, '*.mat'));
            for k = 1:length(listing)
                AllFiles{end+1} = fullfile(dirName, listing(k).name); %#ok<AGROW>
            end
        end
    end

    if isempty(AllFiles)
        warning('Файлы с результатами не найдены в указанных директориях!');
        TableResults = [];
        FigHandle = [];
        return;
    end

    % Структура для хранения извлеченных данных
    Data = struct('Name', {}, 'Modulation', {}, 'Order', {}, 'Code', {}, ...
                  'Rate', {}, 'Decision', {}, 'Interleaver', {}, ...
                  'R', {}, 'EbN0_1e4', {}, 'Shannon_EbN0', {}, 'Loss_dB', {});

    fprintf('\n%s\n', repmat('=', 1, 105));
    fprintf('   ИЗВЛЕЧЕНИЕ РЕЗУЛЬТАТОВ ДЛЯ ПЛОСКОСТИ ШЕННОНОВСКОЙ ЭФФЕКТИВНОСТИ (BER = 10^-4)\n');
    fprintf('%s\n', repmat('=', 1, 105));

    for k = 1:length(AllFiles)
        matPath = AllFiles{k};
        [~, fname, ~] = fileparts(matPath);

        S = load(matPath);
        if ~isfield(S, 'Res') || ~isfield(S, 'Params')
            continue;
        end
        Res = S.Res;
        P   = S.Params;

        % Расчет BER
        BER = Res.NumErBits ./ Res.NumTrBits;
        h2dBs = Res.h2dBs;

        % Отфильтруем валидные точки (где были ошибки)
        valid = (BER > 0) & isfinite(BER);
        if sum(valid) < 2
            continue;
        end

        h2_valid  = h2dBs(valid);
        ber_valid = BER(valid);

        % Удалим дубликаты
        [ber_unique, u_idx] = unique(ber_valid);
        h2_unique = h2_valid(u_idx);

        % Интерполяция Eb/N0 при BER = 10^-4 в логарифмической шкале
        logBER = log10(ber_unique);
        targetLog = log10(TargetBER);

        if min(logBER) <= targetLog && max(logBER) >= targetLog
            ebn0_req = interp1(logBER, h2_unique, targetLog, 'linear');
        else
            % Экстраполяция по двум ближайшим точкам
            [~, sort_idx] = sort(abs(logBER - targetLog));
            idx_near = sort_idx(1:min(2, length(sort_idx)));
            ebn0_req = interp1(logBER(idx_near), h2_unique(idx_near), targetLog, 'linear', 'extrap');
        end

        % Параметры схемы
        modType = P.Mapper.Type;
        modOrder = P.Mapper.ModulationOrder;
        log2M = log2(modOrder);

        if P.Encoder.isTransparent
            codeType = 'None';
            codeRate = 1.0;
        else
            codeType = P.Encoder.Type;
            codeRate = P.Encoder.Rate;
        end

        % Спектральная эффективность R = log2(M) * Rc [бит/с/Гц]
        R_eff = log2M * codeRate;

        % Теоретический предел Шеннона для данной спектральной эффективности:
        % R = log2(1 + R * Eb/N0)  =>  Eb/N0 = (2^R - 1) / R
        shannon_lin = (2^R_eff - 1) / R_eff;
        shannon_dB  = 10 * log10(shannon_lin);
        loss_dB     = ebn0_req - shannon_dB;

        entry.Name        = fname;
        entry.Modulation  = modType;
        entry.Order       = modOrder;
        entry.Code        = codeType;
        entry.Rate        = codeRate;
        entry.Decision    = P.Mapper.DecisionMethod;
        entry.Interleaver = ~P.Interleaver.isTransparent;
        entry.R           = R_eff;
        entry.EbN0_1e4    = ebn0_req;
        entry.Shannon_EbN0 = shannon_dB;
        entry.Loss_dB     = loss_dB;

        Data(end+1) = entry; %#ok<AGROW>
    end

    if isempty(Data)
        warning('Не удалось получить валидные точки для BER = 10^-4.');
        TableResults = [];
        FigHandle = [];
        return;
    end

    % Вывод красивой таблицы в Command Window
    fprintf('%-28s | %-6s | %-12s | %-5s | %-8s | %-10s | %-10s | %-8s\n', ...
        'Конфигурация', 'Мод.', 'Кодер', 'Rate', 'R(б/с/Гц)', 'Eb/N0(дБ)', 'Шеннон(дБ)', 'Запас(дБ)');
    fprintf('%s\n', repmat('-', 1, 105));
    for i = 1:length(Data)
        fprintf('%-28s | %-6s | %-12s | %-5.2f | %-8.3f | %-10.2f | %-10.2f | %-8.2f\n', ...
            Data(i).Name, sprintf('%s-%d', Data(i).Modulation, Data(i).Order), ...
            Data(i).Code, Data(i).Rate, Data(i).R, Data(i).EbN0_1e4, ...
            Data(i).Shannon_EbN0, Data(i).Loss_dB);
    end
    fprintf('%s\n\n', repmat('=', 1, 105));

    % Построение графика
    FigHandle = figure('Name', 'Шенноновская эффективность сигнально-кодовых конструкций', ...
                       'Color', 'w', 'Position', [100, 100, 950, 650]);
    hold on; box on; grid on; grid minor;

    % Кривая предела Шеннона: R от -2 дБ до +20 дБ
    R_curve = linspace(0.05, 5.5, 300);
    EbN0_shannon_curve = 10 * log10((2.^R_curve - 1) ./ R_curve);

    hShannon = plot(EbN0_shannon_curve, R_curve, 'k--', 'LineWidth', 2.5, ...
        'DisplayName', 'Предел Шеннона (C = W \cdot log_2(1 + SNR))');

    % Асимптота предела Шеннона при R -> 0: ln(2) = -1.59 dB
    xline(-1.59, 'Color', [0.5 0.5 0.5], 'LineStyle', ':', 'LineWidth', 1.2, ...
        'DisplayName', 'Абсолютный предел Шеннона (-1.59 дБ)');

    % Нанесение точек результатов
    colors = lines(max(7, length(Data)));
    markers = {'o', 's', '^', 'd', 'v', 'p', 'h', '*'};

    for i = 1:length(Data)
        mIdx = mod(i-1, length(markers)) + 1;
        cIdx = mod(i-1, size(colors, 1)) + 1;

        plot(Data(i).EbN0_1e4, Data(i).R, markers{mIdx}, ...
            'MarkerFaceColor', colors(cIdx, :), ...
            'MarkerEdgeColor', 'k', ...
            'MarkerSize', 9, 'LineWidth', 1.2, ...
            'DisplayName', sprintf('%s (R=%.2f, Eb/N0=%.2f дБ)', ...
                strrep(Data(i).Name, '_', '\_'), Data(i).R, Data(i).EbN0_1e4));

        % Текстовая метка около точки (отключена, чтобы не накладывалась друг на друга)
        % text(Data(i).EbN0_1e4 + 0.2, Data(i).R, ...
        %     sprintf(' %s (%.1f дБ)', strrep(Data(i).Name, '_', ' '), Data(i).EbN0_1e4), ...
        %     'FontSize', 8, 'Interpreter', 'none');
    end

    xlabel('Удельные энергетические затраты E_b / N_0 (дБ)', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('Спектральная эффективность R (бит/с/Гц)', 'FontSize', 12, 'FontWeight', 'bold');
    title({'Плоскость шенноновской эффективности сигнально-кодовых конструкций', ...
           'Сравнение требуемого E_b/N_0 при BER = 10^{-4}'}, ...
           'FontSize', 13, 'FontWeight', 'bold');

    xlim([-3, 16]);
    ylim([0, 5]);

    legend('Location', 'southeast', 'FontSize', 8);

    TableResults = struct2table(Data);
end
