function Params = ReadSetup(LogLanguage)
%
% тСМЙЖХЪ БШОНКМЪЕР ОНХЯЙ ТЮИКНБ, ХЛЪ ЙНРНПШУ МЮВХМЮЕРЯЪ Я 'Setup' Х ХЛЕЕР
% ПЮЯЬХПЕМХЕ 'm'. тЮИК ДНКФЕМ ЯНДЕПФЮРЭ ХМХЖХЮКХГЮЖХЧ ОЮПЮЛЕРПНБ (АЕГ ВЮЯРХ
% 'Params.'). тЮИКШ Setup ДНКФМШ АШРЭ МЮОХЯЮМШ Х АСДСР НАПЮАЮРШБЮРЭЯЪ ОН
% ОПЮБХКЮЛ m-ЪГШЙЮ. пЮГДЕКХРЕКЕЛ ПЮГМШУ МЮАНПНБ ОЮПЮЛЕРПНБ ЪБКЪЕРЯЪ
% '% End of Params' (ЯКЕДНБЮРЕКЭМН, МЮОПХЛЕП, БЯ╦, ВРН МЮОХЯЮМН Б ЯРПНЙЕ
% ОНЯКЕ '% End of Params' СВХРШБЮРЭЯЪ МЕ АСДЕР, РЮЙ ЙЮЙ ЩРН ЙНЛЛЕМРЮПХХ).
% йНМЕЖ ТЮИКЮ ОН НОПЕДЕКЕМХЧ ЯВХРЮЕРЯЪ НЙНМВЮМХЕЛ НОПЕДЕКЕМХЪ МЮАНПЮ
% ОЮПЮЛЕРПНБ, ОНЩРНЛС ЯРЮБХРЭ '% End of Params' Б ЙНМЖЕ ТЮИКЮ МЕ
% НАЪГЮРЕКЭМН. оСЯРШЕ МЮАНПШ ОЮПЮЛЕРПНБ НРАПЮЯШБЮЧРЯЪ. оЮПЮЛЕРПШ Б ПЮГМШУ
% ТЮИКЮУ ОН НОПЕДЕКЕМХЧ ЯВХРЮЧРЯЪ ОПХМЮДКЕФЮЫХЛХ ПЮГМШЛ МЮАНПЮЛ. еЯКХ БЯЕ
% ТЮИКШ АСДСР ОСЯРШЛХ ХКХ ТЮИКНБ МЕ АСДЕР БНБЯЕ, РН АСДЕР БШОНКМЕМ НДХМ
% ПЮЯВ╦Р Я ОСЯРШЛ МЮАНПНЛ ОЮПЮЛЕРПНБ, Р.Е. Я ОЮПЮЛЕРПЮЛХ ОН СЛНКВЮМХЧ.
% оНДЯЙЮГЙЮ: ЕЯКХ РПЕАСЕРЯЪ ОНКСВХРЭ ОСЯРНИ МЮАНП ОЮПЮЛЕРПНБ ОПХ СЯКНБХХ,
% ВРН Б Setup ЕЯРЭ МЕ ОСЯРШЕ МЮАНПШ, РН МСФМН ЯДЕКЮРЭ МЮАНП ОЮПЮЛЕРПНБ, Б
% ЙНРНПНЛ СЙЮГЮРЭ НДМН ХГ ГМЮВЕМХИ ОН СЛНКВЮМХЧ.
%
% бШУНДМШЕ ОЮПЮЛЕРПШ:
%   Params - cell-ЛЮЯЯХБ Я ВЮЯРХВМШЛХ МЮАНПЮЛХ ОЮПЮЛЕРПНБ, СЯРЮМНБКЕММШУ
%       ЯНЦКЮЯМН ТЮИКС(ЮЛ) Setup.

    % хМХЖХЮКХГЮЖХЪ ПЕГСКЭРЮРЮ
        Params = cell(0);

    % сВХРШБЮЕЛШЕ ХЛЕМЮ ОНКЕИ ЯРПСЙРСПШ Params БЕПУМЕЦН СПНБМЪ    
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
   
    % оНХЯЙ ТЮИКНБ
        % хМХЖХЮКХГЮЖХЪ ЛЮЯЯХБЮ ХЛ╦М ТЮИКНБ
            FileNames = cell(0);
        % нОПЕДЕКХЛ ЯНДЕПФХЛНЕ ПЮАНВЕИ ДХПЕЙРНПХХ
            Listing = dir;
        % жХЙК ОН ЙНКХВЕЯРБС ЩКЕЛЕМРНБ, ЯНДЕПФЮЫХУЯЪ Б ДХПЕЙРНПХХ
            for k = 1:length(Listing)
                % пЮЯЯЛЮРПХБЮЕЛ РНКЭЙН ТЮИКШ
                if ~Listing(k).isdir
                    % оПНБЕПХЛ, ВРНАШ ХЛЪ ТЮИКЮ МЮВХМЮКНЯЭ МЮ Setup Х ХЛЕКН
                    % ПЮЯЬХПЕМХЕ 'm'
                    if length(Listing(k).name) >= length('Setup.m')
                        if strcmp(Listing(k).name(1:length('Setup')), ...
                                'Setup') && strcmp(Listing(k).name( ...
                                end-1:end), '.m')
                            FileNames{end+1} = Listing(k).name; %#ok<AGROW>
                        end
                    end
                end
            end

    % нАПЮАНРЙЮ ЙЮФДНЦН МЮИДЕММНЦН ТЮИКЮ
        for k = 1:length(FileNames)
            % яНУПЮМХЛ РЕЙСЫЕЕ ЙНКХВЕЯРБН МЮАНПНБ ОЮПЮЛЕРПНБ
                NumParams = length(Params);

            % оНОПНАСЕЛ НРЙПШРЭ ТЮИК Я ОЮПЮЛЕРПЮЛХ
                try
                    fid = fopen(FileNames{k});
                catch
                    if strcmp(LogLanguage, 'Russian')
                        error(['мЕ СДЮКНЯЭ НРЙПШРЭ ТЮИК МЮЯРПНИЙХ ', ...
                            '%s!\n'], FileNames{k});
                    else
                        error('Failed to open setup file %s!\n', ...
                            FileNames{k});
                    end
                end
                
            % хМХЖХЮКХГЮЖХЪ НВЕПЕДМНЦН МЮАНПЮ ОЮПЮЛЕРПНБ
                BufParams = [];
                
            % оННВЕП╦ДМНЕ ЯВХРШБЮМХЕ ЯРПНЙ ХГ ТЮИКЮ
                tline = fgetl(fid);
                isFindEndOfParams = false; % ЩРН ОПХЯБНЕМХЕ МЕНАУНДХЛН МЮ
                    % ЯКСВЮИ, ЕЯКХ ТЮИК ОСЯРНИ
                while ischar(tline)
                    % дНАЮБХЛ 'BufParams.' ОЕПЕД ХЛЕМЕЛ ОНКЕИ БЕПУМЕЦН
                    % СПНБМЪ
                        for n = 1:length(FieldNames)
                            OldStr = [FieldNames{n}, '.'];
                            NewStr = ['BufParams.', OldStr];
                            tline = strrep(tline, OldStr, NewStr);
                        end

                    % оНОПНАСЕЛ БШОНКМХРЭ ЯРПНЙС
                        try
                            eval(tline);
                        catch
                            if strcmp(LogLanguage, 'Russian')
                                error(['мЕ СДЮКНЯЭ БШОНКМХРЭ ''%s'' ', ...
                                    'Б ТЮИКЕ %s!\n'], tline, FileNames{k});
                            else
                                error(['Failed to evaluate ''%s'' in ', ...
                                    'file %s!\n'], tline, FileNames{k});
                            end
                        end

                    % нОПЕДЕКХЛ, ЕЯРЭ КХ Б ЩРНИ ЯРПНЙЕ ТКЮЦ НЙНМВЮМХЪ
                    % МЮАНПЮ ОЮПЮЛЕРПНБ
                        isFindEndOfParams = contains(tline, ...
                            '% End of Params');
                    
                    % еЯКХ АШК МЮИДЕМ ТКЮЦ НЙНМВЮМХЪ МЮАНПЮ ОЮПЮЛЕРПНБ Х
                    % РЕЙСЫХИ МЮАНП ОЮПЮЛЕРПНБ МЕ ОСЯРНИ, РН МСФМН ДНАЮБХРЭ
                    % РЕЙСЫХИ МЮАНП ОЮПЮЛЕРПНБ Б ЙЮВЕЯРБЕ МНБНЦН МЮАНПЮ Х
                    % ХМХЖХЮКХГХПНБЮРЭ МЮЙНОКЕМХЕ МНБНЦН МЮАНПЮ ОЮПЮЛЕРПНБ
                        if isFindEndOfParams
                            if ~isempty(BufParams)
                                Params{end+1} = BufParams; %#ok<AGROW>
                                BufParams = [];
                            end
                        end
                    
                    % яВХРШБЮЕЛ НВЕПЕДМСЧ ЯРПНЙС ТЮИКЮ
                        tline = fgetl(fid);
                end

            % еЯКХ ТЮИК ГЮЙНМВХКЯЪ, Х РЕЙСЫХИ МЮАНП ОЮПЮЛЕРПНБ МЕ ОСЯРНИ,
            % РН МЮДН ДНАЮБХРЭ ЕЦН Б ЙЮВЕЯРБЕ МНБНЦН МЮАНПЮ ОЮПЮЛЕРПНБ
                if ~isFindEndOfParams
                    if ~isempty(BufParams)
                        Params{end+1} = BufParams; %#ok<AGROW>
                    end
                end

            % гЮЙПНЕЛ ТЮИК
                fclose(fid);

            % бШБНД ПЕГСКЭРЮРЮ МЮ ЩЙПЮМ
                if strcmp(LogLanguage, 'Russian')
                    fprintf(['%s хГ ТЮИКЮ %s ЯВХРЮМН %d МЮАНПНБ ', ...
                        'ОЮПЮЛЕРПНБ.\n'], datestr(now), FileNames{k}, ...
                        length(Params) - NumParams);
                else
                    fprintf(['%s %d parameter sets are parsed from ', ...
                        'file %s.\n'], datestr(now), length(Params) - ...
                        NumParams, FileNames{k});
                end
                fprintf('\n');
        end
        
    % еЯКХ МЕ СДЮКНЯЭ ЯНАПЮРЭ МХ НДХМ МЮАНП ОЮПЮЛЕРПНБ, РН ЯНГДЮДХЛ ОСЯРНИ
    % ДКЪ БШОНКМЕМХЪ ПЮЯВ╦РНБ Я ОЮПЮЛЕРПЮЛХ ОН СЛНКВЮМХЧ
        if isempty(Params)
            Params = cell(1);
            % бШБНД ПЕГСКЭРЮРЮ МЮ ЩЙПЮМ
                if strcmp(LogLanguage, 'Russian')
                    fprintf(['%s мЕ МЮИДЕМ МХ НДХМ МЮАНП ОЮПЮЛЕРПНБ, ', ...
                        'ОНЩРНЛС АСДЕР БШОНКМЕМ НДХМ ПЮЯВ╦Р Я ', ...
                        'ОЮПЮЛЕРПЮЛХ ОН СЛНКВЮМХЧ.\n'], datestr(now));
                else
                    fprintf(['%s No parameters were found thus one ', ...
                        'calculation with default parameters will be ', ...
                        'performed.\n'], datestr(now));
                end                    
                fprintf('\n');
        end