% =========================================================================
% Эксперимент 1: Сравнение помехоустойчивости ФМ-4 и КАМ-16 
% без кодирования и со свёрточным кодированием для трёх типов решений:
% Hard decision, Log-likelihood ratio, Approximate log-likelihood ratio.
% =========================================================================

% --- Набор 1: ФМ-4 (QPSK), без кодирования (Hard decision) ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QPSK_Uncoded';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = true;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Hard decision';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 2: ФМ-4 (QPSK), свёрточный код, Hard decision ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QPSK_Conv_Hard';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Hard decision';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 3: ФМ-4 (QPSK), свёрточный код, Exact LLR ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QPSK_Conv_ExactLLR';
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

% --- Набор 4: ФМ-4 (QPSK), свёрточный код, Approx LLR ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QPSK_Conv_ApproxLLR';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'PSK';
Mapper.ModulationOrder = 4;
Mapper.DecisionMethod = 'Approximate log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 5: КАМ-16 (16-QAM), без кодирования (Hard decision) ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QAM16_Uncoded';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = true;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'QAM';
Mapper.ModulationOrder = 16;
Mapper.DecisionMethod = 'Hard decision';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 6: КАМ-16 (16-QAM), свёрточный код, Hard decision ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QAM16_Conv_Hard';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'QAM';
Mapper.ModulationOrder = 16;
Mapper.DecisionMethod = 'Hard decision';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 7: КАМ-16 (16-QAM), свёрточный код, Exact LLR ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QAM16_Conv_ExactLLR';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'QAM';
Mapper.ModulationOrder = 16;
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;

% End of Params

% --- Набор 8: КАМ-16 (16-QAM), свёрточный код, Approx LLR ---
Common.SaveDirName = 'Results_Exp1';
Common.SaveFileName = 'QAM16_Conv_ApproxLLR';
Source.NumBitsPerFrame = 1000;
Encoder.isTransparent = false;
Encoder.Type = 'Convolutional';
Encoder.Rate = 1/2;
Encoder.Trellis = poly2trellis(7, [171 133]);
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'QAM';
Mapper.ModulationOrder = 16;
Mapper.DecisionMethod = 'Approximate log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 200;
BER.h2dBMaxStep = 1.0;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 100;
