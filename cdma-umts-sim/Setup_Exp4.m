function Params = Setup_Exp4()
% SETUP_EXP4 Исследование 4: Эффективность Rake-приёмника
%   Параметры: оценка канала – идеальная, эквалайзер – ZF, созвездие – ФМ-4,
%   SF = 256, каналы – EPA, EVA, ETU, количество обрабатываемых лучей – 1, 2, 3, 4.

    k = 0;

    BaseParams.Common.SaveDirName        = 'Results_Exp4';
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
    BaseParams.CDMA.isScrambled          = true;
    BaseParams.CDMA.ScrCodeNum           = 1;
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

    channels = {'EPA', 'EVA', 'ETU'};
    rays = [1, 2, 3, 4];

    for ch = 1:length(channels)
        chanName = channels{ch};
        for r = 1:length(rays)
            numR = rays(r);
            k = k + 1;
            Params{k} = BaseParams;
            Params{k}.Channel.Type = chanName;
            Params{k}.CDMA.NumRakeRays = numR;
            Params{k}.Common.SaveFileName = sprintf('%s_QPSK_Rake%d', chanName, numR);
        end
    end
end
