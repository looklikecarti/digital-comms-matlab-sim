function Params = SetParams(inParams, ParamsNumber, LogLanguage)

    % Пересохраним входные данные
        Params = inParams;

    % Имена полей структуры Params верхнего уровня    
        FieldNames = { ...
            'Source', ...
            'Encoder', ...
            'Interleaver', ...
            'Mapper', ...
            'CDMA', ...
            'Filter', ...
            'Sig', ...
            'Channel', ...
            'BER', ...
            'Common' ...
        };

    for n = 1:length(FieldNames)
        if ~isfield(Params, FieldNames{n})
            Params.(FieldNames{n}) = [];
        end
        Fun = str2func(['SetParams', FieldNames{n}]);
        Params.(FieldNames{n}) = Fun(Params.(FieldNames{n}), ...
            ParamsNumber, LogLanguage);
    end

end

function Source = SetParamsSource(inSource, ParamsNumber, LogLanguage) %#ok<INUSL,DEFNU>
    Source = inSource;
    if ~isfield(Source, 'NumBitsPerFrame')
        Source.NumBitsPerFrame = 1000;
    else
        if Source.NumBitsPerFrame < 1
            error('Недопустимое значение Source.NumBitsPerFrame');
        end
    end
end

function Encoder = SetParamsEncoder(inEncoder, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    Encoder = inEncoder;
    if ~isfield(Encoder, 'isTransparent')
        Encoder.isTransparent = true;
    end
end

function Interleaver = SetParamsInterleaver(inInterleaver, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    Interleaver = inInterleaver;
    if ~isfield(Interleaver, 'isTransparent')
        Interleaver.isTransparent = true;
    end
end

function Mapper = SetParamsMapper(inMapper, ParamsNumber, LogLanguage) %#ok<INUSL,DEFNU>
    Mapper = inMapper;

    if ~isfield(Mapper, 'isTransparent')
        Mapper.isTransparent = true;
    end

    if ~isfield(Mapper, 'Type')
        Mapper.Type = 'QAM';
    else
        if ~(strcmp(Mapper.Type, 'QAM') || strcmp(Mapper.Type, 'PSK') || strcmp(Mapper.Type, 'DPSK'))
            error('Недопустимое значение Mapper.Type');
        end
    end
    
    if ~isfield(Mapper, 'ModulationOrder')
        Mapper.ModulationOrder = 4;
    end
        
    if ~isfield(Mapper, 'PhaseOffset')
        if strcmpi(Mapper.Type, 'PSK')
            Mapper.PhaseOffset = pi/Mapper.ModulationOrder;
        else
            Mapper.PhaseOffset = 0;
        end
    end
        
    if ~isfield(Mapper, 'SymbolMapping')
        Mapper.SymbolMapping = 'Gray';
    else
        if ~(strcmp(Mapper.SymbolMapping, 'Binary') || strcmp(Mapper.SymbolMapping, 'Gray'))
            error('Недопустимое значение Mapper.SymbolMapping');
        end
    end

    if ~isfield(Mapper, 'DecisionMethod')
        Mapper.DecisionMethod = 'Hard decision';
    else
        if ~(strcmp(Mapper.DecisionMethod, 'Hard decision') || ...
             strcmp(Mapper.DecisionMethod, 'Log-likelihood ratio') || ...
             strcmp(Mapper.DecisionMethod, 'Approximate log-likelihood ratio'))
            error('Недопустимое значение Mapper.DecisionMethod');
        end
    end
end

function CDMA = SetParamsCDMA(inCDMA, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    CDMA = inCDMA;

    if ~isfield(CDMA, 'isTransparent')
        CDMA.isTransparent = false;
    end

    if ~isfield(CDMA, 'SF')
        CDMA.SF = 256;
    end

    if ~isfield(CDMA, 'CodeRow')
        CDMA.CodeRow = 2;
    end

    if ~isfield(CDMA, 'isScrambled')
        CDMA.isScrambled = true;
    end

    if ~isfield(CDMA, 'ScrCodeNum')
        CDMA.ScrCodeNum = 1;
    end

    if ~isfield(CDMA, 'NumRakeRays')
        CDMA.NumRakeRays = 1;
    end

    if ~isfield(CDMA, 'ChannelEstType')
        CDMA.ChannelEstType = 'ideal';
    end
end

function Filter = SetParamsFilter(inFilter, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    Filter = inFilter;

    if ~isfield(Filter, 'isTransparent')
        Filter.isTransparent = true;
    end

    if ~isfield(Filter, 'Type')
        Filter.Type = 'RRC';
    end

    if ~isfield(Filter, 'Beta')
        Filter.Beta = 0.5;
    end

    if ~isfield(Filter, 'Span')
        Filter.Span = 10;
    end

    if ~isfield(Filter, 'Sps')
        Filter.Sps = 8;
    end
end

function Sig = SetParamsSig(inSig, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    Sig = inSig;
    if ~isfield(Sig, 'isTransparent')
        Sig.isTransparent = true;
    end
end

function Channel = SetParamsChannel(inChannel, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    Channel = inChannel;

    if ~isfield(Channel, 'isTransparent')
        Channel.isTransparent = false;
    end
        
    if ~isfield(Channel, 'Type')
        Channel.Type = 'AWGN';
    end
        
    if ~isfield(Channel, 'FadingType')
        Channel.FadingType = '';
    end

    if ~isfield(Channel, 'dtbyT')
        Channel.dtbyT = 0;
    end

    if ~isfield(Channel, 'dfbyRs')
        Channel.dfbyRs = 0;
    end
end

function BER = SetParamsBER(inBER, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    BER = inBER;

    if ~isfield(BER, 'h2Precision')
        BER.h2Precision = 2;
    end

    if ~isfield(BER, 'BERPrecision')
        BER.BERPrecision = 8;
    end
        
    if ~isfield(BER, 'BERNumRateDigits')
        BER.BERNumRateDigits = 10;
    end
        
    if ~isfield(BER, 'FERNumRateDigits')
        BER.FERNumRateDigits = 7;
    end

    if ~isfield(BER, 'MinNumTrFrames')
        BER.MinNumTrFrames = 50;
    end

    if ~isfield(BER, 'h2dBInit')
        BER.h2dBInit = 0;
    end

    if ~isfield(BER, 'h2dBInitStep')
        BER.h2dBInitStep = 0.5;
    end

    if ~isfield(BER, 'h2dBMaxStep')
        BER.h2dBMaxStep = 1.0;
    end

    if ~isfield(BER, 'h2dBMinStep')
        BER.h2dBMinStep = 0.1;
    end

    if ~isfield(BER, 'h2dBMax')
        BER.h2dBMax = 25;
    end

    if ~isfield(BER, 'MinBER')
        BER.MinBER = 10^-4;
    end

    if ~isfield(BER, 'MinNumErBits')
        BER.MinNumErBits = 100;
    end

    if ~isfield(BER, 'MinFER')
        BER.MinFER = 1;
    end

    if ~isfield(BER, 'MinNumErFrames')
        BER.MinNumErFrames = 50;
    end

    if ~isfield(BER, 'MaxNumTrBits')
        BER.MaxNumTrBits = 10^7;
    end

    if ~isfield(BER, 'MaxNumTrFrames')
        BER.MaxNumTrFrames = inf;
    end

    if ~isfield(BER, 'MaxBERRate')
        BER.MaxBERRate = 5;
    end

    if ~isfield(BER, 'MinBERRate')
        BER.MinBERRate = 2;
    end
end

function Common = SetParamsCommon(inCommon, ParamsNumber, LogLanguage) %#ok<INUSD,DEFNU>
    Common = inCommon;

    if ~isfield(Common, 'SaveFileName')
        Common.SaveFileName = sprintf('Results%02d', ParamsNumber);
    end

    if ~isfield(Common, 'SaveDirName')
        Common.SaveDirName = 'Results';
    end

    if ~isfield(Common, 'NumOneIterFrames')
        Common.NumOneIterFrames = 100;
    end

    if ~isfield(Common, 'NumWorkers')
        Common.NumWorkers = 1;
    end

    if ~isfield(Common, 'isRealTimeLogCWin')
        Common.isRealTimeLogCWin = 1;
    end

    if ~isfield(Common, 'isRealTimeLogFile')
        Common.isRealTimeLogFile = 0;
    end
end