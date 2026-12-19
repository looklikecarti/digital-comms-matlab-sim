classdef ClassSource < handle
    properties (SetAccess = private) % оЕПЕЛЕММШЕ ХГ ОЮПЮЛЕРПНБ
        % йНКХВЕЯРБН АХР Б НДМНЛ ЙЮДПЕ
            NumBitsPerFrame;
        % оЕПЕЛЕММЮЪ СОПЮБКЕМХЪ ЪГШЙНЛ БШБНДЮ ХМТНПЛЮЖХХ ДКЪ ОНКЭГНБЮРЕКЪ
            LogLanguage;
    end
    properties (SetAccess = private) % бШВХЯКЪЕЛШЕ ОЕПЕЛЕММШЕ
    end
    methods
        function obj = ClassSource(Params, LogLanguage) % йНМЯРПСЙРНП
            % бШДЕКХЛ ОНКЪ Params, МЕНАУНДХЛШЕ ДКЪ ХМХЖХЮКХГЮЖХХ
                Source  = Params.Source;
            % хМХЖХЮКХГЮЖХЪ ГМЮВЕМХИ ОЕПЕЛЕММШУ ХГ ОЮПЮЛЕРПНБ
                obj.NumBitsPerFrame = Source.NumBitsPerFrame;
            % оЕПЕЛЕММЮЪ LogLanguage
                obj.LogLanguage = LogLanguage;
        end
        function Bits = Step(obj)
            Bits = randi(2, obj.NumBitsPerFrame, 1) - 1;
        end
    end
end