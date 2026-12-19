% TEST_SMOKE Проверка работоспособности модели CDMA для всех 4 экспериментов
clear; clc;

addpath(fileparts(mfilename('fullpath')));

disp('=== 1. Проверка GenScrCode ===');
S = GenScrCode(1);
assert(length(S) == 38400, 'GenScrCode должен возвращать 38400 отсчетов');
disp('GenScrCode OK!');

disp('=== 2. Проверка базового пайплайна: AWGN + QPSK, SF=256 ===');
Params.Common.NumWorkers = 1;
Params.Common.NumOneIterFrames = 2;
Params.Common.isRealTimeLogCWin = 0;
Params.Common.SaveDirName = 'Results_Smoke';
Params.Common.SaveFileName = 'Test_AWGN';

Params.Source.NumBitsPerFrame = 300;
Params.Encoder.isTransparent = true;
Params.Interleaver.isTransparent = true;
Params.Mapper.isTransparent = false;
Params.Mapper.Type = 'PSK';
Params.Mapper.ModulationOrder = 4;
Params.Mapper.DecisionMethod = 'Hard decision';

Params.CDMA.isTransparent = false;
Params.CDMA.SF = 256;
Params.CDMA.CodeRow = 2;
Params.CDMA.isScrambled = true;
Params.CDMA.ScrCodeNum = 1;
Params.CDMA.NumRakeRays = 1;
Params.CDMA.ChannelEstType = 'ideal';

Params.Filter.isTransparent = true;
Params.Sig.isTransparent = true;

Params.Channel.isTransparent = false;
Params.Channel.Type = 'AWGN';
Params.Channel.dtbyT = 0;
Params.Channel.dfbyRs = 0;

Params.BER.MinBER = 1e-2;
Params.BER.MinNumErBits = 10;
Params.BER.MinNumTrFrames = 5;
Params.BER.MaxNumTrBits = 1e5;
Params.BER.h2dBInit = 4;
Params.BER.h2dBInitStep = 1;

Params = SetParams(Params, 1, 'Russian');
Params = CalcAndCheckParams(Params, 'Russian');

[Objs, Ruler] = PrepareObjects(Params, 1, 1, 'Russian');

% Прогоним 1 итерацию кадров
Objs{1} = Main_LoopFun(Objs{1}, Ruler, 1);
disp('AWGN Frame processing OK!');
DeleteObjects(Objs, Ruler);

disp('=== 3. Проверка многолучевых каналов: EPA, EVA, ETU и Rake ===');
for chanType = {'EPA', 'EVA', 'ETU'}
    for nRays = [1, 2, 4]
        Params.Channel.Type = chanType{1};
        Params.CDMA.NumRakeRays = nRays;
        Params = SetParams(Params, 1, 'Russian');
        Params = CalcAndCheckParams(Params, 'Russian');
        [Objs, Ruler] = PrepareObjects(Params, 1, 1, 'Russian');
        Objs{1} = Main_LoopFun(Objs{1}, Ruler, 1);
        DeleteObjects(Objs, Ruler);
    end
end
disp('Multi-path and Rake processing for EPA, EVA, ETU OK!');
disp('=== ВСЕ SMOKE ТЕСТЫ ПРОЙДЕНЫ УСПЕШНО! ===');

function Objs = Main_LoopFun(Objs, Ruler, WorkerNum)
    for k = 1:Ruler.OneWorkerNumOneIterFrames(WorkerNum)
        Frame.TxData       = Objs.Source.Step();
        Frame.TxEncData    = Objs.Encoder.StepTx(Frame.TxData);
        Frame.TxIntData    = Objs.Interleaver.StepTx(Frame.TxEncData);
        Frame.TxModSymbols = Objs.Mapper.StepTx(Frame.TxIntData);
        Frame.TxChips      = Objs.CDMA.StepTx(Frame.TxModSymbols);
        Frame.TxFiltered   = Objs.Filter.StepTx(Frame.TxChips);
        Frame.TxSignal     = Objs.Sig.StepTx(Frame.TxFiltered);

        [Frame.RxSignal, InstChannelParams] = Objs.Channel.Step(Frame.TxSignal, Ruler.h2dB);

        Frame.RxFiltered   = Objs.Sig.StepRx(Frame.RxSignal);
        Frame.RxChips      = Objs.Filter.StepRx(Frame.RxFiltered);
        Frame.RxModSymbols = Objs.CDMA.StepRx(Frame.RxChips, InstChannelParams);
        Frame.RxIntData    = Objs.Mapper.StepRx(Frame.RxModSymbols, InstChannelParams);
        Frame.RxEncData    = Objs.Interleaver.StepRx(Frame.RxIntData);
        Frame.RxData       = Objs.Encoder.StepRx(Frame.RxEncData);

        Objs.Stat.Step(Frame);
    end
end
