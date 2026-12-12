# Course 3 · Time-domain analysis: ERPs, the CNV and the readiness potential

Course 2 ended with clean epochs. This course asks what is in them. Time-domain analysis
means following the voltage over time, locked to an event, and averaging over trials so
that what the event caused stands out from everything else. Three kinds of signal come up:
the fast **ERP** to a sound, the slow **CNV** while waiting for a target, and the slow
**readiness potential** before a movement nobody asked for at that moment.

![Three time-domain signals on one trial](figures/time-domain-signals.png)

## Lessons

| # | Lesson | What you'll do | Time |
|---|---|---|---|
| 1 | [The task, the data, and why averaging works](lessons/01-task-data-and-averaging.md) | get the data, fix positions and events, clean, the maths of averaging and baselines | 35 min |
| 2 | [The target ERP: look at it, then measure it](lessons/02-the-target-erp.md) | butterfly plot, maps, ERP image, peak, mean, fractional area latency, GFP, plus–minus average | 45 min |
| 3 | [The cue, the CNV, and high-pass filters](lessons/03-cue-and-cnv.md) | cue-only trials, the CNV, how a 0.5 Hz filter flips its sign, response-locked averages | 40 min |
| 4 | [The readiness potential and the LRP](lessons/04-readiness-potential-and-lrp.md) | 14 people tapping, restore the reference, RP, LRP, a filter simulation | 45 min |
| 5 | [The whole course as one script](lessons/05-script-and-summary.md) | run everything, check every number, what to take away | 20 min |

Every lesson follows the same pattern as Courses 1 and 2: why, where to click (numbered
screenshot), the same step in code, the formula where there is one, and a short check.

## What these data show

| Signal | Where | Result |
|---|---|---|
| auditory N1 to the target | FCz, 80–140 ms | peak −1.24 µV at 128 ms |
| P3 to the target | Pz, 250–500 ms | mean 2.25 µV, 50 % area latency 348 ms |
| CNV after the cue | Cz, 1000–1500 ms | −1.97 µV (20 cue-only trials, SE 0.95) |
| same CNV after a 0.5 Hz high-pass | Cz | +0.68 µV: the sign flips |
| late RP, tap − rest | Cz, −200 to 0 ms, 14 people | −1.88 µV, negative in 12 of 14 |
| LRP | C3/C4, −200 to 0 ms, 14 people | −1.22 µV, negative in 9 of 14 |
| early RP | Cz, −1.5 to −0.5 s | missing: the shared data were high-passed at 0.5 Hz |

## Data

Both datasets are free and open. Lesson 1 and Lesson 4 say step by step where to get them.

| Dataset | Used in | Licence | Size |
|---|---|---|---|
| Ribeiro & Castelo-Branco, OpenNeuro [ds003690](https://openneuro.org/datasets/ds003690), participant sub-AB10, simple reaction time task | Lessons 1–3 | CC0 | 2 × 68 MB |
| Wairagkar (2017), [EEG data for voluntary finger tapping](https://researchdata.reading.ac.uk/117/), 14 participants | Lesson 4 | CC BY 4.0 | 721 MB zip |

## Software

MATLAB (tested with R2023b) and EEGLAB 2026.1.0, with these plugins: firfilt, clean_rawdata,
ICLabel and dipfit (included with EEGLAB), Zapline-plus and Picard (**File → Manage EEGLAB
extensions**). Lesson 4's t-tests use `ttest` from the Statistics and Machine Learning
Toolbox.

## Code

| File | |
|---|---|
| [`code/course3_time_domain.m`](code/course3_time_domain.m) | the whole course as one script |
| [`code/c3_preprocess.m`](code/c3_preprocess.m) | the cleaning pipeline as a function |
| [`code/c3_reading2eeglab.m`](code/c3_reading2eeglab.m) | converter for the finger-tapping files |

## Folders

```
03-time-domain/
├── README.md          this page
├── lessons/           the five lessons
├── figures/           diagrams and data figures
├── images/            EEGLAB screenshots, numbered
├── code/              the script and its two functions
└── references.md      papers and datasets cited
```

[References](references.md) · previous: [Course 2 · Preprocessing](../02-preprocessing/README.md) · next: [Course 4 · Frequency and time-frequency](../04-frequency/README.md)
