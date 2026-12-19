function Params = CalcAndCheckParams(inParams, LogLanguage)
%
% В этой функции проверяется правильность установки комбинаций параметров
% и вычисляются зависимые параметры объектов перед созданием.

    Params = inParams;

    % Если кодирование выключено:
    if Params.Encoder.isTransparent
        Params.Encoder.Rate = 1;
        % Принудительно ставим Hard decision, так как без декодера
        % демодулятор должен выносить битовые решения:
        Params.Mapper.DecisionMethod = 'Hard decision';

        % Проверка кратности числа информационных бит размеру символа log2(M):
        log2M = log2(Params.Mapper.ModulationOrder);
        if mod(Params.Source.NumBitsPerFrame, log2M) > 0
            if strcmp(LogLanguage, 'Russian')
                error('В модулятор поступает число бит не кратное log2(M).');
            else
                error('The number of bits at the input of the mapper is not multiple of log2(M).');
            end
        end

        % Начальная точка для некодированных сигналов
        if ~isfield(Params.BER, 'h2dBInit') || isempty(Params.BER.h2dBInit) || Params.BER.h2dBInit == 8.4
            if Params.Mapper.ModulationOrder == 4
                Params.BER.h2dBInit = 2.0; % QPSK
            else
                Params.BER.h2dBInit = 6.0; % 16-QAM
            end
        end
    else
        % Кодирование включено
        if strcmpi(Params.Encoder.Type, 'LDPC')
            % Для LDPC DVB-S2 нормальный кадр Nldpc = 64800 бит:
            Nldpc = 64800;
            K = round(Nldpc * Params.Encoder.Rate);
            Params.Source.NumBitsPerFrame = K;

            % Настройка перемежителя DVB-S2
            log2M = log2(Params.Mapper.ModulationOrder);
            if isempty(Params.Interleaver.Columns)
                Params.Interleaver.Columns = log2M;
            end
            if isempty(Params.Interleaver.Rows)
                Params.Interleaver.Rows = Nldpc / Params.Interleaver.Columns;
            end

            % Для созвездий APSK согласуем CodeIdentifier со скоростью кодирования
            if strcmpi(Params.Mapper.Type, 'APSK')
                rate = Params.Encoder.Rate;
                if abs(rate - 2/3) < 1e-4
                    Params.Mapper.CodeIdentifier = '2/3';
                elseif abs(rate - 3/4) < 1e-4
                    Params.Mapper.CodeIdentifier = '3/4';
                elseif abs(rate - 4/5) < 1e-4
                    Params.Mapper.CodeIdentifier = '4/5';
                elseif abs(rate - 5/6) < 1e-4
                    Params.Mapper.CodeIdentifier = '5/6';
                elseif abs(rate - 8/9) < 1e-4
                    Params.Mapper.CodeIdentifier = '8/9';
                elseif abs(rate - 9/10) < 1e-4
                    Params.Mapper.CodeIdentifier = '9/10';
                end
            end

            % Начальная точка для LDPC DVB-S2:
            if ~isfield(Params.BER, 'h2dBInit') || isempty(Params.BER.h2dBInit) || Params.BER.h2dBInit == 8.4
                if strcmpi(Params.Mapper.DecisionMethod, 'Hard decision')
                    Params.BER.h2dBInit = 3.0;
                else
                    Params.BER.h2dBInit = 1.5;
                end
            end

        elseif strcmpi(Params.Encoder.Type, 'Convolutional')
            % Для свёрточного кода со скоростью 1/2:
            log2M = log2(Params.Mapper.ModulationOrder);
            codedBits = round(Params.Source.NumBitsPerFrame / Params.Encoder.Rate);
            if mod(codedBits, log2M) > 0
                reqBits = ceil(codedBits / log2M) * log2M;
                Params.Source.NumBitsPerFrame = round(reqBits * Params.Encoder.Rate);
            end

            % Начальная точка для свёрточного кода:
            if ~isfield(Params.BER, 'h2dBInit') || isempty(Params.BER.h2dBInit) || Params.BER.h2dBInit == 8.4
                if Params.Mapper.ModulationOrder == 4
                    % QPSK
                    if strcmpi(Params.Mapper.DecisionMethod, 'Hard decision')
                        Params.BER.h2dBInit = 1.0;
                    else
                        Params.BER.h2dBInit = 0.0;
                    end
                else
                    % 16-QAM
                    if strcmpi(Params.Mapper.DecisionMethod, 'Hard decision')
                        Params.BER.h2dBInit = 4.0;
                    else
                        Params.BER.h2dBInit = 2.0;
                    end
                end
            end
        end
    end
end
