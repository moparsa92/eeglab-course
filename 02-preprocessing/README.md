# Course 2 · Preprocessing EEG data in EEGLAB

Course 1 showed what raw EEG looks like. This course cleans it, in 17 steps and in a fixed
order. The order matters as much as the steps: filtering before line-noise removal, bad
channels before the average reference, the reference before ICA, and so on. Each lesson
explains why a step sits where it does, and what goes wrong if you move it.

![The 17-step pipeline](figures/preprocessing-pipeline.png)

## Lessons

| # | Lesson | Steps | What you'll do | Time |
|---|---|---|---|---|
| 1 | [Check the raw data](lessons/01-check-the-raw-data.md) | 1–3 | look at the signal and spectrum, check events and channel types, decide on resampling | 25 min |
| 2 | [Filter and remove line noise](lessons/02-filter-and-line-noise.md) | 4–5 | high-pass at 0.1 Hz and 1 Hz (two copies), compare three line-noise methods | 35 min |
| 3 | [Bad channels and the reference](lessons/03-bad-channels-and-reference.md) | 6–7 | find bad channels with clean_rawdata, average reference, data rank | 30 min |
| 4 | [Removing artifacts with ICA](lessons/04-ica.md) | 8–11 | ICA on the 1 Hz copy, ICLabel, check components by eye, copy and remove | 45 min |
| 5 | [Rebuild the channels, cut epochs](lessons/05-rebuild-and-epoch.md) | 12–16 | interpolate, reference again, epochs, baseline, threshold; raw vs clean ERP | 40 min |
| 6 | [Save, report, script](lessons/06-save-report-and-script.md) | 17 | save the clean epochs, write a processing report, run everything as one script | 20 min |

Every lesson follows the same pattern as Course 1: why the step matters, where to click
(with a numbered screenshot), the same step in code, and a short check.

## What this recording needed

These are the results on the tutorial dataset, so you know what to expect:

| Step | Result |
|---|---|
| 5 · line noise | 60 Hz peak removed by Zapline-plus; alpha unchanged |
| 6 · bad channels | none (T8 is flagged if you skip step 5) |
| 7 · rank | 31 (32 channels, one dimension lost to the average reference) |
| 9 · ICLabel | two eye components above 90% |
| 16 · epochs | 79 of 80 kept (78 in another run) |
| check | most of the drop in the Pz amplitude comes from the reference, not the cleaning |

## Data

`eeglab_data.set`, the EEGLAB tutorial dataset (comes with EEGLAB, in the `sample_data`
folder). 32 channels including two EOG channels, 128 Hz, about 4 minutes, with `square`
stimulus events and `rt` response events.

## Software

- MATLAB R2023b (R2019b or newer should work)
- EEGLAB 2026.1.0
- Plugins: firfilt, clean_rawdata and ICLabel (included with EEGLAB); Zapline-plus
  (install it from File → Manage EEGLAB extensions; the course script installs it if it's
  missing)

## Code

[`code/course2_preprocessing.m`](code/course2_preprocessing.m) runs all 17 steps and
prints one line per step. It writes the clean epochs and `processing_report.csv` to
`code/derivatives/`. Lesson 6 shows the output you should get.

## Folder contents

```
02-preprocessing/
├── README.md          this page
├── lessons/           the six lessons
├── images/            annotated screenshots
├── figures/           the pipeline diagram
├── code/              the course script
└── references.md
```

Previous: [Course 1 · Load, create and visualize](../01-load-create-visualize/README.md) ·
Next: [Course 3 · Time domain](../03-time-domain/README.md)
