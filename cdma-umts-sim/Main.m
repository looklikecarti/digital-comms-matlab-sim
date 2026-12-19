function Main(FirstParamsNum, Step4ParamsNum, LogLanguage)
%
% Главный запускаемый файл модели
%   Входных переменных может быть 0, 1, 2 или 3. Значения по умолчанию:
%       FirstParamsNum = 1;
%       Step4ParamsNum = 1;
%       LogLanguage = 'Russian'.

    % Очистка command window, закрытие окон
        clc;
        close all;

    % Проверим количество входных переменных
        if ~(nargin >= 0 && nargin <= 3)
            error('Количество входных переменных Main должно быть 0, 1, 2 или 3.');
        end
        
    % Язык для лога
        if nargin >= 0 && nargin <= 2
            LogLanguage = 'Russian';
        else
            if ~(strcmp(LogLanguage, 'Russian') || strcmp(LogLanguage, 'English'))
                error('Недопустимое значение LogLanguage! Допустимые значения: Russian и English.');
            end
        end            

    % Значения FirstParamsNum, Step4ParamsNum   
        if nargin == 0
            FirstParamsNum = 1;
            Step4ParamsNum = 1;
        elseif nargin == 1
            Step4ParamsNum = 1;
        end
        
        % Считывание параметров эксперимента
        Params = Setup();

    % Определение номеров наборов параметров для расчета
        NumParams = length(Params);
        if nargin == 1
            kVals = FirstParamsNum;
        else
            kVals = FirstParamsNum : Step4ParamsNum : NumParams;
        end

    % Проверка значений kVals
        if (min(kVals) < 1) || (max(kVals) > NumParams)
            error('Недопустимое значение номера набора параметров');
        end
        
    % Цикл по наборам параметров
        for k = kVals
            % Установка значений параметров по умолчанию
                Params{k} = SetParams(Params{k}, k, LogLanguage);

            % Вычисление и проверка параметров
                Params{k} = CalcAndCheckParams(Params{k}, LogLanguage);

            % Инициализация объектов
                [Objs, Ruler] = PrepareObjects(Params{k}, k, ...
                    NumParams, LogLanguage);

            % Режим параллельных вычислений (при необходимости)
                Ruler.StartParallel();

            % Сброс генераторов случайных чисел в начальное состояние
                Ruler.ResetRandStreams();
                
            % Цикл моделирования для одного набора параметров
                while ~Ruler.isStop
                    % Обработка очередной порции кадров
                        if Ruler.NumWorkers > 1
                            parfor n = 1:Ruler.NumWorkers
                                Objs{n} = LoopFun(Objs{n}, Ruler, n);
                            end
                        else
                            Objs{1} = LoopFun(Objs{1}, Ruler, 1);
                        end

                    % Обработка результатов
                        isPointFinished = Ruler.Step(Objs);
                        
                    % Сохранение результатов при окончании расчёта точки
                        if isPointFinished
                            Ruler.Saves(Objs, Params{k});
                        end
                end

            % Остановка параллельных вычислений
                if isequal(k, kVals(end))
                    Ruler.StopParallel();
                end

            % Удаление объектов
                DeleteObjects(Objs, Ruler);
        end

end

function Objs = LoopFun(inObjs, Ruler, WorkerNum)
% Цикл моделирования для одной порции кадров

    % Для корректной работы объектов типа handle
        Objs = inObjs;

    % Цикл по количеству кадров в итерации
        for k = 1:Ruler.OneWorkerNumOneIterFrames(WorkerNum)
            % Передатчик
                % 1. Генерирование информационных бит
                    Frame.TxData       = Objs.Source.Step();
                % 2. Помехоустойчивое кодирование
                    Frame.TxEncData    = Objs.Encoder.StepTx(Frame.TxData);
                % 3. Перемежение
                    Frame.TxIntData    = Objs.Interleaver.StepTx(Frame.TxEncData);
                % 4. Отображение на модуляционные символы (Mapper)
                    Frame.TxModSymbols = Objs.Mapper.StepTx(Frame.TxIntData);
                % 4.1. CDMA расширение и скремблирование
                    Frame.TxChips      = Objs.CDMA.StepTx(Frame.TxModSymbols);
                % 5. Формирующий RRC-фильтр
                    Frame.TxFiltered   = Objs.Filter.StepTx(Frame.TxChips);
                % 6. Генератор сигнала (Sig)
                    Frame.TxSignal     = Objs.Sig.StepTx(Frame.TxFiltered);

            % Канал связи
                [Frame.RxSignal, InstChannelParams] = Objs.Channel.Step(...
                    Frame.TxSignal, Ruler.h2dB);

            % Приёмник
                % 7. Обработка принятого сигнала (Sig)
                    Frame.RxFiltered   = Objs.Sig.StepRx(Frame.RxSignal);
                % 8. Согласованный RRC-фильтр и децимация (Filter Rx)
                    Frame.RxChips      = Objs.Filter.StepRx(Frame.RxFiltered);
                % 8.1. DeCDMA (Rake-приёмник / ZF эквалайзер, дескремблирование, дерасширение)
                    Frame.RxModSymbols = Objs.CDMA.StepRx(Frame.RxChips, InstChannelParams);
                % 9. Демодуляция (DeMapper)
                    Frame.RxIntData    = Objs.Mapper.StepRx( ...
                        Frame.RxModSymbols, InstChannelParams);
                % 10. Деперемежение
                    Frame.RxEncData    = Objs.Interleaver.StepRx(Frame.RxIntData);
                % 11. Помехоустойчивое декодирование
                    Frame.RxData       = Objs.Encoder.StepRx(Frame.RxEncData);

            % Сбор статистики по текущему кадру
                Objs.Stat.Step(Frame);
        end
end