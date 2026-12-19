function Params = Setup_Exp1()
% SETUP_EXP1 Исследование 1: Помехоустойчивость CDMA в канале АБГШ
%   Созвездия: QPSK (ФМ-4) и 16-QAM (КАМ-16), коэффициент расширения SF = 256.
%   Сравнение результатов имитационного моделирования с теорией.

    k = 0;

    BaseParams.Common.SaveDirName        = 'Results_Exp1';
    BaseParams.Common.NumWorkers         = 6;
    BaseParams.Common.NumOneIterFrames   = 60;
    BaseParams.Common.isRealTimeLogCWin  = 1;

    BaseParams.Source.NumBitsPerFrame    = 300;
    BaseParams.Encoder.isTransparent     = true;
    BaseParams.Interleaver.isTransparent = true;
    BaseParams.Sig.isTransparent         = true;
    BaseParams.Filter.isTransparent      = true;

    BaseParams.Channel.isTransparent     = false;
    BaseParams.Channel.Type              = 'AWGN';
    BaseParams.Channel.dtbyT             = 0;
    BaseParams.Channel.dfbyRs            = 0;

    BaseParams.CDMA.isTransparent        = false;
    BaseParams.CDMA.SF                   = 256;
    BaseParams.CDMA.CodeRow              = 2;
    BaseParams.CDMA.isScrambled          = true;
    BaseParams.CDMA.ScrCodeNum           = 1;
    BaseParams.CDMA.NumRakeRays          = 1;
    BaseParams.CDMA.ChannelEstType       = 'ideal';

    BaseParams.Mapper.isTransparent      = false;
    BaseParams.Mapper.DecisionMethod     = 'Hard decision';

    BaseParams.BER.MinBER                = 1e-5;
    BaseParams.BER.MinNumErBits          = 300;
    BaseParams.BER.MinNumTrFrames        = 100;
    BaseParams.BER.MaxNumTrBits          = 1.5e6;
    BaseParams.BER.h2dBInitStep          = 1.0;
    BaseParams.BER.h2dBMax               = 16;

    % 1. ФМ-4 (QPSK), SF = 256 в канале АБГШ
    k = k + 1;
    Params{k} = BaseParams;
    Params{k}.Mapper.Type = 'PSK';
    Params{k}.Mapper.ModulationOrder = 4;
    Params{k}.BER.h2dBInit = 0.0;
    Params{k}.Common.SaveFileName = 'AWGN_QPSK_SF256';

    % 2. КАМ-16 (16-QAM), SF = 256 в канале АБГШ
    k = k + 1;
    Params{k} = BaseParams;
    Params{k}.Mapper.Type = 'QAM';
    Params{k}.Mapper.ModulationOrder = 16;
    Params{k}.BER.h2dBInit = 0.0;
    Params{k}.Common.SaveFileName = 'AWGN_16QAM_SF256';
end
