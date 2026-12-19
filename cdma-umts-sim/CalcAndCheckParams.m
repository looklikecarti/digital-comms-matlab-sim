function Params = CalcAndCheckParams(inParams, LogLanguage)
% CALCANDCHECKPARAMS Проверка и согласование параметров до создания объектов

    Params = inParams;

    % При отключенном кодировании решение демодулятора должно быть жестким
    if Params.Encoder.isTransparent
        Params.Mapper.DecisionMethod = 'Hard decision';
    end

    % При использовании CDMA настраиваем длину кадра источника кратно 38400 чипам
    if isfield(Params, 'CDMA') && ~Params.CDMA.isTransparent
        Nc = 38400; % Фиксированная длина радиокадра UMTS
        SF = Params.CDMA.SF;
        log2M = log2(Params.Mapper.ModulationOrder);

        % Число символов и бит в одном кадре физического уровня
        Nsym = Nc / SF;
        Params.Source.NumBitsPerFrame = round(Nsym * log2M);

        % Формирующий фильтр в базовой модели CDMA считается согласованным/идеальным на чиповой сетке
        Params.Filter.isTransparent = true;
    else
        % Проверка кратности числа информационных бит размеру символа log2(M)
        if mod(Params.Source.NumBitsPerFrame, log2(Params.Mapper.ModulationOrder)) > 0
            if strcmp(LogLanguage, 'Russian')
                error('В модулятор поступает число бит не кратное log2(M).');
            else
                error('The number of bits at the input of the mapper is not multiple of log2(M).');
            end
        end
    end

    % Начальная точка по ОСШ h2dBInit при необходимости
    if ~isfield(Params.BER, 'h2dBInit') || isempty(Params.BER.h2dBInit)
        if Params.Mapper.ModulationOrder == 4
            Params.BER.h2dBInit = 0.0;
        else
            Params.BER.h2dBInit = 0.0;
        end
    end
end
