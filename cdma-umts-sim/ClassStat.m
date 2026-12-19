classdef ClassStat < handle
    properties (SetAccess = private)
        % оЮПЮЛЕРПШ, ХЯОНКЭГСЕЛШЕ ДКЪ МЮЙНОКЕМХЪ ЯРЮРХЯРХЙХ
            NumTrBits;   % ЙНКХВЕЯРБН ОЕПЕДЮММШУ АХР
            NumTrFrames; % ЙНКХВЕЯРБН ОЕПЕДЮММШУ ЙЮДПНБ
            NumErBits;   % ЙНКХВЕЯРБН НЬХАНВМШУ  АХР
            NumErFrames; % ЙНКХВЕЯРБН НЬХАНВМШУ  ЙЮДПНБ
        % оЕПЕЛЕММЮЪ СОПЮБКЕМХЪ ЪГШЙНЛ БШБНДЮ ХМТНПЛЮЖХХ ДКЪ ОНКЭГНБЮРЕКЪ
            LogLanguage;
    end
    methods
        function obj = ClassStat(LogLanguage) % йНМЯРПСЙРНП
            % хМХЖХЮКХГЮЖХЪ ГМЮВЕМХИ ОЕПЕЛЕММШУ ЯРЮРХЯРХЙХ
                obj.NumTrBits   = 0;
                obj.NumTrFrames = 0;
                obj.NumErBits   = 0;
                obj.NumErFrames = 0;
            % оЕПЕЛЕММЮЪ LogLanguage
                obj.LogLanguage = LogLanguage;
        end
        function Step(obj, Frame)
            % нАМНБКЕМХЕ ЯРЮРХЯРХЙХ
                obj.NumTrBits   = obj.NumTrBits   + ...
                    length(Frame.TxData);
                obj.NumTrFrames = obj.NumTrFrames + 1;
                Buf = sum(Frame.TxData ~= Frame.RxData);
                obj.NumErBits   = obj.NumErBits   + Buf;
                obj.NumErFrames = obj.NumErFrames + sign(Buf);
        end
        function Reset(obj)
            obj.NumTrBits   = 0;
            obj.NumTrFrames = 0;
            obj.NumErBits   = 0;
            obj.NumErFrames = 0;
        end            
    end
end