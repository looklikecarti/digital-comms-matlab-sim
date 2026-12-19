# Digital Communications OOP Simulators (MATLAB)

Object-oriented **MATLAB** simulation frameworks for physical-layer digital communications:
1. **`shannon-ber-sim/`** — BER/FER performance and Shannon efficiency analysis for coded **QPSK**, **16-QAM**, and **DVB-S2 16-APSK LDPC** systems.
2. **`cdma-umts-sim/`** — **3G UMTS / WCDMA** physical-layer simulator featuring OVSF Hadamard spreading, complex scrambling, pulse-shaping filters, ITU/3GPP multipath Rayleigh channels (`EPA`, `EVA`, `ETU`), and multi-finger **Rake + MRC/ZF** reception.

![CDMA AWGN BER Performance](cdma-umts-sim/Results_Exp1/Fig_Exp1_AWGN.png)

## 1. Coded Modulation & Shannon Efficiency (`shannon-ber-sim/`)

- Modular MATLAB OOP architecture (`ClassSource`, `ClassEncoder`, `ClassInterleaver`, `ClassMapper`, `ClassChannel`, `ClassBERRuler`, `ClassStat`, `ClassSig`).
- **Experiment 1 (`Setup_Exp1.m`):** Compares uncoded vs. convolutionally coded **QPSK** and **16-QAM** across three demapper modes: *Hard decision*, *Exact LLR*, and *Approximate LLR*.
- **Experiment 2 (`Setup_Exp2.m`):** BER/FER sensitivity to data block length under convolutional coding.
- **Experiment 3 (`Setup_Exp3.m`):** **DVB-S2 LDPC (16-APSK, Rate 2/3)** with and without interleaving across Hard / Exact LLR / Approx LLR detection.
- Includes `PlotShannonPlane.m` for comparing simulated operating points against the Shannon limit and `DrawBERAndFER.m` for BER/FER curves.

## 2. WCDMA / UMTS CDMA Simulator (`cdma-umts-sim/`)

- Implements complex primary scrambling code generation (`GenScrCode.m`, 3GPP TS 25.213 polynomials, 38,400 chips per 10 ms frame @ `3.84 Mcps`).
- `ClassCDMA.m`: OVSF Hadamard spreading/despreading, scrambling/descrambling, and time-domain **Rake receiver** (1–4 paths) with **MRC combining & ZF normalization**.
- `ClassChannel.m`: AWGN and standardized ITU/3GPP fading profiles (**EPA**, **EVA**, **ETU**) with continuous prefix/suffix framing.
- Detailed architecture notes are available in [cdma-umts-sim/README.md](cdma-umts-sim/README.md).

## Repository Structure

```text
digital-comms-matlab-sim/
├── shannon-ber-sim/
│   ├── Main.m, RunExperiment.m, Setup_Exp1..3.m
│   ├── Class*.m                     # Modular PHY chain classes
│   ├── PlotShannonPlane.m, DrawBERAndFER.m
│   └── Results_Exp1/                # Sample BER/FER simulation logs & .mat outputs
└── cdma-umts-sim/
    ├── Main.m, RunAllExperiments.m, Setup_Exp1..4.m
    ├── ClassCDMA.m, GenScrCode.m, ClassChannel.m, ClassFilter.m
    ├── Plot_Exp1..4.m, test_smoke.m
    ├── README.md                    # Detailed CDMA model documentation
    └── Results_Exp1/                # Sample AWGN logs, .mat files & BER plot
```

## Quick Start (MATLAB)

```matlab
% 1. Coded modulation & Shannon efficiency
cd('shannon-ber-sim');
Main(1, 1, 'Russian', 'Setup_Exp1.m');

% 2. WCDMA / UMTS CDMA simulator (smoke test + experiments)
cd('../cdma-umts-sim');
test_smoke
RunAllExperiments
```
