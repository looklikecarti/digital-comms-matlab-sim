function [Objs, Ruler] = PrepareObjects(Params, ParamsNum, NumParams, ...
    LogLanguage)
% PREPAREOBJECTS Функция инициализации объектов модели

    Objs = cell(Params.Common.NumWorkers, 1);
    
    for k = 1:Params.Common.NumWorkers
        Objs{k}.Source      = ClassSource(Params, LogLanguage);
        Objs{k}.Encoder     = ClassEncoder(Params, LogLanguage);
        Objs{k}.Interleaver = ClassInterleaver(Params, LogLanguage);
        Objs{k}.Mapper      = ClassMapper(Params, LogLanguage);
        Objs{k}.CDMA        = ClassCDMA(Params, Objs{k}, LogLanguage);
        Objs{k}.Filter      = ClassFilter(Params, LogLanguage);
        Objs{k}.Sig         = ClassSig(Params, LogLanguage);
        Objs{k}.Channel     = ClassChannel(Params, Objs{k}, LogLanguage);
        Objs{k}.Stat        = ClassStat(LogLanguage);
    end

    Ruler = ClassBERRuler(Params, ParamsNum, NumParams, LogLanguage);
end
