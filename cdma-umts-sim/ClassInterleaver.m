classdef ClassInterleaver < handle
    properties (SetAccess = private) % оЕПЕЛЕММШЕ ХГ ОЮПЮЛЕРПНБ
        % мСФМН КХ БШОНКМЪРЭ ОЕПЕЛЕФЕМХЕ Х ДЕОЕПЕЛЕФЕМХЕ
            isTransparent;
        % оЕПЕЛЕММЮЪ СОПЮБКЕМХЪ ЪГШЙНЛ БШБНДЮ ХМТНПЛЮЖХХ ДКЪ ОНКЭГНБЮРЕКЪ
            LogLanguage;
    end
    properties (SetAccess = private) % бШВХЯКЪЕЛШЕ ОЕПЕЛЕММШЕ
    end
    methods
        function obj = ClassInterleaver(Params, LogLanguage) % йНМЯРПСЙРНП
            % бШДЕКХЛ ОНКЪ Params, МЕНАУНДХЛШЕ ДКЪ ХМХЖХЮКХГЮЖХХ
                Interleaver  = Params.Interleaver;
            % хМХЖХЮКХГЮЖХЪ ГМЮВЕМХИ ОЕПЕЛЕММШУ ХГ ОЮПЮЛЕРПНБ
                obj.isTransparent = Interleaver.isTransparent;
            % оЕПЕЛЕММЮЪ LogLanguage
                obj.LogLanguage = LogLanguage;
        end
        function OutData = StepTx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end
            
            % гДЕЯЭ ДНКФМЮ АШРЭ ОПНЖЕДСПЮ ОЕПЕЛЕФЕМХЪ
            OutData = InData;
        end
        function OutData = StepRx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return
            end
            
            % гДЕЯЭ ДНКФМЮ АШРЭ ОПНЖЕДСПЮ ДЕОЕПЕЛЕФЕМХЪ
            OutData = InData;
        end
    end
end