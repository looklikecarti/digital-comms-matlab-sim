
sym0 = pskmod([0; 0], 4, 0, 'gray', 'InputType', 'bit');
llr_psk = pskdemod(sym0, 4, 0, 'gray', 'OutputType', 'llr', 'NoiseVariance', 0.1);
disp(['pskdemod bit [0; 0] LLR: ', num2str(llr_psk.')]);

sym_apsk = dvbsapskmod([0; 0; 0; 0], 16, 's2', '2/3', 'InputType', 'bit', 'UnitAveragePower', true);
llr_apsk = dvbsapskdemod(sym_apsk, 16, 's2', '2/3', 'OutputType', 'llr', 'NoiseVariance', 0.1, 'UnitAveragePower', true);
disp(['dvbsapskdemod bit [0; 0; 0; 0] LLR: ', num2str(llr_apsk.')]);

trellis = poly2trellis(7, [171 133]);
decSoft = comm.ViterbiDecoder(trellis, 'InputFormat', 'Unquantized', 'TerminationMethod', 'Truncated', 'TracebackDepth', 34);
v_pos = decSoft(ones(100, 1)*10);
disp(['Viterbi decode +10: sum=', num2str(sum(v_pos))]);
decSoft.reset();
v_neg = decSoft(ones(100, 1)*(-10));
disp(['Viterbi decode -10: sum=', num2str(sum(v_neg))]);

H = dvbs2ldpc(1/2);
decLDPC = comm.LDPCDecoder(H);
l_pos = decLDPC(ones(64800, 1)*10);
disp(['LDPC decode +10: sum=', num2str(sum(l_pos))]);
l_neg = decLDPC(ones(64800, 1)*(-10));
disp(['LDPC decode -10: sum=', num2str(sum(l_neg))]);
