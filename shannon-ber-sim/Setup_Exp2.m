% =========================================================================
% Эксперимент 2: Исследование зависимости битовой (BER) и кадровой (FER) 
% помехоустойчивости при свёрточном кодировании от длины блока данных.
% =========================================================================

% --- Набор 1: Длина информационного блока N = 100 бит ---
Common.SaveDirName = 'Results_Exp2';
Common.SaveFileName = 'Conv_BlockLen_100';
Source.NumBitsPerFrame = 100;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 200;

% End of Params

% --- Набор 2: Длина информационного блока N = 500 бит ---
Common.SaveDirName = 'Results_Exp2';
Common.SaveFileName = 'Conv_BlockLen_500';
Source.NumBitsPerFrame = 500;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 3: Длина информационного блока N = 1000 бит ---
Common.SaveDirName = 'Results_Exp2';
Common.SaveFileName = 'Conv_BlockLen_1000';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 4: Длина информационного блока N = 4000 бит ---
Common.SaveDirName = 'Results_Exp2';
Common.SaveFileName = 'Conv_BlockLen_4000';
Source.NumBitsPerFrame = 4000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 50;
