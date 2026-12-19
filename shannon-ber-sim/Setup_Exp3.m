% =========================================================================
% Эксперимент 3: Сравнение помехоустойчивости приёма сигналов с кодированием
% LDPC DVB-S2 (16APSK, Rate 2/3) при наличии и отсутствии перемежителя,
% а также для трёх типов решений (Hard, Exact LLR, Approx LLR).
% =========================================================================

% --- Набор 1: Без перемежителя, Hard decision ---
Common.SaveDirName = 'Results_Exp3';
Common.SaveFileName = 'LDPC_16APSK_NoInt_Hard';
Encoder.isTransparent = false;
Encoder.Type = 'LDPC';
Encoder.Rate = 2/3;
Encoder.MaxNumIterations = 30;
Interleaver.isTransparent = true;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'APSK';
Mapper.ModulationOrder = 16;
Mapper.CodeIdentifier = '2/3';
Mapper.DecisionMethod = 'Hard decision';
BER.MinBER = 1e-4;
BER.MinNumErBits = 100;
BER.h2dBMaxStep = 0.8;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 1;

% End of Params

% --- Набор 2: Без перемежителя, Exact LLR ---
Common.SaveDirName = 'Results_Exp3';
Common.SaveFileName = 'LDPC_16APSK_NoInt_ExactLLR';
Encoder.isTransparent = false;
Encoder.Type = 'LDPC';
Encoder.Rate = 2/3;
Encoder.MaxNumIterations = 30;
Interleaver.isTransparent = true;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'APSK';
Mapper.ModulationOrder = 16;
Mapper.CodeIdentifier = '2/3';
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 100;
BER.h2dBMaxStep = 0.8;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 1;

% End of Params

% --- Набор 3: Без перемежителя, Approx LLR ---
Common.SaveDirName = 'Results_Exp3';
Common.SaveFileName = 'LDPC_16APSK_NoInt_ApproxLLR';
Encoder.isTransparent = false;
Encoder.Type = 'LDPC';
Encoder.Rate = 2/3;
Encoder.MaxNumIterations = 30;
Interleaver.isTransparent = true;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'APSK';
Mapper.ModulationOrder = 16;
Mapper.CodeIdentifier = '2/3';
Mapper.DecisionMethod = 'Approximate log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 100;
BER.h2dBMaxStep = 0.8;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 1;

% End of Params

% --- Набор 4: С перемежителем DVB-S2, Hard decision ---
Common.SaveDirName = 'Results_Exp3';
Common.SaveFileName = 'LDPC_16APSK_WithInt_Hard';
Encoder.isTransparent = false;
Encoder.Type = 'LDPC';
Encoder.Rate = 2/3;
Encoder.MaxNumIterations = 30;
Interleaver.isTransparent = false;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'APSK';
Mapper.ModulationOrder = 16;
Mapper.CodeIdentifier = '2/3';
Mapper.DecisionMethod = 'Hard decision';
BER.MinBER = 1e-4;
BER.MinNumErBits = 100;
BER.h2dBMaxStep = 0.8;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 1;

% End of Params

% --- Набор 5: С перемежителем DVB-S2, Exact LLR ---
Common.SaveDirName = 'Results_Exp3';
Common.SaveFileName = 'LDPC_16APSK_WithInt_ExactLLR';
Encoder.isTransparent = false;
Encoder.Type = 'LDPC';
Encoder.Rate = 2/3;
Encoder.MaxNumIterations = 30;
Interleaver.isTransparent = false;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'APSK';
Mapper.ModulationOrder = 16;
Mapper.CodeIdentifier = '2/3';
Mapper.DecisionMethod = 'Log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 100;
BER.h2dBMaxStep = 0.8;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 1;

% End of Params

% --- Набор 6: С перемежителем DVB-S2, Approx LLR ---
Common.SaveDirName = 'Results_Exp3';
Common.SaveFileName = 'LDPC_16APSK_WithInt_ApproxLLR';
Encoder.isTransparent = false;
Encoder.Type = 'LDPC';
Encoder.Rate = 2/3;
Encoder.MaxNumIterations = 30;
Interleaver.isTransparent = false;
Mapper.isTransparent = false;
Channel.isTransparent = false;
Mapper.Type = 'APSK';
Mapper.ModulationOrder = 16;
Mapper.CodeIdentifier = '2/3';
Mapper.DecisionMethod = 'Approximate log-likelihood ratio';
BER.MinBER = 1e-4;
BER.MinNumErBits = 100;
BER.h2dBMaxStep = 0.8;
BER.h2dBMinStep = 0.2;
Common.NumOneIterFrames = 1;
