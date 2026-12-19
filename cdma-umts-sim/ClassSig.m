classdef ClassSig < handle
    properties (SetAccess = private) % оЕПЕЛЕММШЕ ХГ ОЮПЮЛЕРПНБ
        % мСФМН КХ БШОНКМЪРЭ ТНПЛХПНБЮМХЕ ЯХЦМЮКЮ Х БШОНКМЪРЭ ЕЦН НАПЮАНРЙС
        % ОПХ ОПХ╦ЛЕ
            isTransparent;
        % оЕПЕЛЕММЮЪ СОПЮБКЕМХЪ ЪГШЙНЛ БШБНДЮ ХМТНПЛЮЖХХ ДКЪ ОНКЭГНБЮРЕКЪ
            LogLanguage;
    end
    properties (SetAccess = private) % бШВХЯКЪЕЛШЕ ОЕПЕЛЕММШЕ
    end
    methods
        function obj = ClassSig(Params, LogLanguage) % йНМЯРПСЙРНП
            % бШДЕКХЛ ОНКЪ Params, МЕНАУНДХЛШЕ ДКЪ ХМХЖХЮКХГЮЖХХ
                Sig  = Params.Sig;
            % хМХЖХЮКХГЮЖХЪ ГМЮВЕМХИ ОЕПЕЛЕММШУ ХГ ОЮПЮЛЕРПНБ
                obj.isTransparent = Sig.isTransparent;
            % оЕПЕЛЕММЮЪ LogLanguage
                obj.LogLanguage = LogLanguage;
        end
        function OutData = StepTx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end
            
            % гДЕЯЭ ДНКФМЮ АШРЭ ОПНЖЕДСПЮ ТНПЛХПНБЮМХЪ ЯХЦМЮКЮ
            OutData = InData;
        end
        function OutData = StepRx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end
            
            % гДЕЯЭ ДНКФМЮ АШРЭ ОПНЖЕДСПЮ, НАПЮРМЮЪ ОНЖЕДСПЕ ТНПЛХПНБЮМХЪ
            % ЯХЦМЮКЮ
            OutData = InData;
        end
    end
end