# Course 4 · Frequency and time-frequency: spectra, ERSP, ITC and motor rhythms

Course 3 followed the voltage over time and averaged it. Much of what the brain does
around an event doesn't survive that average: rhythms that speed up, slow down, grow or
shrink at a different phase in every trial. This course looks at the EEG as a sum of
rhythms. First the spectrum of a whole recording, then how power and phase at each
frequency change around an event, then which of those changes the ERP can and cannot see,
and finally the mu and beta rhythms of the motor cortex before and after a movement, in
14 people.

![From trials to ERSP and ITC](figures/c4_pipeline.png)

## Lessons

| # | Lesson | What you'll do | Time |
|---|---|---|---|
| 1 | [Power spectra: what rhythms are in the recording](lessons/01-power-spectra.md) | DFT, PSD, Welch, windows, dB, the 1/f background, spectra and maps in EEGLAB, a muscle channel | 40 min |
| 2 | [Time-frequency: wavelets, ERSP and ITC](lessons/02-time-frequency-ersp-itc.md) | Morlet wavelets and the time-frequency trade-off, ERSP with a baseline, ITC and its chance level | 50 min |
| 3 | [Evoked and induced activity](lessons/03-evoked-and-induced.md) | a simulation, total = evoked + induced, and when that split misleads | 30 min |
| 4 | [Mu and beta before and after a movement: ERD and ERS](lessons/04-mu-beta-erd-ers.md) | ERD % in 14 people, tests across people, rest trials as a control, the choice of reference | 45 min |
| 5 | [The whole course as one script](lessons/05-script-and-summary.md) | run everything, check every number, what to take away | 20 min |

Every lesson follows the same pattern as the earlier courses: why, where to click
(numbered screenshot), the same step in code, the formula where there is one, and a short
check.

## What these data show

| Measure | Where | Result |
|---|---|---|
| alpha peak | Oz, whole recording | 10 Hz, 7.2 dB, strongest over the back of the head |
| 1/f slope | Pz, 2–40 Hz | −1.68 on log-log axes |
| muscle | AF4 | 25–45 Hz power 12.5 dB above the median channel |
| theta increase after the target | Cz, 4–7 Hz, 100–300 ms | +1.45 dB, almost all induced (ITC at chance) |
| phase locking | Cz, 6 Hz, about 400 ms | ITC 0.27 (threshold 0.21) |
| alpha decrease after the target | C4, 8–12 Hz, 300–600 ms | −4.06 dB, against −1.28 dB at C3 |
| mu ERD before a tap | C3, −1.5 to −0.5 s, 14 people | −15 %, 11 of 14 negative |
| beta ERD around a tap | C3 and C4, −0.5 to +0.5 s | −20 to −25 %, 12 or 13 of 14 negative |
| beta rebound | C3 after right taps, 1–2.5 s | +20 %, p = 0.04 uncorrected |

## Data

The same two open datasets as Course 3. Course 3 [Lesson 1](../03-time-domain/lessons/01-task-data-and-averaging.md)
and [Lesson 4](../03-time-domain/lessons/04-readiness-potential-and-lrp.md) say step by step
where to get them.

| Dataset | Used in | Licence | Size |
|---|---|---|---|
| Ribeiro & Castelo-Branco, OpenNeuro [ds003690](https://openneuro.org/datasets/ds003690), participant sub-AB10, simple reaction time task | Lessons 1–3 | CC0 | 2 × 68 MB |
| Wairagkar (2017), [EEG data for voluntary finger tapping](https://researchdata.reading.ac.uk/117/), 14 participants | Lesson 4 | CC BY 4.0 | 721 MB zip |

## Software

MATLAB (tested with R2023b) and EEGLAB 2026.1.0. `pwelch` needs the Signal Processing
Toolbox and `ttest` the Statistics and Machine Learning Toolbox. If you haven't run Course 3,
the script also needs the Picard and Zapline-plus plugins (**File → Manage EEGLAB
extensions**) to clean the data the first time.

## Code

| File | |
|---|---|
| [`code/course4_frequency.m`](code/course4_frequency.m) | the whole course as one script |
| [`code/c3_preprocess.m`](code/c3_preprocess.m) | the Course 3 cleaning pipeline, used only if the cleaned file is missing |
| [`code/c3_reading2eeglab.m`](code/c3_reading2eeglab.m) | converter for the finger-tapping files |

## Folders

```
04-frequency/
├── README.md          this page
├── lessons/           the five lessons
├── figures/           diagrams and data figures
├── images/            EEGLAB screenshots, numbered
├── code/              the script and its two functions
└── references.md      papers and datasets cited
```

[References](references.md) · previous: [Course 3 · Time domain](../03-time-domain/README.md) · next: [Course 5 · Source localization](../05-source/README.md)
