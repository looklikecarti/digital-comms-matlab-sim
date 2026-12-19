classdef ClassChannel < handle
% CLASSCHANNEL Многолучевой рэлеевский канал с АБГШ и имитацией непрерывности
%   Модели каналов UMTS: EPA, EVA, ETU и однолучевой канал АБГШ.

    properties (SetAccess = private)
        isTransparent;     % Прозрачность канала
        Type;              % 'AWGN', 'EPA', 'EVA', 'ETU'
        SampleRate;        % Чиповая частота Fs = 3.84e6 Гц
        Npad;              % Длина префикса/суффикса для непрерывности передачи
        SF;                % Коэффициент расширения спектра
        LogLanguage;       % Язык лога
    end

    properties (SetAccess = private)
        RayChan;           % Объект comm.RayleighChannel
        filtDelay;         % Задержка формирующего фильтра канала
        Ps;                % Мощность модуляционного символа
        Pb;                % Мощность модуляционного бита
        Pbd;               % Мощность информационного бита
    end

    methods
        function obj = ClassChannel(Params, Objs, LogLanguage)
            Channel = Params.Channel;
            obj.isTransparent = Channel.isTransparent;
            obj.LogLanguage   = LogLanguage;
            obj.Type          = Channel.Type;
            obj.SampleRate    = 3.84e6;
            obj.Npad          = 100;

            if isfield(Params, 'CDMA') && ~Params.CDMA.isTransparent
                obj.SF = Params.CDMA.SF;
            else
                obj.SF = 1;
            end

            % Средняя мощность созвездия
            Const = Objs.Mapper.Constellation;
            obj.Ps = mean((abs(Const)).^2);
            obj.Pb = obj.Ps / Objs.Mapper.log2M;
            if isprop(Objs.Encoder, 'Rate') && ~isempty(Objs.Encoder.Rate)
                obj.Pbd = obj.Pb / Objs.Encoder.Rate;
            else
                obj.Pbd = obj.Pb;
            end

            % Настройка объекта comm.RayleighChannel для многолучевых моделей
            switch upper(obj.Type)
                case 'EPA'
                    delays = [0, 30, 70, 90, 110, 190, 410] * 1e-9;
                    gains  = [0.0, -1.0, -2.0, -3.0, -8.0, -17.2, -20.8];
                    obj.RayChan = comm.RayleighChannel( ...
                        'SampleRate', obj.SampleRate, ...
                        'PathDelays', delays, ...
                        'AveragePathGains', gains, ...
                        'MaximumDopplerShift', 0, ...
                        'PathGainsOutputPort', true);
                    chInfo = info(obj.RayChan);
                    obj.filtDelay = chInfo.ChannelFilterDelay;

                case 'EVA'
                    delays = [0, 30, 150, 310, 370, 710, 1090, 1730, 2510] * 1e-9;
                    gains  = [0.0, -1.5, -1.4, -3.6, -0.6, -9.1, -7.0, -12.0, -16.9];
                    obj.RayChan = comm.RayleighChannel( ...
                        'SampleRate', obj.SampleRate, ...
                        'PathDelays', delays, ...
                        'AveragePathGains', gains, ...
                        'MaximumDopplerShift', 0, ...
                        'PathGainsOutputPort', true);
                    chInfo = info(obj.RayChan);
                    obj.filtDelay = chInfo.ChannelFilterDelay;

                case 'ETU'
                    delays = [0, 50, 120, 200, 230, 500, 1600, 2300, 5000] * 1e-9;
                    gains  = [-1.0, -1.0, -1.0, 0.0, 0.0, 0.0, -3.0, -5.0, -7.0];
                    obj.RayChan = comm.RayleighChannel( ...
                        'SampleRate', obj.SampleRate, ...
                        'PathDelays', delays, ...
                        'AveragePathGains', gains, ...
                        'MaximumDopplerShift', 0, ...
                        'PathGainsOutputPort', true);
                    chInfo = info(obj.RayChan);
                    obj.filtDelay = chInfo.ChannelFilterDelay;

                otherwise % 'AWGN' или однолучевой канал
                    obj.RayChan = [];
                    obj.filtDelay = 0;
            end
        end

        function [OutData, InstChannelParams] = Step(obj, InData, h2dB)
            if obj.isTransparent
                OutData = InData;
                InstChannelParams.Variance = 1;
                InstChannelParams.h = 1;
                InstChannelParams.filtDelay = 0;
                InstChannelParams.Npad = 0;
                InstChannelParams.rx_ext = InData;
                return;
            end

            % Мощность шума на чип: при расширении SF шум на чип больше в SF раз,
            % так как при дерасширении в приёмнике происходит усреднение SF отсчетов
            Sigma = sqrt(obj.Pbd * obj.SF * 10^(-h2dB/10) / 2);
            InstChannelParams.Variance = 2 * Sigma^2;

            if isempty(obj.RayChan)
                % Однолучевой канал / AWGN
                Noise = (randn(length(InData), 1) + 1i * randn(length(InData), 1)) * Sigma;
                OutData = InData + Noise;

                InstChannelParams.h = 1;
                InstChannelParams.filtDelay = 0;
                InstChannelParams.Npad = 0;
                InstChannelParams.rx_ext = OutData;
            else
                % Многолучевой рэлеевский канал с квазистатическими замираниями
                reset(obj.RayChan);

                % Имитация непрерывности передачи:
                % Добавление конца полезного сигнала в начало и начала полезного сигнала в конец
                N = length(InData);
                tx_ext = [InData(N - obj.Npad + 1 : N); InData; InData(1 : obj.Npad)];

                % Прохождение через многолучевой канал
                [rx_faded, pathGains] = obj.RayChan(tx_ext);

                % Вычисление точной импульсной характеристики дискретного канала
                chInfo = info(obj.RayChan);
                h = pathGains(1, :) * chInfo.ChannelFilterCoefficients;

                % Добавление шума АБГШ
                Noise = (randn(length(rx_faded), 1) + 1i * randn(length(rx_faded), 1)) * Sigma;
                rx_ext = rx_faded + Noise;

                % Выделение центрального кадра
                I_start = 1 + obj.Npad + obj.filtDelay;
                OutData = rx_ext(I_start : I_start + N - 1);

                InstChannelParams.h = h;
                InstChannelParams.filtDelay = obj.filtDelay;
                InstChannelParams.Npad = obj.Npad;
                InstChannelParams.rx_ext = rx_ext;
            end
        end
    end
end
