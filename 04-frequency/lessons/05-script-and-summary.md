# Lesson 5 · The whole course as one script, and what to take away

Everything in Lessons 1 to 4 runs from one script,
[`course4_frequency.m`](../code/course4_frequency.m). This lesson explains how it is
organised, lists every number it should print, and ends with what I'd want to remember
from this course.

⏱ about 20 minutes · previous: [Lesson 4](04-mu-beta-erd-ers.md)

---

## The files

| File | What it does |
|---|---|
| [`course4_frequency.m`](../code/course4_frequency.m) | the whole course: Part A (ds003690) and Part B (Reading data) |
| [`c3_preprocess.m`](../code/c3_preprocess.m) | the Course 3 cleaning, used only if the cleaned file isn't there yet |
| [`c3_reading2eeglab.m`](../code/c3_reading2eeglab.m) | converts one Reading participant to an EEGLAB dataset, with FCz restored |

Set `dataroot` at the top to your data folder. If you ran Course 3, the script starts from
its cleaned file. If not, it downloads the two ds003690 runs and cleans them first. The
Reading zip is large, so download it yourself first (Course 3, Lesson 4). All settings sit
in the struct `P` at the top.

## How it is organised

| Section | Lesson | What it does |
|---|---|---|
| A1 | 1 | load the cleaned data, or make it with the Course 3 pipeline |
| A2 | 1 | Welch spectra, alpha peaks, the muscle channel, the 1/f slope, the EEGLAB spectrum plot |
| A3 | 2 | target epochs from −1.2 to 1.5 s, whole-epoch mean removed, ±150 µV rejection |
| A4 | 2, 3 | ERSP, induced ERSP and ITC at six channels; chance level and threshold; the EEGLAB plot at Cz |
| B1 | 4 | wavelet power per person, channel and condition (C3, Cz, C4) |
| B2 | 4 | ERD % in three windows, t-tests across the 14 people |
| B3 | 4 | lateralization, and the rest trials as an alternative reference |

On my laptop (16 GB RAM) the whole script ran in about 4 minutes, including the
cleaning of the ds003690 data from scratch.

## What it should print

These are the numbers from my verification run: a fresh MATLAB session, the cleaned file
moved away, the script run from start to end. Part A depends on ICA through the cleaning.
`c3_preprocess` fixes the random seed and two runs on my laptop gave identical results,
but another MATLAB version or computer may give slightly different components, and then
the Part A numbers move a little. Part B doesn't use ICA and is exactly reproducible.

| Tag | Value |
|---|---|
| `[clean]` | (only if the cleaned file was missing) Eye components 0.92 and 0.64, as in Course 3 (*may vary*) |
| `[data]` | 61 EEG channels, 250 Hz, 16.8 min |
| `[psd]` | 1006 s used, resolution 0.50 Hz |
| `[psd]` | Oz alpha peak 10.0 Hz, 5.24 µV²/Hz (+7.2 dB); C3 and C4 peak at 11.0 Hz |
| `[psd]` | AF4 25–45 Hz −2.5 dB; median over channels −15.0 dB |
| `[psd]` | strongest 8–12 Hz: Oz O1 CB1 PO8 PO6 CB2 |
| `[psd]` | Pz slope −1.68; alpha 8.9 dB above the fit |
| `[tf]` | 100 target epochs kept; output −784 to 1080 ms; ITC chance 0.09, threshold 0.21 |
| `[tf]` | Cz theta 100–300 ms +1.45 dB (induced +1.42), ITC 0.09 |
| `[tf]` | C4 alpha 300–600 ms −4.06 dB (induced −4.11), 600–1000 ms −5.37 dB; beta −2.02 dB |
| `[tf]` | C3 alpha 300–600 ms −1.28 dB |
| `[itc]` | Cz max 0.27 at 6 Hz, 396 ms; Pz 0.34 at 5 Hz, 348 ms; C4 0.44 at 4 Hz, 404 ms |
| `[rd]` | output −2582 to 2582 ms |
| `[erd]` | mu −1500..−500 ms, right taps, C3: −15.1 % (SE 3.8), t(13) = −3.94, 11/14 negative |
| `[erd]` | beta −500..500 ms: C3 −22.5 / C4 −21.2 % (right taps), C3 −19.9 / C4 −24.8 % (left taps) |
| `[erd]` | beta 1000..2500 ms, right taps, C3: +19.6 % (SE 8.4), t(13) = +2.33, p = 0.037 |
| `[erd]` | rest trials: every value between −3 % and +8 %, none significant |
| `[lat]` | contra − ipsi: mu +0.5 % (t = 0.14), beta −3.1 % (t = −1.61) |
| `[ref]` | mu against rest trials, −2500..−1500 ms: −5.1 to −14.0 %; −500..500 ms: −16.7 to −30.6 % |

## Using it on your own data

1. **Epoch length.** Time-frequency output is shorter than the epoch by half the longest
   wavelet on each side (about 0.42 s here). Cut epochs long enough.
2. **Baseline or reference.** Choose it before looking at the results, check that it is
   inside the output, and ask what the person was doing during it.
3. **Frequencies and cycles.** Wavelets with 3 to 10 cycles are the usual range (Cohen,
   2014). More cycles give sharper frequency resolution, if your effects last long enough
   to allow it.
4. **Bands and windows.** As with ERP windows in Course 3, decide them in advance.
5. **Statistics.** One person gives descriptions. For a claim, test across people, as in
   Lesson 4, and correct for the number of tests (Course 6).

## What to take away

- **A spectrum has two parts.** Peaks are oscillations; under them lies a 1/f background.
  A change in band power can come from either.
- **Look at all channels.** One muscle channel (AF4) stood out at once in the spectrum and
  would have biased any frontal high-frequency measure.
- **Time and frequency resolution trade off.** $\sigma_t \sigma_f = 1/(2\pi)$ for a Morlet
  wavelet. The number of cycles is a choice, not a detail.
- **ERSP is relative to a baseline, and the baseline is part of the result.** In both
  datasets the reference period was not a neutral state.
- **ITC has a chance level.** With 100 trials, 0.09 is nothing and 0.21 is the p < 0.01
  threshold at a single point.
- **Total power = evoked + induced, exactly.** But "induced" also holds evoked activity that
  jitters in latency. ITC is the second check.
- **Rhythms show what the ERP can't.** The early theta increase at Cz and the motor beta
  ERD are invisible in an average of voltages.
- **Controls matter.** Rest trials analysed in the same way stayed at zero, which rules out
  the analysis as the source of the movement effects.

## Check

- The script runs from start to end on your machine and prints the values above
- You can find in the script where each number of the course comes from
- You can say which three settings you'd look at first to use it on another dataset

Course 5 moves from the scalp to the brain: where in the cortex the activity we measured
could come from, with independent components and dipole fitting.
