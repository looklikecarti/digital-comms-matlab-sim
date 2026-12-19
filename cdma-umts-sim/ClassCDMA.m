classdef ClassCDMA < handle
% CLASSCDMA Класс расширения спектра и скремблирования стандарта UMTS (WCDMA)
%   Реализует:
%     1. Расширение спектра на передаче (модулированные строки Адамара)
%     2. Комплексное скремблирование кадров 38400 чипов (GenScrCode)
%     3. Rake-приёмник во временной области с N пальцами и ZF-эквалайзером

    properties (SetAccess = private)
        isTransparent;     % Признак прозрачности (включен/выключен)
        SF;                % Коэффициент расширения (4, 8, 16, 32, 64, 128, 256)
        CodeRow;           % Номер строки матрицы Адамара
        isScrambled;       % Флаг наличия скремблирования
        ScrCodeNum;        % Номер скремблирующей последовательности (1..512)
        NumRakeRays;       % Количество обрабатываемых лучей (1..4, 1 = single-ray ZF)
        ChannelEstType;    % Тип оценки канала ('ideal')
        LogLanguage;       % Язык лога
    end

    properties (SetAccess = private)
        HadamardCode;      % Вектор каналообразующего кода (1 x SF)
        ScrSequence;       % Нормированная комплексная последовательность скремблирования (38400 x 1)
        Nc;                % Длина кадра в чипах (38400)
        Nsym;              % Число символов в одном кадре (38400 / SF)
    end

    methods
        function obj = ClassCDMA(Params, Objs, LogLanguage)
            if isfield(Params, 'CDMA')
                CDMA = Params.CDMA;
            else
                CDMA.isTransparent = true;
            end

            obj.isTransparent  = CDMA.isTransparent;
            obj.LogLanguage    = LogLanguage;

            if obj.isTransparent
                return;
            end

            obj.SF             = CDMA.SF;
            obj.CodeRow        = CDMA.CodeRow;
            obj.isScrambled    = CDMA.isScrambled;
            obj.ScrCodeNum     = CDMA.ScrCodeNum;
            obj.NumRakeRays    = CDMA.NumRakeRays;
            obj.ChannelEstType = CDMA.ChannelEstType;

            obj.Nc = 38400;
            obj.Nsym = obj.Nc / obj.SF;

            % 1. Каналообразующий код (строка матрицы Адамара)
            H = hadamard(obj.SF);
            if obj.CodeRow < 1 || obj.CodeRow > obj.SF
                obj.CodeRow = min(2, obj.SF);
            end
            obj.HadamardCode = H(obj.CodeRow, :);

            % 2. Скремблирующая последовательность (GenScrCode)
            % Нормируем на sqrt(2), чтобы средняя мощность скремблирующего чипа была 1
            if obj.isScrambled
                rawScr = GenScrCode(obj.ScrCodeNum);
                obj.ScrSequence = (rawScr(:)) / sqrt(2);
            else
                obj.ScrSequence = ones(obj.Nc, 1);
            end
        end

        function OutChips = StepTx(obj, InSymbols)
            if obj.isTransparent
                OutChips = InSymbols;
                return;
            end

            % Проверка размера
            numSyms = length(InSymbols);
            numFrames = ceil(numSyms / obj.Nsym);
            if numFrames * obj.Nsym ~= numSyms
                % Дополнение нулями до целого числа кадров
                InSymbols = [InSymbols; zeros(numFrames * obj.Nsym - numSyms, 1)];
            end

            % 1. Процедура расширения (Spreading)
            % Каждый символ модулируется последовательностью Адамара длины SF
            chips = kron(InSymbols, obj.HadamardCode.');

            % 2. Процедура скремблирования (Scrambling)
            if obj.isScrambled
                totalChips = length(chips);
                % Периодическое повторение скремблирующего кода на каждый кадр 10 мс
                scrFull = repmat(obj.ScrSequence, numFrames, 1);
                chips = chips .* scrFull(1:totalChips);
            end

            OutChips = chips;
        end

        function OutSymbols = StepRx(obj, InChips, InstChannelParams)
            if obj.isTransparent
                OutSymbols = InChips;
                return;
            end

            % Идеальная оценка импульсной характеристики канала
            h = InstChannelParams.h;
            filtDelay = InstChannelParams.filtDelay;
            Npad = InstChannelParams.Npad;
            rx_ext = InstChannelParams.rx_ext;

            % Поиск локальных максимумов (лучей) импульсной характеристики
            abs_h = abs(h);
            is_peak = false(size(abs_h));
            for i = 1:length(abs_h)
                l = 0; r = 0;
                if i > 1, l = abs_h(i-1); end
                if i < length(abs_h), r = abs_h(i+1); end
                if abs_h(i) >= l && abs_h(i) >= r && abs_h(i) > 0.005
                    is_peak(i) = true;
                end
            end
            peak_indices = find(is_peak);
            if isempty(peak_indices)
                [~, peak_indices] = max(abs_h);
            else
                [~, sort_order] = sort(abs_h(peak_indices), 'descend');
                peak_indices = peak_indices(sort_order);
            end

            % Выбираем первые N лучей (N = NumRakeRays, от 1 до 4)
            K_use = min(obj.NumRakeRays, length(peak_indices));
            selected_peaks = peak_indices(1:K_use);

            combined_sym = zeros(obj.Nsym, 1);
            sum_weights = 0;

            I_start = 1 + Npad + filtDelay;

            for k = 1:K_use
                idx = selected_peaks(k);
                delay_chips = idx - 1 - filtDelay;
                alpha = h(idx);

                % Извлекаем кадр, синхронизированный с k-м лучом
                idx_frame = (I_start + delay_chips) : (I_start + delay_chips + obj.Nc - 1);
                % Защита от выхода за границы массива
                if idx_frame(1) < 1 || idx_frame(end) > length(rx_ext)
                    continue;
                end
                r_finger = rx_ext(idx_frame);

                % Дескремблирование
                if obj.isScrambled
                    r_finger = r_finger .* conj(obj.ScrSequence);
                end

                % Дерасширение (декодирование каналообразующим кодом Адамара)
                r_mat = reshape(r_finger, obj.SF, obj.Nsym);
                u_k = (obj.HadamardCode * r_mat).' / obj.SF;

                % Накопление в Rake-приёмнике (MRC веса alpha*)
                combined_sym = combined_sym + conj(alpha) * u_k;
                sum_weights = sum_weights + abs(alpha)^2;
            end

            % ZF-нормализация (сохранение масштаба созвездия)
            if sum_weights > 0
                OutSymbols = combined_sym / sum_weights;
            else
                OutSymbols = combined_sym;
            end
        end
    end
end
