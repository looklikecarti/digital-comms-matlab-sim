function S = GenScrCode(ScrCodeNum)
% GENSCRCODE Генерация скремблирующей последовательности стандарта UMTS (3GPP TS 25.213)
%   S = GenScrCode(ScrCodeNum) возвращает комплексную последовательность
%   размером 1x38400 для первичного скремблирующего кода с номером ScrCodeNum (от 1 до 512).

    if nargin < 1 || isempty(ScrCodeNum)
        ScrCodeNum = 1;
    end
    if ScrCodeNum < 1 || ScrCodeNum > 512
        error('Номер скремблирующего кода ScrCodeNum должен быть целым числом от 1 до 512.');
    end

    persistent x_seq y_seq L
    if isempty(x_seq)
        L = 2^18 - 1; % 262143
        x_seq = zeros(L, 1, 'int8');
        y_seq = zeros(L, 1, 'int8');
        x_seq(1) = 1;
        y_seq(1:18) = 1;

        for i = 1:(L - 18)
            x_seq(i + 18) = bitxor(x_seq(i + 7), x_seq(i));
            y_seq(i + 18) = bitxor(bitxor(bitxor(y_seq(i + 10), y_seq(i + 7)), y_seq(i + 5)), y_seq(i));
        end
    end

    Nc = 38400;
    n = 16 * (ScrCodeNum - 1);
    i_idx = (0:(Nc + 131072 - 1))';

    % zn(i) = (x((i + n) mod (2^18 - 1)) + y(i mod (2^18 - 1))) mod 2
    idx_x = mod(i_idx + n, L) + 1;
    idx_y = mod(i_idx, L) + 1;
    zn = bitxor(x_seq(idx_x), y_seq(idx_y));

    % Zn(i) = 1 if zn(i) == 0, -1 if zn(i) == 1
    Zn = 1 - 2 * double(zn);

    % Sn(i) = Zn(i) + j * Zn((i + 131072) mod (2^18 - 1))
    S_col = Zn(1:Nc) + 1j * Zn(131073:131072 + Nc);

    % Возвращаем строку 1x38400 в соответствии с ТЗ
    S = S_col.';
end
