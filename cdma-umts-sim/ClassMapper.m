classdef ClassMapper < handle
    properties (SetAccess = private) % Переменные из параметров
        % Нужно ли выполнять модуляцию и демодуляцию
            isTransparent;
        % Тип сигнального созвездия: QAM | PSK | APSK | DPSK
            Type;
        % Размер сигнального созвездия
            ModulationOrder;
        % Ротация сигнального созвездия
            PhaseOffset;
        % Тип отображения бит на точки сигнального созвездия: Binary | Gray
            SymbolMapping;
        % Вариант принятия решений о модуляционных символах: Hard decision
        % | Log-likelihood ratio | Approximate log-likelihood ratio
            DecisionMethod;
        % Идентификатор кода для DVB-S2 APSK
            CodeIdentifier;
        % Переменная управления языком вывода информации для пользователя
            LogLanguage;
    end
    properties (SetAccess = private) % Вычисляемые переменные
        % Массив точек сигнального созвездия и соответствующий ему массив бит
            Constellation;
            Bits;
        % Часто используемое значение
            log2M;
        % Объекты для модуляции/демодуляции
            Mapper;
            DeMapper;
    end
    methods
        function obj = ClassMapper(Params, LogLanguage) % Конструктор
            Mapper = Params.Mapper;
            obj.isTransparent   = Mapper.isTransparent;
            obj.Type            = Mapper.Type;
            obj.ModulationOrder = Mapper.ModulationOrder;
            obj.PhaseOffset     = Mapper.PhaseOffset;
            obj.SymbolMapping   = Mapper.SymbolMapping;
            obj.DecisionMethod  = Mapper.DecisionMethod;
            obj.LogLanguage     = LogLanguage;

            if isfield(Mapper, 'CodeIdentifier') && ~isempty(Mapper.CodeIdentifier)
                obj.CodeIdentifier = Mapper.CodeIdentifier;
            else
                obj.CodeIdentifier = '2/3';
            end

            obj.log2M = log2(obj.ModulationOrder);

            if strcmpi(obj.SymbolMapping, 'Binary')
                SymbolMapping = 'bin';
            else
                SymbolMapping = 'gray';
            end

            if strcmpi(obj.DecisionMethod, 'Hard decision')
                DecisionMethod = 'bit';
            elseif strcmpi(obj.DecisionMethod, 'Log-likelihood ratio')
                DecisionMethod = 'llr';
            elseif strcmpi(obj.DecisionMethod, 'Approximate log-likelihood ratio')
                DecisionMethod = 'approxllr';
            else
                DecisionMethod = 'bit';
            end

            if strcmpi(obj.Type, 'QAM')
                obj.Mapper.step = @(x) qammod( ...
                    x, ...
                    obj.ModulationOrder, ...
                    SymbolMapping, ...
                    "InputType", "bit");

                if strcmpi(DecisionMethod, 'bit')
                    obj.DeMapper.step = @(y, nvar) qamdemod( ...
                        y, ...
                        obj.ModulationOrder, ...
                        SymbolMapping, ...
                        "OutputType", "bit");
                else
                    obj.DeMapper.step = @(y, nvar) qamdemod( ...
                        y, ...
                        obj.ModulationOrder, ...
                        SymbolMapping, ...
                        "NoiseVariance", nvar, ...
                        "OutputType", DecisionMethod);
                end

            elseif strcmpi(obj.Type, 'PSK')
                obj.Mapper.step = @(x) pskmod( ...
                    x, ...
                    obj.ModulationOrder, ...
                    obj.PhaseOffset, ...
                    SymbolMapping, ...
                    "InputType", "bit");

                if strcmpi(DecisionMethod, 'bit')
                    obj.DeMapper.step = @(y, nvar) pskdemod( ...
                        y, ...
                        obj.ModulationOrder, ...
                        obj.PhaseOffset, ...
                        SymbolMapping, ...
                        "OutputType", "bit");
                else
                    obj.DeMapper.step = @(y, nvar) pskdemod( ...
                        y, ...
                        obj.ModulationOrder, ...
                        obj.PhaseOffset, ...
                        SymbolMapping, ...
                        "NoiseVariance", nvar, ...
                        "OutputType", DecisionMethod);
                end

            elseif strcmpi(obj.Type, 'DPSK')
                % Дифференциальная модуляция (DBPSK, DQPSK)
                obj.Mapper.step = @(x) dpskmod( ...
                    bi2de(reshape(x, obj.log2M, []).', 'left-msb'), ...
                    obj.ModulationOrder, ...
                    obj.PhaseOffset);

                obj.DeMapper.step = @(y, nvar) reshape( ...
                    de2bi(dpskdemod(y, obj.ModulationOrder, obj.PhaseOffset), obj.log2M, 'left-msb').', ...
                    [], 1);

            elseif strcmpi(obj.Type, 'APSK')
                obj.Mapper.step = @(x) dvbsapskmod( ...
                    x, ...
                    obj.ModulationOrder, ...
                    's2', ...
                    obj.CodeIdentifier, ...
                    'InputType', 'bit', ...
                    'UnitAveragePower', true);

                obj.DeMapper.step = @(y, nvar) dvbsapskdemod( ...
                    y, ...
                    obj.ModulationOrder, ...
                    's2', ...
                    obj.CodeIdentifier, ...
                    'UnitAveragePower', true, ...
                    'NoiseVariance', nvar, ...
                    'OutputType', DecisionMethod);
            end

            if obj.isTransparent
                obj.Bits = 1;
                obj.Constellation = 1;
            elseif strcmpi(obj.Type, 'DPSK')
                obj.Bits = de2bi(0:obj.ModulationOrder-1, obj.log2M, 'left-msb').';
                obj.Constellation = exp(1i * (2 * pi * (0:obj.ModulationOrder-1)' / obj.ModulationOrder + obj.PhaseOffset));
            else
                obj.Bits = de2bi(0:obj.ModulationOrder-1, obj.log2M, 'left-msb').';
                obj.Constellation = obj.Mapper.step(obj.Bits(:));
            end
        end

        function OutData = StepTx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end
            OutData = obj.Mapper.step(InData);
        end

        function OutData = StepRx(obj, InData, InstChannelParams)
            if obj.isTransparent
                OutData = InData;
                return
            end
            nvar = InstChannelParams.Variance;
            demodOut = obj.DeMapper.step(InData, nvar);
            % Всегда возвращаем вектор-столбец
            OutData = demodOut(:);
        end
    end
end