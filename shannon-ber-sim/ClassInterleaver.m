classdef ClassInterleaver < handle
    properties (SetAccess = private) % Переменные из параметров
        % Нужно ли выполнять перемежение и деперемежение
            isTransparent;
        % Число строк и столбцов перемежителя DVB-S2
            Rows;
            Columns;
        % Переменная управления языком вывода информации для пользователя
            LogLanguage;
    end
    properties (SetAccess = private) % Вычисляемые переменные
    end
    methods
        function obj = ClassInterleaver(Params, LogLanguage) % Конструктор
            Interleaver = Params.Interleaver;
            obj.isTransparent = Interleaver.isTransparent;
            obj.LogLanguage = LogLanguage;

            if obj.isTransparent
                return
            end

            if isfield(Interleaver, 'Columns') && ~isempty(Interleaver.Columns)
                obj.Columns = Interleaver.Columns;
            else
                obj.Columns = log2(Params.Mapper.ModulationOrder);
            end

            if isfield(Interleaver, 'Rows') && ~isempty(Interleaver.Rows)
                obj.Rows = Interleaver.Rows;
            else
                obj.Rows = [];
            end
        end

        function OutData = StepTx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end

            C = obj.Columns;
            if ~isempty(obj.Rows)
                R = obj.Rows;
            else
                R = length(InData) / C;
            end

            M = reshape(InData, R, C);
            OutData = reshape(M.', [], 1);
        end

        function OutData = StepRx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end

            C = obj.Columns;
            if ~isempty(obj.Rows)
                R = obj.Rows;
            else
                R = length(InData) / C;
            end

            M = reshape(InData, C, R).';
            OutData = reshape(M, [], 1);
        end
    end
end
