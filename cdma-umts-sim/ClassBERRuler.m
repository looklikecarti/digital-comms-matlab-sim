classdef ClassBERRuler < handle
    properties (SetAccess = private) % оЕПЕЛЕММШЕ ХГ ОЮПЮЛЕРПНБ
    % оЮПЮЛЕРПШ ПЮАНРШ BERRuler
        % хГ Common
            SaveFileName;
            SaveDirName;
            NumOneIterFrames;
            NumWorkers;
            isRealTimeLog;
        % хГ BER
            h2Precision;
            BERPrecision;
            BERNumRateDigits;
            FERNumRateDigits;

            MinNumTrFrames;

            h2dBInit;
            h2dBInitStep;
            h2dBMaxStep;
            h2dBMinStep;
            h2dBMax;

            MinBER;
            MinNumErBits;
            MinFER;
            MinNumErFrames;

            MaxNumTrBits
            MaxNumTrFrames

            MaxBERRate;
            MinBERRate;
        % оЕПЕЛЕММЮЪ СОПЮБКЕМХЪ ЪГШЙНЛ БШБНДЮ ХМТНПЛЮЖХХ ДКЪ ОНКЭГНБЮРЕКЪ
            LogLanguage;
    end
    properties (SetAccess = private) % оЕПЕЛЕММШЕ, ХЯОНКЭГСЕЛШЕ ЯМЮПСФХ
        h2dB;  
        isStop;
        OneWorkerNumOneIterFrames;
    end
    properties (SetAccess = private) % бМСРПЕММХЕ ОЕПЕЛЕММШЕ
        strh2Precision;
        strh2NumDigits;
        strBERPrecision;
        strBERNumRateDigits;
        strFERNumRateDigits;
    end    
    properties (SetAccess = private) % оЕПЕЛЕММШЕ, ХЯОНКЭГСЕЛШЕ ДКЪ
    % МЮЙНОКЕМХЪ ЯРЮРХЯРХЙХ
        h2dBs;
        NumTrBits;
        NumTrFrames;
        NumErBits;
        NumErFrames;
    end
    properties (SetAccess = private) % оЮПЮЛЕРПШ, ХЯОНКЭГСЕЛШЕ ДКЪ ОЕПЕУНДЮ
    % ЛЕФДС ЯНЯРНЪМХЪЛХ ПЮЯВ╦РЮ ЙПХБНИ ОНЛЕУНСЯРНИВХБНЯРХ, КНЦ Х ОНКМШЕ
    % ХЛЕМЮ ТЮИКНБ ДКЪ ЯНУПЮМЕМХЪ
        isMainCalcFinished;
        h2dBStep;
        Addh2dBs;
        Log;
        FullSaveFileName;
        FullLogFileName;
    end
    methods
        function obj = ClassBERRuler(Params, ParamsNum, NumParams, ...
                LogLanguage) % йНМЯРПСЙРНП
            % бШДЕКХЛ ОНКЪ Params, МЕНАУНДХЛШЕ ДКЪ ХМХЖХЮКХГЮЖХХ
                Common = Params.Common;
                BER    = Params.BER;
            % хМХЖХЮКХГЮЖХЪ ОЮПЮЛЕРПНБ ПЮАНРШ ХГ Common
                obj.SaveFileName     = Common.SaveFileName;
                obj.SaveDirName      = Common.SaveDirName;
                obj.NumOneIterFrames = Common.NumOneIterFrames;
                obj.NumWorkers       = Common.NumWorkers;
                obj.isRealTimeLog(1) = Common.isRealTimeLogCWin;
                obj.isRealTimeLog(2) = Common.isRealTimeLogFile;
            % хМХЖХЮКХГЮЖХЪ ОЮПЮЛЕРПНБ ПЮАНРШ ХГ BER
                obj.h2Precision      = BER.h2Precision;
                obj.BERPrecision     = BER.BERPrecision;
                obj.BERNumRateDigits = BER.BERNumRateDigits;
                obj.FERNumRateDigits = BER.FERNumRateDigits;
            
                obj.MinNumTrFrames   = BER.MinNumTrFrames;

                obj.h2dBInit         = BER.h2dBInit;
                obj.h2dBInitStep     = BER.h2dBInitStep;
                obj.h2dBMaxStep      = BER.h2dBMaxStep;
                obj.h2dBMinStep      = BER.h2dBMinStep;
                obj.h2dBMax          = BER.h2dBMax;

                obj.MinBER           = BER.MinBER;
                obj.MinNumErBits     = BER.MinNumErBits;
                obj.MinFER           = BER.MinFER;
                obj.MinNumErFrames   = BER.MinNumErFrames;

                obj.MaxNumTrBits     = BER.MaxNumTrBits;
                obj.MaxNumTrFrames   = BER.MaxNumTrFrames;

                obj.MaxBERRate       = BER.MaxBERRate;
                obj.MinBERRate       = BER.MinBERRate;
            % оЕПЕЛЕММЮЪ LogLanguage
                obj.LogLanguage = LogLanguage;

            % хМХЖХЮКХГЮЖХЪ ОЮПЮЛЕРПНБ, ХЯОНКЭГСЕЛШУ ЯМЮПСФХ: h2dB Х isStop
                obj.h2dB   = obj.h2dBInit;
                obj.isStop = false;

            % нОПЕДЕКХЛ ЯРПНЙНБШЕ ЮМЮКНЦХ ВХЯЕК, СОПЮБКЪЧЫХУ ЙНКХВЕЯРБНЛ
            % ПЮГПЪДНБ ГМЮВЕМХИ ОПХ БШБНДЕ КНЦЮ
                obj.strh2Precision      = sprintf('%d', obj.h2Precision);
                if obj.h2Precision == 0
                    obj.strh2NumDigits      = sprintf('%d', ...
                        obj.h2Precision + 2);
                else
                    obj.strh2NumDigits      = sprintf('%d', ...
                        obj.h2Precision + 3);
                end
                obj.strBERPrecision     = sprintf('%d', obj.BERPrecision);
                obj.strBERNumRateDigits = sprintf('%d', ...
                    obj.BERNumRateDigits);
                obj.strFERNumRateDigits = sprintf('%d', ...
                    obj.FERNumRateDigits);

            % нЙПСЦКХЛ БЯЕ ГМЮВЕМХЪ h2
                obj.h2dBInit     = obj.Round(obj.h2dBInit);
                obj.h2dBInitStep = obj.Round(obj.h2dBInitStep);
                obj.h2dBMaxStep  = obj.Round(obj.h2dBMaxStep);
                obj.h2dBMinStep  = obj.Round(obj.h2dBMinStep);
                obj.h2dBMax      = obj.Round(obj.h2dBMax);

            % нОПЕДЕКЕМХЕ ВХЯКЮ ЙЮДПНБ, НАПЮАЮРШБЮЕЛШУ ГЮ НДМС ХРЕПЮЖХЧ ДКЪ
            % ЙЮФДНЦН worker
                obj.OneWorkerNumOneIterFrames = zeros(1, ...
                    Common.NumWorkers) + round(Common.NumOneIterFrames ...
                    / Common.NumWorkers);
                obj.OneWorkerNumOneIterFrames(end) = ...
                    Common.NumOneIterFrames - ...
                    sum(obj.OneWorkerNumOneIterFrames(1:end-1));

            % хМХЖХЮКХГЮЖХЪ ОЮПЮЛЕРПНБ, ХЯОНКЭГСЕЛШУ ДКЪ МЮЙНОКЕМХЪ
            % ЯРЮРХЯРХЙХ
                obj.h2dBs       = obj.h2dB;
                obj.NumTrBits   = 0;
                obj.NumTrFrames = 0;
                obj.NumErBits   = 0;
                obj.NumErFrames = 0;

            % хМХЖХЮКХГЮЖХЪ ОЮПЮЛЕРПНБ, ХЯОНКЭГСЕЛШУ ДКЪ ОЕПЕУНДЮ ЛЕФДС
            % ЯНЯРНЪМХЪЛХ ПЮЯВ╦РЮ ЙПХБНИ ОНЛЕУНСЯРНИВХБНЯРХ
                obj.isMainCalcFinished = false;
                obj.h2dBStep = obj.h2dBInitStep;
                obj.Addh2dBs = [];
                
            % оПХ МЕНАУНДХЛНЯРХ ЯНГДЮДХЛ ОЮОЙС ДКЪ ЯНУПЮМЕМХЪ ПЕГСКЭРЮРНБ
                if ~isfolder(obj.SaveDirName)
                    mkdir(obj.SaveDirName);
                end

            % хЛЪ ТЮИКЮ ДКЪ ЯНУПЮМЕМХЪ КНЦЮ
                if isunix % Linux platform
                    % Code to run on Linux platform
                    PathDelimiter = '/';
                elseif ispc % Windows platform
                    % Code to run on Windows platform
                    PathDelimiter = '\';
                else
                    if strcmp(obj.LogLanguage, 'Russian')
                        error('мЕ СДЮ╦РЯЪ НОПЕДЕКХРЭ ОКЮРТНПЛС!');
                    else
                        error('Cannot recognize platform!');
                    end
                end            
                obj.FullLogFileName = [obj.SaveDirName, PathDelimiter, ...
                    obj.SaveFileName, '.log'];
                
            % хЛЪ ТЮИКЮ ДКЪ ЯНУПЮМЕМХЪ ПЕГСКЭРЮРНБ
                obj.FullSaveFileName = [obj.SaveDirName, PathDelimiter, ...
                    obj.SaveFileName, '.mat'];
                
            % кНЦ
            % мЮ ЯЮЛНЛ ДЕКЕ БЕДСРЯЪ ДБЮ КНЦЮ, ОЕПБШИ ДКЪ БШБНДЮ МЮ ЩЙПЮМ,
            % БРНПНИ - ДКЪ ЯНУПЮМЕМХЪ Б ТЮИК
                % оЕПБЮЪ ЯРПНЙЮ
                    if strcmp(obj.LogLanguage, 'Russian')
                        LogStr1 = sprintf(['%s яРЮПР БШВХЯКЕМХЪ ', ...
                            'ЙПХБНИ %s (%d ХГ %d).\n'], datestr(now), ...
                            obj.SaveFileName, ParamsNum, NumParams);
                    else
                        LogStr1 = sprintf(['%s Start of calculation ', ...
                            'the curve %s (%d of %d).\n'], ...
                            datestr(now), obj.SaveFileName, ParamsNum, ...
                            NumParams);
                    end
                % бРНПЮЪ ЯРПНЙЮ
                    if strcmp(obj.LogLanguage, 'Russian')
                        LogStr2 = sprintf(['%s   яРЮПР НЯМНБМШУ ', ...
                            'БШВХЯКЕМХИ.\n'], datestr(now));
                    else
                        LogStr2 = sprintf(['%s   Start of the ', ...
                            'main calculations.\n'], datestr(now));
                    end                        

                % яНУПЮМХЛ ЯРПНЙХ Б КНЦ
                    obj.Log = cell(2, 1); % ГЮЦНРНБЙЮ ОНД ДБЮ КНЦЮ
                    obj.Log{1} = {LogStr1; LogStr2};
                    obj.Log{2} = obj.Log{1}; % ЙНОХПСЕЛ ОЕПБШИ КНЦ БН
                        % БРНПНИ

                    for k = 1:2
                        if k == 1
                            obj.PrintLog(k, obj.isRealTimeLog(k));
                        else
                            obj.PrintLog(k, 1);
                        end
                        if obj.isRealTimeLog(k)
                            % гЮЦНРНБЙЮ ДКЪ ЯКЕДСЧЫЕИ ЯРПНЙХ
                            obj.Log{k}{3} = '';
                        else
                            obj.Log{k} = cell(0);
                        end
                    end
        end
        function isPointFinished = Step(obj, Objs)
            % нАМНБКЕМХЕ ЯРЮРХЯРХЙХ
                for k = 1:length(Objs)
                    obj.NumTrBits(end)   = obj.NumTrBits(end)   + ...
                        Objs{k}.Stat.NumTrBits;
                    obj.NumTrFrames(end) = obj.NumTrFrames(end) + ...
                        Objs{k}.Stat.NumTrFrames;
                    
                    obj.NumErBits(end)   = obj.NumErBits(end)   + ...
                        Objs{k}.Stat.NumErBits;
                    obj.NumErFrames(end) = obj.NumErFrames(end) + ...
                        Objs{k}.Stat.NumErFrames;
                    
                    Objs{k}.Stat.Reset();
                end

            % нОПЕДЕКХЛ, ОПЕБШЬЕМЮ КХ ЯКНФМНЯРЭ ПЮЯВ╦РЮ НДМНИ РНВЙХ
                isComplexityExceeded = false;
                if (obj.NumTrBits(end) > obj.MaxNumTrBits) || ...
                        (obj.NumTrFrames(end) > obj.MaxNumTrFrames)
                    isComplexityExceeded = true;
                end
            
            % нОПЕДЕКХЛ ГЮЙНМВЕМ КХ ПЮЯВ╦Р ДКЪ РЕЙСЫЕИ РНВЙХ - КХАН
            % ДНЯРХЦМСРШ ЛХМХЛЮКЭМШЕ ОНЙЮГЮРЕКХ, КХАН ОПЕБШЬЕМЮ ЯКНФМНЯРЭ
            % ПЮЯВ╦РЮ
                isPointFinished = false;
                if ((obj.NumErBits(end) >= obj.MinNumErBits) && ...
                        (obj.NumErFrames(end) >= obj.MinNumErFrames) && ...
                        (obj.NumTrFrames(end) >= obj.MinNumTrFrames)) || ...
                        isComplexityExceeded
                    isPointFinished = true;
                end

            % кНЦ
                % мНБЮЪ ЯРПНЙЮ
                    LogStr = sprintf(['%s     h2 = %', ...
                        obj.strh2NumDigits, '.', obj.strh2Precision, ...
                        'f Да; h2Step = %', obj.strh2NumDigits, '.', ...
                        obj.strh2Precision, 'f Да; BER = %0.', ...
                        obj.strBERPrecision, 'f = %', ...
                        obj.strBERNumRateDigits, 'd/%', ...
                        obj.strBERNumRateDigits, 'd; FER = %', ...
                        obj.strFERNumRateDigits, 'd/%', ...
                        obj.strFERNumRateDigits, 'd\n'], datestr(now), ...
                        obj.h2dB, obj.h2dBStep, obj.NumErBits(end) / ...
                        obj.NumTrBits(end), obj.NumErBits(end), ...
                        obj.NumTrBits(end), obj.NumErFrames(end), ...
                        obj.NumTrFrames(end));
                    if strcmp(obj.LogLanguage, 'Russian')
                    else
                        LogStr = strrep(LogStr, 'Да', 'dB');
                    end

                    if isPointFinished
                        if strcmp(obj.LogLanguage, 'Russian')
                            SubS = ' гЮБЕПЬЕМН';
                            if isComplexityExceeded
                                SubS = [SubS, ' (ОПЕБШЬЕМЮ ЯКНФМНЯРЭ)'];
                            end
                        else
                            SubS = ' Completed';
                            if isComplexityExceeded
                                SubS = [SubS, ' (complexity exceeded)'];
                            end
                        end                        
                        LogStr = [LogStr(1:end-1), SubS, LogStr(end)];
                    end

                % дНАЮБХЛ МНБСЧ ЯРПНЙС Й КНЦС
                    for k = 1:2
                        if obj.isRealTimeLog(k)
                            obj.Log{k}{end} = LogStr;
                        else
                            if isPointFinished
                                obj.Log{k} = {LogStr};
                            end
                        end
                    end

            % еЯКХ ЛШ МЮУНДХЛЯЪ Б НЯМНБМНЛ ПЮЯВ╦РЕ, РН ОН ГМЮВЕМХЪЛ BER,
            % FER Х isComplexityExceeded ОПНБЕПХЛ, МЕ ГЮБЕПЬХКЯЪ КХ НМ
                isMainCalcJustFinished = false; % ДКЪ МСФД КНЦЮ
                if isPointFinished && ~obj.isMainCalcFinished
                    BER = obj.NumErBits   ./ obj.NumTrBits;
                    FER = obj.NumErFrames ./ obj.NumTrFrames;
                    
                    if ((BER(end) < obj.MinBER) && ...
                        (FER(end) < obj.MinFER)) || ...
                        isComplexityExceeded
                        obj.isMainCalcFinished = true;
                        obj.h2dBStep = nan; % тНПЛЮКЭМН
                        isMainCalcJustFinished = true; % ДКЪ МСФД КНЦЮ
                    end
                    
                    if length(BER) > 1
                        BERRate = BER(1:end-1) ./ BER(2:end);
                    else
                        BERRate = 0.5*(obj.MinBERRate + obj.MaxBERRate);
                    end
                end
                
            % оЕПЕУНД Й МНБНИ РНВЙЕ ДКЪ ЯКСВЮЪ НЯМНБМНЦН ПЮЯВ╦РЮ РНВЕЙ
                if isPointFinished && ~obj.isMainCalcFinished
                    % нАМНБХЛ ГМЮВЕМХЕ h2dBStep
                        if BERRate(end) > obj.MaxBERRate
                            % бЮПХЮМР 1: ЯРЮМДЮПРМШИ
                                % Buf = obj.Round(0.5*obj.h2dBStep);
                                % obj.h2dBStep = max(Buf, obj.h2dBMinStep);
                            % бЮПХЮМР 2: КСВЬЕ ПЮКАНРЮЕР Б ЯКСВЮЕ
                            % ЩТТЕЙРХБМШУ ОНЛЕУНСЯРНИВХБШУ ЙНДНБ
                                RRate = BERRate(end) / obj.MaxBERRate;
                                if                      (RRate <  4)
                                    DecFact = 1/2;
                                elseif (RRate >=  4) && (RRate < 16)
                                    DecFact = 1/4;
                                elseif (RRate >= 16) && (RRate < 64)
                                    DecFact = 1/8;
                                elseif (RRate >= 64)
                                    DecFact = 1/16;
                                end
                                Buf = obj.Round(DecFact*obj.h2dBStep);
                                obj.h2dBStep = max(Buf, obj.h2dBMinStep);
                        elseif BERRate(end) < obj.MinBERRate
                            Buf = obj.Round(2*obj.h2dBStep);
                            obj.h2dBStep = min(Buf, obj.h2dBMaxStep);
                        end
                    % НАМНБХЛ ГМЮВЕМХЕ h2dB
                        obj.h2dB = obj.h2dB + obj.h2dBStep;
                    % оПНБЕПХЛ МЕ ОПЕБШЬЕМН КХ ГМЮВЕМХЕ h2dBMax
                        if obj.h2dB > obj.h2dBMax
                            obj.isMainCalcFinished = true;
                            isMainCalcJustFinished = true; % ДКЪ МСФД КНЦЮ
                        end
                    % оПНБЕПХЛ, МЕ ОНКСВХКНЯЭ КХ ХГ-ГЮ НЙПСЦКЕМХИ
                    % obj.h2dBStep = 0
                        if obj.h2dBStep < eps
                            obj.isMainCalcFinished = true;
                            isMainCalcJustFinished = true; % ДКЪ МСФД КНЦЮ
                        end
                end
                
            % кНЦ
                if isMainCalcJustFinished
                    if strcmp(obj.LogLanguage, 'Russian')
                        LogStr = '   нЯМНБМШЕ БШВХЯКЕМХЪ ГЮБЕПЬЕМШ.';
                        if obj.h2dB > obj.h2dBMax
                            LogStr = [LogStr, ' (оПЕБШЬЕМН ', ...
                                'ЛЮЙЯХЛЮКЭМНЕ няь)'];
                        end
                        if obj.h2dBStep < eps
                            LogStr = [LogStr, ' (оНКСВЕМ МСКЕБНИ ЬЮЦ h2)'];
                        end
                    else
                        LogStr = '   The main calculations are completed.';
                        if obj.h2dB > obj.h2dBMax
                            LogStr = [LogStr, ' (Maximum SNR is ', ...
                                'exceeded)'];
                        end
                        if obj.h2dBStep < eps
                            LogStr = [LogStr, ' (Zero h2 step obtained)'];
                        end
                    end
                    LogStr = sprintf('%s%s\n', datestr(now), LogStr);
                    for k = 1:2
                        obj.Log{k}{end+1} = LogStr;
                    end
                end
                
            % еЯКХ ЛШ МЮУНДХЛЯЪ Б ПЮЯВ╦РЕ ДНОНКМХРЕКЭМШУ РНВЕЙ Х ПЮЯВ╦Р
            % НВЕПЕДМНИ РНВЙХ ГЮБЕПЬХКЯЪ ХГ-ГЮ ОПЕБШЬЕМХЪ ЯКНФМНЯРХ, РН
            % МСФМН НРАПНЯХРЭ БЯЕ РНВЙХ Я АНКЭЬХЛХ ГМЮВЕМХЪЛХ h2
                if isPointFinished && obj.isMainCalcFinished && ...
                        isComplexityExceeded && ~isMainCalcJustFinished
                    % бШЙЕМЕЛ ПЕГСКЭРЮРШ Я АНКЭЬХЛХ ГМЮВЕМХЪЛХ h2
                        Poses = (obj.h2dBs <= obj.h2dB);
                        obj.h2dBs       = obj.h2dBs      (Poses);
                        obj.NumTrBits   = obj.NumTrBits  (Poses);
                        obj.NumTrFrames = obj.NumTrFrames(Poses);
                        obj.NumErBits   = obj.NumErBits  (Poses);
                        obj.NumErFrames = obj.NumErFrames(Poses);
                        NumDeleted1 = length(Poses) - sum(Poses);
                    % бШЙЕМЕЛ ХГ ПЮЯЯЛНРПЕМХЪ КХЬМХЕ Addh2dBs
                        Poses = (obj.Addh2dBs <= obj.h2dB);
                        obj.Addh2dBs = obj.Addh2dBs(Poses);
                        NumDeleted2 = length(Poses) - sum(Poses);
                    % кНЦ
                        if strcmp(obj.LogLanguage, 'Russian')
                            LogStr = sprintf([ ...
                                '%s     сДЮКЕМН %d РНВЕЙ ХГ ', ...
                                'ПЕГСКЭРЮРНБ НЯМНБМШУ БШВХЯКЕМХИ Х ', ...
                                'СДЮКЕМН %d ГМЮВЕМХИ h2, ', ...
                                'ОПЕДОНКЮЦЮБЬХУЯЪ Й ПЮЯЯЛНРПЕМХЧ Б ', ...
                                'ДНОНКМХРЕКЭМШУ БШВХЯКЕМХЪУ.\n'], ...
                                datestr(now), NumDeleted1, NumDeleted2);
                        else
                            LogStr = sprintf([ ...
                                '%s     %d results are deleted from ', ...
                                'main calculations and %d values of ', ...
                                'h2 are deleted from the set for ', ...
                                'additional calculations .\n'], ...
                                datestr(now), NumDeleted1, NumDeleted2);
                        end      
                        for k = 1:2
                            obj.Log{k}{end+1} = LogStr;
                        end
                end
                
            % оЕПЕУНД Й МНБНИ РНВЙЕ ДКЪ ЯКСВЮЪ ПЮЯВ╦РЮ ДНОНКМХРЕКЭМШУ РНВЕЙ
                if isPointFinished && obj.isMainCalcFinished
                    % нОПЕДЕКХЛ РПЕАСЕЛШЕ ДКЪ ПЮЯВ╦РЮ ДНОНКМХРЕКЭМШЕ
                    % ГМЮВЕМХЪ h2dB ХКХ АСДЕЛ ХЯОНКЭГНБЮРЭ ПЮЯВХРЮММШЕ
                    % ПЮМЕЕ
                        if isempty(obj.Addh2dBs)
                            % яНПРХПНБЙЮ ПЕГСКЭРЮРЮ ОН БНГПЮЯРЮМХЧ h2dBs
                                [obj.h2dBs, I]  = sort(obj.h2dBs);
                                obj.NumTrBits   = obj.NumTrBits  (I);
                                obj.NumTrFrames = obj.NumTrFrames(I);
                                obj.NumErBits   = obj.NumErBits  (I);
                                obj.NumErFrames = obj.NumErFrames(I);
                            % бШВХЯКЕМХЕ BER Х BERRate
                                BER = obj.NumErBits ./ obj.NumTrBits;
                                if length(BER) > 1
                                    BERRate = BER(1:end-1) ./ BER(2:end);
                                else
                                    BERRate = 0.5*(obj.MinBERRate + ...
                                        obj.MaxBERRate);
                                end
                            % мЮИД╦Л ЛЕЯРЮ, ЦДЕ МЮДН ПЮЯВХРЮРЭ
                            % ДНОНКМХРЕКЭМШЕ РНВЙХ
                                Poses = find(BERRate > obj.MaxBERRate);
                                obj.Addh2dBs = (obj.h2dBs(Poses+1) + ...
                                    obj.h2dBs(Poses)) / 2;
                                obj.Addh2dBs = obj.Round(obj.Addh2dBs);
                            % нРАПНЯХЛ РЕ ЯКСВЮХ, ЦДЕ ОНКСВХКНЯЭ
                            % ЯКХЬЙНЛ ЛЮКЕМЭЙНЕ ГМЮВЕМХЕ ЬЮЦЮ ОН НЯХ h2
                                % бЮПХЮМР 1 ПЮЯВ╦РЮ ГМЮВЕМХИ ЬЮЦЮ
                                    % h2dBSteps = (obj.h2dBs(Poses+1) - ...
                                    %     obj.h2dBs(Poses)) / 2;
                                % бЮПХЮМР 2 ПЮЯВ╦РЮ ГМЮВЕМХИ ЬЮЦЮ
                                    h2dBSteps = min([obj.Addh2dBs - ...
                                        obj.h2dBs(Poses); ...
                                        obj.h2dBs(Poses+1) - ...
                                        obj.Addh2dBs]);
                                    % бЮПХЮМР 2 - АНКЕЕ ЯРЮАХКЭМШИ ХГ-ГЮ
                                    % НЙПСЦКЕМХЪ obj.Addh2dBs
                                Poses = (h2dBSteps + 1000*eps >= ...
                                    obj.h2dBMinStep);
                                    % + 1000*eps ДКЪ АНКЕЕ ЯРЮАХКЭМНИ
                                    % ПЮАНРШ Б ЯКСВЮЕ, ЕЯКХ h2dBSteps ПЮБМН
                                    % obj.h2dBMinStep
                                obj.Addh2dBs = obj.Addh2dBs(Poses);
                            % пЮГАЕП╦ЛЯЪ Я КНЦНЛ
                                if ~isempty(obj.Addh2dBs)
                                    LogStr = sprintf([' %0.', ...
                                        obj.strh2Precision, 'f'], ...
                                        obj.Addh2dBs);
                                    if strcmp(obj.LogLanguage, 'Russian')
                                        LogStr = sprintf([ ...
                                            '%s   яРЮПР ', ...
                                            'ДНОНКМХРЕКЭМШУ ', ...
                                            'БШВХЯКЕМХИ [%s].\n'], ...
                                            datestr(now), LogStr(2:end));
                                    else
                                        LogStr = sprintf([ ...
                                            '%s   Start of the ', ...
                                            'additional calculations ', ...
                                            '[%s].\n'], datestr(now), ...
                                            LogStr(2:end));
                                    end      
                                    for k = 1:2
                                        obj.Log{k}{end+1} = LogStr;
                                    end
                                end
                        end

                    % оЕПЕУНДХЛ Й НВЕПЕДМНЛС ГМЮВЕМХЧ Addh2dBs
                        if isempty(obj.Addh2dBs)
                            obj.isStop = true;

                            % кНЦ
                                if ~isMainCalcJustFinished
                                    if strcmp(obj.LogLanguage, 'Russian')
                                        LogStr = sprintf(['%s   ', ...
                                            'дНОНКМХРЕКЭМШЕ ', ...
                                            'БШВХЯКЕМХЪ ГЮБЕПЬЕМШ.\n'], ...
                                            datestr(now));
                                    else
                                        LogStr = sprintf(['%s   ', ...
                                            'The additional ', ...
                                            'calculations are ', ...
                                            'completed.\n'], datestr(now));
                                    end
                                    for k = 1:2
                                        obj.Log{k}{end+1} = LogStr;
                                    end
                                end
                                if strcmp(obj.LogLanguage, 'Russian')
                                    LogStr = sprintf(['%s ', ...
                                        'бШВХЯКЕМХЪ ГЮБЕПЬЕМШ.\n'], ...
                                        datestr(now));
                                else
                                    LogStr = sprintf(['%s ', ...
                                        'Calculations are ', ...
                                        'completed.\n'], datestr(now));
                                end
                                for k = 1:2
                                    obj.Log{k}{end+1} = LogStr;
                                    obj.Log{k}{end+1} = newline;
                                end
                        else
                            obj.h2dB = obj.Addh2dBs(1);
                            obj.Addh2dBs = obj.Addh2dBs(2:end);
                        end
                end

            % оНДЦНРНБЙЮ Й ПЮЯВ╦РС МНБНИ РНВЙХ - ДНАЮБКЕМХЕ МНБНЦН ЩКЕЛЕМРЮ
            % Б ЛЮЯЯХБШ Х ЯАПНЯ ЦЕМЕПЮРНПНБ ЯКСВЮИМШУ ВХЯЕК Б МЮВЮКЭМНЕ
            % ЯНЯРНЪМХЕ
                if isPointFinished && ~obj.isStop
                    obj.h2dBs       = [obj.h2dBs, obj.h2dB];
                    obj.NumTrBits   = [obj.NumTrBits,   0];
                    obj.NumTrFrames = [obj.NumTrFrames, 0];
                    obj.NumErBits   = [obj.NumErBits,   0];
                    obj.NumErFrames = [obj.NumErFrames, 0];
                    obj.ResetRandStreams();
                end
                
            % бШБНД КНЦЮ МЮ ЩЙПЮМ Х ЯНУПЮМЕМХЕ КНЦЮ Б ТЮИК
                for k = 1:2
                    obj.PrintLog(k, obj.isRealTimeLog(k));
                    if obj.isRealTimeLog(k)
                        if isPointFinished && ~obj.isStop
                            obj.Log{k}{end+1} = '';
                        end
                    else
                        obj.Log{k} = cell(0);
                    end
                end
        end
        function Saves(obj, Objs, Params) %#ok<INUSL>
            % лНФМН ОПНЯРН ЯНУПЮМЪРЭ БЯЕ НАЗЕЙРШ Х ОЮПЮЛЕРПШ:
            % save(obj.FullSaveFileName, 'Objs', 'obj', 'Params');
            % нДМЮЙН Б ЩРНЛ ЯКСВЮЕ МСФМН АСДЕР НАЕЯОЕВХБЮРЭ МЮКХВХЕ
            % НОХЯЮМХИ ЙКЮЯЯНБ ОПХ ГЮЦПСГЙЕ ЙНМЯРПСЙРНПНБ Б ОНКЕ БХДХЛНЯРХ
            % MATLAB. сДНАМЕЕ ХДРХ ОН ДПСЦНЛС ОСРХ - ЯНУПЮМЪРЭ ЙПХБШЕ
            % ОНЛЕУНСЯРНИВХБНЯРХ Х БЯЕ ОЮПЮЛЕРПШ. аНКЕЕ РНЦН, ЕЯКХ Б
            % ОЮПЮЛЕРПЮУ НЙЮГШБЮЧРЯЪ ЙЮЙХЕ-МХАСДЭ НВЕМЭ АНКЭЬХЕ ЛЮЯЯХБШ ХКХ
            % ЯРПСЙРСПШ, РН ХУ КСВЬЕ ОПЕДБЮПХРЕКЭМН СДЮКЪРЭ.
            Res.h2dBs       = obj.h2dBs;
            Res.NumErBits   = obj.NumErBits;
            Res.NumTrBits   = obj.NumTrBits;
            Res.NumErFrames = obj.NumErFrames;
            Res.NumTrFrames = obj.NumTrFrames;
            save(obj.FullSaveFileName, 'Res', 'Params');
        end
        function StartParallel(obj)
        %
        % оЕПЕУНД Б ПЕФХЛ ОЮПЮККЕКЭМШУ БШВХЯКЕМХИ (ОПХ МЕНАУНДХЛНЯРХ)

            % нОПЕДЕКХЛ ОЮПЮЛЕРПШ ГЮОСЫЕММНЦН pool, ЕЯКХ НМ ЕЯРЭ
                P = gcp('nocreate');

            % еЯКХ pool ЕЯРЭ, РН НМ ДНКФЕМ АШРЭ ОНДЙКЧВЕММШЛ Х ЙНКХВЕЯРБН
            % worker ДНКФМН ЯНБОЮДЮРЭ Я РПЕАСЕЛШЛ. еЯКХ pool НРЯСРЯРБСЕР,
            % РН ЙНКХВЕЯРБН РПЕАСЕЛШУ worker ДНКФМН АШРЭ ПЮБМН 1.
                % тКЮЦ ЯННРБЕРЯРБХЪ ГЮОСЫЕММНЦН pool МСФМШЛ ОЮПЮЛЕРПЮЛ
                    isOk = false;
                if ~isempty(P)
                    if P.Connected
                        if isequal(P.NumWorkers, obj.NumWorkers)
                            isOk = true;
                        end
                    end
                else
                    if isequal(obj.NumWorkers, 1)
                        isOk = true;
                    end
                end

            % еЯКХ ХЛЕЧЫХИЯЪ pool МЕ ЯННРБЕРЯРБСЕР ГЮДЮММШЛ ОЮПЮЛЕРПЮЛ ХКХ
            % ЕЦН МЕР, РН МСФМН ЕЦН ЯНГДЮРЭ
                if ~isOk
                    % сДЮКХЛ pool, ЕЯКХ НМ ЕЯРЭ
                        if ~isempty(P)
                            delete(P);
                        end

                    if obj.NumWorkers > 1
                        % оНОШРЮЕЛЯЪ ЯНГДЮРЭ pool
                            P = parpool(obj.NumWorkers);

                        % оПНБЕПХЛ, ВРН СДЮКНЯЭ ЯНГДЮРЭ ОПЮБХКЭМШИ pool
                            isOk = false;
                            if P.Connected
                                if isequal(P.NumWorkers, obj.NumWorkers)
                                    isOk = true;
                                end
                            end

                        % еЯКХ МЕ СДЮКНЯЭ, БШБНДХЛ НЬХАЙС
                            if ~isOk
                                if strcmp(obj.LogLanguage, 'Russian')
                                    error(['мЕ СДЮКНЯЭ ГЮОСЯРХРЭ ', ...
                                        'pool Я ГЮДЮММШЛХ ОЮПЮЛЕРПЮЛХ']);
                                else
                                    error(['Failed to start the pool ', ...
                                        'with the specified parameters']);
                                end
                            end
                    end
                end

        end
        function StopParallel(obj) %#ok<MANU>
            % Пул оставляем открытым для мгновенного старта следующих экспериментов
        end
        function ResetRandStreams(obj)
        % тСМЙЖХЪ ЯАПНЯЮ ЦЕМЕПЮРНПНБ ЯКСВЮИМШУ ВХЯЕК Б МЮВЮКЭМНЕ ЯНЯРНЪМХЕ
            if obj.NumWorkers > 1
                spmd
                    Stream = RandStream.getGlobalStream;
                    reset(Stream);
                end
            else
                Stream = RandStream.getGlobalStream;
                reset(Stream);
            end
        end
        function PrintLog(obj, LogNum, isClear)
        % бШБНД МЮ ЩЙПЮМ/ГЮОХЯЭ Б ТЮИК КНЦЮ МНЛЕП LogNum, ЦДЕ LogNum = 1
        % ЯННРБЕРЯРБСЕР ЩЙПЮМС, Ю LogNum = 2 - ТЮИКС. isClear - ТКЮЦ
        % МЕНАУНДХЛНЯРХ НВХЯРЙХ ЩЙПЮМЮ/ТЮИКЮ.
            if isempty(obj.Log{LogNum})
                return
            end
            
            if LogNum == 1 % бШБНД КНЦЮ МЮ ЩЙПЮМ
                if isClear
                    clc;
                end

                for k = 1:length(obj.Log{1})
                    fprintf('%s', obj.Log{1}{k});
                end
            elseif LogNum == 2 % яНУПЮМЕМХЕ КНЦЮ Б ТЮИК
                if isClear
                    fileID = fopen(obj.FullLogFileName, 'w');
                else
                    fileID = fopen(obj.FullLogFileName, 'a');
                end

                if fileID < 0
                    if strcmp(obj.LogLanguage, 'Russian')
                        error(['мЕ СДЮКНЯЭ НРЙПШРЭ ТЮИК ДКЪ ', ...
                            'ЯНУПЮМЕМХЪ КНЦЮ!']);
                    else
                        error('Failed to open file to save log!');
                    end
                end

                for k = 1:length(obj.Log{2})
                    fprintf(fileID, '%s\r\n', obj.Log{2}{k}(1:end-1));
                end

                fclose(fileID);
            end
        end
        function Out = Round(obj, In)
        % тСМЙЖХЪ НЙПСЦКЕМХЪ ВХЯКЮ ДН ГЮДЮММНЦН ВХЯКЮ ДЕЯЪРХВМШУ ГМЮЙНБ
        % ОНЯКЕ ГЮОЪРНИ
            Out = round(10^obj.h2Precision*In) / 10^obj.h2Precision;
        end
    end
end