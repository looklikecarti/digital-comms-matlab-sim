function RunExperiment(expNum)
% RunExperiment - Удобный запуск моделирования экспериментов Лабораторной работы №1.
%
% Использование:
%   RunExperiment(1)     - Запуск Эксперимента 1 (ФМ-4 и КАМ-16, со свёрточным кодом и без, 3 типа решений)
%   RunExperiment(2)     - Запуск Эксперимента 2 (Зависимость BER/FER свёрточного кода от длины блока)
%   RunExperiment(3)     - Запуск Эксперимента 3 (LDPC DVB-S2, с/без перемежителя, 3 типа решений)
%   RunExperiment('all') - Последовательный запуск всех трёх экспериментов
%   RunExperiment('plot')- Отрисовка всех графиков и плоскости Шеннона по уже рассчитанным данным

    if nargin == 0
        expNum = 1;
    end

    if ischar(expNum) && strcmpi(expNum, 'plot')
        disp('=== Построение кривых BER/FER и плоскости Шеннона ===');
        if exist('Results_Exp1', 'dir')
            DrawBERAndFER('Results_Exp1');
        end
        if exist('Results_Exp2', 'dir')
            DrawBERAndFER('Results_Exp2');
        end
        if exist('Results_Exp3', 'dir')
            DrawBERAndFER('Results_Exp3');
        end
        PlotShannonPlane({'Results_Exp1', 'Results_Exp2', 'Results_Exp3'});
        return;
    end

    if (ischar(expNum) && strcmpi(expNum, 'all')) || isequal(expNum, 0)
        exps = [1, 2, 3];
    else
        exps = expNum;
    end

    for e = exps
        switch e
            case 1
                fprintf('\n=======================================================\n');
                fprintf('   ЗАПУСК ЭКСПЕРИМЕНТА 1: QPSK и 16-QAM (Conv / Uncoded)\n');
                fprintf('=======================================================\n');
                Main(1, 1, 'Russian', 'Setup_Exp1.m');
                DrawBERAndFER('Results_Exp1');

            case 2
                fprintf('\n=======================================================\n');
                fprintf('   ЗАПУСК ЭКСПЕРИМЕНТА 2: Зависимость от длины блока\n');
                fprintf('=======================================================\n');
                Main(1, 1, 'Russian', 'Setup_Exp2.m');
                DrawBERAndFER('Results_Exp2');

            case 3
                fprintf('\n=======================================================\n');
                fprintf('   ЗАПУСК ЭКСПЕРИМЕНТА 3: LDPC DVB-S2 (16APSK, R=2/3)\n');
                fprintf('=======================================================\n');
                Main(1, 1, 'Russian', 'Setup_Exp3.m');
                DrawBERAndFER('Results_Exp3');

            otherwise
                error('Неизвестный номер эксперимента: %s. Допустимы 1, 2, 3 или ''all''.', num2str(e));
        end
    end

    % По завершении построим итоговую плоскость Шеннона
    PlotShannonPlane({'Results_Exp1', 'Results_Exp2', 'Results_Exp3'});
end
