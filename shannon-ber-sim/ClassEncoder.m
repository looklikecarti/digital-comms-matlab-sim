classdef ClassEncoder < handle
    properties (SetAccess = private) % Переменные из параметров
        % Нужно ли выполнять кодирование и декодирование
            isTransparent;
        % Тип помехоустойчивого кодирования: 'Convolutional' | 'LDPC'
            Type;
        % Скорость кодирования
            Rate;
        % Способ вынесения решений демодулятором: 'Hard decision' | 'Log-likelihood ratio' | 'Approximate log-likelihood ratio'
            DecisionMethod;
        % Параметры свёрточного кода
            Trellis;
            TerminationMethod;
            TracebackDepth;
        % Параметры LDPC кода
            MaxNumIterations;
        % Переменная управления языком вывода информации для пользователя
            LogLanguage;
    end
    properties (SetAccess = private) % Вычисляемые переменные
        EncoderObj;
        DecoderObj;
    end
    methods
        function obj = ClassEncoder(Params, LogLanguage) % Конструктор
            Encoder = Params.Encoder;
            obj.isTransparent = Encoder.isTransparent;
            obj.LogLanguage   = LogLanguage;

            if obj.isTransparent
                obj.Rate = 1;
                return
            end

            obj.Type           = Encoder.Type;
            obj.Rate           = Encoder.Rate;
            obj.DecisionMethod = Params.Mapper.DecisionMethod;

            if strcmpi(obj.Type, 'Convolutional')
                obj.Trellis           = Encoder.Trellis;
                obj.TerminationMethod = Encoder.TerminationMethod;
                obj.TracebackDepth    = Encoder.TracebackDepth;

                obj.EncoderObj = comm.ConvolutionalEncoder( ...
                    'TrellisStructure', obj.Trellis, ...
                    'TerminationMethod', obj.TerminationMethod);

                if strcmpi(obj.DecisionMethod, 'Hard decision')
                    inputFormat = 'Hard';
                else
                    inputFormat = 'Unquantized';
                end

                obj.DecoderObj = comm.ViterbiDecoder( ...
                    'TrellisStructure', obj.Trellis, ...
                    'InputFormat', inputFormat, ...
                    'TerminationMethod', obj.TerminationMethod, ...
                    'TracebackDepth', obj.TracebackDepth);

            elseif strcmpi(obj.Type, 'LDPC')
                obj.MaxNumIterations = Encoder.MaxNumIterations;
                H = dvbs2ldpc(obj.Rate);

                obj.EncoderObj = comm.LDPCEncoder(H);
                obj.DecoderObj = comm.LDPCDecoder(H, ...
                    'MaximumIterationCount', obj.MaxNumIterations, ...
                    'IterationTerminationCondition', 'Parity check satisfied');
            end
        end

        function OutData = StepTx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end

            OutData = obj.EncoderObj(InData);
        end

        function OutData = StepRx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end

            if strcmpi(obj.Type, 'Convolutional')
                OutData = obj.DecoderObj(double(InData));
            elseif strcmpi(obj.Type, 'LDPC')
                if strcmpi(obj.DecisionMethod, 'Hard decision')
                    llr = (1 - 2 * double(InData)) * 10;
                    OutData = obj.DecoderObj(llr);
                else
                    OutData = obj.DecoderObj(double(InData));
                end
            end
        end
    end
end
