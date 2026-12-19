function Params = Setup_Exp2()
% SETUP_EXP2 Исследование 2: Зависимость помехоустойчивости от SF и типа многолучевого канала
%   Параметры: оценка канала – идеальная, эквалайзер – ZF (1 луч), созвездие – ФМ-4,
%   SF = 4, 8, 16, 32, 64, 128, 256; каналы: EPA, EVA, ETU.

    k = 0;

    BaseParams.Common.SaveDirName        = 'Results_Exp2';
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
    BaseParams.CDMA.CodeRow              = 2;
    BaseParams.CDMA.isScrambled          = true;
    BaseParams.CDMA.ScrCodeNum           = 1;
    BaseParams.CDMA.NumRakeRays          = 1; % ZF эквалайзер
    BaseParams.CDMA.ChannelEstType       = 'ideal';

    BaseParams.Mapper.isTransparent      = false;
    BaseParams.Mapper.Type               = 'PSK';
    BaseParams.Mapper.ModulationOrder    = 4;
    BaseParams.Mapper.DecisionMethod     = 'Hard decision';

    BaseParams.BER.MinBER                = 1e-4;
    BaseParams.BER.MinNumErBits          = 300;
    BaseParams.BER.MinNumTrFrames        = 100; % Не менее 100 реализаций канала
    BaseParams.BER.MaxNumTrBits          = 1.5e6;
    BaseParams.BER.h2dBInit              = 0.0;
    BaseParams.BER.h2dBInitStep          = 2.0;
    BaseParams.BER.h2dBMax               = 25;

    SF_list = [4, 8, 16, 32, 64, 128, 256];
    channels = {'EPA', 'EVA', 'ETU'};

    for ch = 1:length(channels)
        chanName = channels{ch};
        for s = 1:length(SF_list)
            sfVal = SF_list(s);
            k = k + 1;
            Params{k} = BaseParams;
            Params{k}.Channel.Type = chanName;
            Params{k}.CDMA.SF = sfVal;
            Params{k}.Common.SaveFileName = sprintf('%s_SF%03d_QPSK', chanName, sfVal);
        end
    end
end
