classdef ClassFilter < handle
    properties (SetAccess = private)
        isTransparent;
        Type;
        Beta;
        Span;
        Sps;
        LogLanguage;
    end

    properties (SetAccess = private)
        Coeffs;
        TotalDelay;
    end

    methods
        function obj = ClassFilter(Params, LogLanguage)
            Filter = Params.Filter;
            obj.isTransparent = Filter.isTransparent;
            obj.Type          = Filter.Type;
            obj.Beta          = Filter.Beta;
            obj.Span          = Filter.Span;
            obj.Sps           = Filter.Sps;
            obj.LogLanguage   = LogLanguage;

            if ~obj.isTransparent
                obj.Coeffs = rcosdesign(obj.Beta, obj.Span, obj.Sps, 'sqrt');
                obj.TotalDelay = obj.Span * obj.Sps;
            end
        end

        function OutData = StepTx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return;
            end
            upsampled = upsample(InData, obj.Sps);
            filterDelay = obj.TotalDelay / 2;
            upsampledWithTail = [upsampled(:); zeros(filterDelay, 1)];
            OutData = filter(obj.Coeffs, 1, upsampledWithTail);
        end

        function OutData = StepRx(obj, InData)
            if obj.isTransparent
                OutData = InData;
                return;
            end
            filterDelay = obj.TotalDelay / 2;
            inDataWithTail = [InData(:); zeros(filterDelay, 1)];
            filtered = filter(obj.Coeffs, 1, inDataWithTail);
            
            startIndex = obj.TotalDelay + 1;
            numSymbols = (length(InData) - filterDelay) / obj.Sps;
            endIndex = startIndex + (round(numSymbols) - 1) * obj.Sps;
            
            downsampled = filtered(startIndex : obj.Sps : endIndex);
            OutData = downsampled(:);
        end
    end
end