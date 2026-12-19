% Test 1: Transparent
disp('--- Testing Transparent Mode ---');
p = struct();
p = SetParams(p, 1, 'English');
p = CalcAndCheckParams(p, 'English');
[Objs, Ruler] = PrepareObjects(p, 1, 1, 'English');
txData = Objs{1}.Source.Step();
txEnc = Objs{1}.Encoder.StepTx(txData);
txInt = Objs{1}.Interleaver.StepTx(txEnc);
txMod = Objs{1}.Mapper.StepTx(txInt);
[rxSig, chParams] = Objs{1}.Channel.Step(txMod, 30);
rxMod = rxSig;
rxInt = Objs{1}.Mapper.StepRx(rxMod, chParams);
rxEnc = Objs{1}.Interleaver.StepRx(rxInt);
rxData = Objs{1}.Encoder.StepRx(rxEnc);
fprintf('Transparent bit errors at 30dB: %d\n', sum(txData ~= rxData));
DeleteObjects(Objs, Ruler);

% Test 2: Convolutional Code with Hard, Exact LLR, Approx LLR
decMethods = {'Hard decision', 'Log-likelihood ratio', 'Approximate log-likelihood ratio'};
for i = 1:length(decMethods)
    fprintf('--- Testing Conv Code with %s ---\n', decMethods{i});
    p = struct();
    p.Encoder.isTransparent = false;
    p.Encoder.Type = 'Convolutional';
    p.Mapper.Type = 'PSK';
    p.Mapper.ModulationOrder = 4;
    p.Mapper.DecisionMethod = decMethods{i};
    p.Source.NumBitsPerFrame = 500;
    p = SetParams(p, 1, 'English');
    p = CalcAndCheckParams(p, 'English');
    [Objs, Ruler] = PrepareObjects(p, 1, 1, 'English');
    txData = Objs{1}.Source.Step();
    txEnc = Objs{1}.Encoder.StepTx(txData);
    txInt = Objs{1}.Interleaver.StepTx(txEnc);
    txMod = Objs{1}.Mapper.StepTx(txInt);
    [rxSig, chParams] = Objs{1}.Channel.Step(txMod, 25);
    rxInt = Objs{1}.Mapper.StepRx(rxSig, chParams);
    rxEnc = Objs{1}.Interleaver.StepRx(rxInt);
    rxData = Objs{1}.Encoder.StepRx(rxEnc);
    fprintf('Conv %s errors at 25dB: %d (length: %d -> %d)\n', ...
        decMethods{i}, sum(txData ~= rxData), length(txData), length(rxData));
    DeleteObjects(Objs, Ruler);
end

% Test 3: LDPC DVB-S2 with 16APSK and Interleaver
for i = 1:length(decMethods)
    fprintf('--- Testing LDPC + Interleaver + 16APSK with %s ---\n', decMethods{i});
    p = struct();
    p.Encoder.isTransparent = false;
    p.Encoder.Type = 'LDPC';
    p.Encoder.Rate = 2/3;
    p.Interleaver.isTransparent = false;
    p.Mapper.Type = 'APSK';
    p.Mapper.ModulationOrder = 16;
    p.Mapper.DecisionMethod = decMethods{i};
    p = SetParams(p, 1, 'English');
    p = CalcAndCheckParams(p, 'English');
    [Objs, Ruler] = PrepareObjects(p, 1, 1, 'English');
    txData = Objs{1}.Source.Step();
    txEnc = Objs{1}.Encoder.StepTx(txData);
    txInt = Objs{1}.Interleaver.StepTx(txEnc);
    txMod = Objs{1}.Mapper.StepTx(txInt);
    [rxSig, chParams] = Objs{1}.Channel.Step(txMod, 20);
    rxInt = Objs{1}.Mapper.StepRx(rxSig, chParams);
    rxEnc = Objs{1}.Interleaver.StepRx(rxInt);
    rxData = Objs{1}.Encoder.StepRx(rxEnc);
    fprintf('LDPC %s errors at 20dB: %d (length: %d -> %d)\n', ...
        decMethods{i}, sum(txData ~= rxData), length(txData), length(rxData));
    DeleteObjects(Objs, Ruler);
end
disp('ALL COMPONENT TESTS COMPLETED!');
