function Params = Setup_Exp3()
% SETUP_EXP3 Исследование 3: Влияние скремблирующей последовательности
%   Параметры: оценка канала – идеальная, эквалайзер – ZF (1 луч),
%   модуляция – ФМ-4 (и КАМ-16), SF = 256, каналы – EPA, EVA, ETU.
%   Сравнение: со скремблированием и без скремблирования.

    k = 0;

    BaseParams.Common.SaveDirName        = 'Results_Exp3';
    BaseParams.Common.NumWorkers         = 6;
    BaseParams.Common.NumOneIterFrames   = 60;
    BaseParams.Common.isRealTimeLogCWin  = 1;

    BaseParams.Source.NumBitsPerFrame    = 300;
    BaseParams.Encoder.isTransparent     = true;
    BaseParams.Interleaver.isTransparent = true;
    BaseParams.Sig.isTransparent         = true;
    BaseParams.Filter.isTransparent      = true;

    BaseParams.Channel.isTransparent     = false;
    BaseParams.Channel.dtbyT             = 0;
    BaseParams.Channel.dfbyRs            = 0;

    BaseParams.CDMA.isTransparent        = false;
    BaseParams.CDMA.SF                   = 256;
    BaseParams.CDMA.CodeRow              = 2;
    BaseParams.CDMA.ScrCodeNum           = 1;
    BaseParams.CDMA.NumRakeRays          = 1; % ZF эквалайзер
    BaseParams.CDMA.ChannelEstType       = 'ideal';

    BaseParams.Mapper.isTransparent      = false;
    BaseParams.Mapper.Type               = 'PSK';
    BaseParams.Mapper.ModulationOrder    = 4;
    BaseParams.Mapper.DecisionMethod     = 'Hard decision';

    BaseParams.BER.MinBER                = 1e-4;
    BaseParams.BER.MinNumErBits          = 300;
    BaseParams.BER.MinNumTrFrames        = 100;
    BaseParams.BER.MaxNumTrBits          = 1.5e6;
    BaseParams.BER.h2dBInit              = 0.0;
    BaseParams.BER.h2dBInitStep          = 2.0;
    BaseParams.BER.h2dBMax               = 25;

    channels = {'EPA', 'EVA', 'ETU'};

    for ch = 1:length(channels)
        chanName = channels{ch};

        % 1. Со скремблированием (ФМ-4)
        k = k + 1;
        Params{k} = BaseParams;
        Params{k}.Channel.Type = chanName;
        Params{k}.CDMA.isScrambled = true;
        Params{k}.Common.SaveFileName = sprintf('%s_QPSK_WithScr', chanName);

        % 2. Без скремблирования (ФМ-4)
        k = k + 1;
        Params{k} = BaseParams;
        Params{k}.Channel.Type = chanName;
        Params{k}.CDMA.isScrambled = false;
        Params{k}.Common.SaveFileName = sprintf('%s_QPSK_NoScr', chanName);
    end

    % Дополнительно: для ETU созвездие КАМ-16 (со скремблированием и без)
    k = k + 1;
    Params{k} = BaseParams;
    Params{k}.Channel.Type = 'ETU';
    Params{k}.Mapper.Type = 'QAM';
    Params{k}.Mapper.ModulationOrder = 16;
    Params{k}.CDMA.isScrambled = true;
    Params{k}.Common.SaveFileName = 'ETU_16QAM_WithScr';

    k = k + 1;
    Params{k} = BaseParams;
    Params{k}.Channel.Type = 'ETU';
    Params{k}.Mapper.Type = 'QAM';
    Params{k}.Mapper.ModulationOrder = 16;
    Params{k}.CDMA.isScrambled = false;
    Params{k}.Common.SaveFileName = 'ETU_16QAM_NoScr';
end
