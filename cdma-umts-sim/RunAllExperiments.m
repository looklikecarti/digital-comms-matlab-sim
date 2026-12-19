% RUNALLEXPERIMENTS Скрипт последовательного запуска исследований
%   Запускает исследования 3 и 4 (Исследования 1 и 2 уже полностью рассчитаны!)
clear; clc; close all;

expToRun = [3, 4]; % 1 и 2 уже посчитаны!

currDir = fileparts(mfilename('fullpath'));
addpath(currDir);

if ismember(1, expToRun)
    disp('========================================================');
    disp('>>> ЗАПУСК ИССЛЕДОВАНИЯ 1: Помехоустойчивость CDMA в АБГШ');
    disp('========================================================');
    SetActiveExp(currDir, 1);
    Main();
    Plot_Exp1();
end

if ismember(2, expToRun)
    disp('========================================================');
    disp('>>> ЗАПУСК ИССЛЕДОВАНИЯ 2: Влияние SF и типа канала (EPA, EVA, ETU)');
    disp('========================================================');
    SetActiveExp(currDir, 2);
    Main();
    Plot_Exp2();
end

if ismember(3, expToRun)
    disp('========================================================');
    disp('>>> ЗАПУСК ИССЛЕДОВАНИЯ 3: Влияние скремблирования');
    disp('========================================================');
    SetActiveExp(currDir, 3);
    Main();
    Plot_Exp3();
end

if ismember(4, expToRun)
    disp('========================================================');
    disp('>>> ЗАПУСК ИССЛЕДОВАНИЯ 4: Эффективность Rake-приёмника');
    disp('========================================================');
    SetActiveExp(currDir, 4);
    Main();
    Plot_Exp4();
end

disp('========================================================');
disp('>>> ВСЕ РАСЧЁТЫ И ПОСТРОЕНИЕ ГРАФИКОВ ЗАВЕРШЕНЫ!');
disp('========================================================');

function SetActiveExp(currDir, expNum)
    setupPath = fullfile(currDir, 'Setup.m');
    fid = fopen(setupPath, 'w');
    fprintf(fid, 'function Params = Setup()\n    Params = Setup_Exp%d();\nend\n', expNum);
    fclose(fid);
    clear Setup;
    rehash;
end
