# Course 6 · Group statistics with STUDY

Courses 3 to 5 followed one person. Results that matter are about people in general,
and for that you need a group, a design and statistics that respect both. This course
takes 24 people from the same open dataset, 12 young and 12 older adults, through one
pipeline, checks each of them, builds an EEGLAB STUDY with a 2 × 2 design, and asks
whether ageing changes the brain's response to a go tone. Along the way: why the person
is the unit of analysis, why testing every time point needs a correction, how
cluster-based permutation works (by hand first, then with FieldTrip), and how to read a
group difference on an average-referenced scalp.

![From 24 recordings to one group result](figures/c6_study_pipeline.png)

## Lessons

| # | Lesson | What you'll do | Time |
|---|---|---|---|
| 1 | [Many participants, one pipeline, and a quality check](lessons/01-participants-and-quality.md) | download and clean 24 people, epochs and reaction times, a quality table, blinks that ICA left in | 45 min |
| 2 | [The STUDY and its design](lessons/02-study-and-design.md) | one value per person, build the STUDY, within and between factors, precompute, read the data | 40 min |
| 3 | [Group ERP statistics](lessons/03-group-erp-statistics.md) | Welch t, effect size and CI, power, multiple comparisons, FDR, permutation, cluster-based permutation by hand and over all channels | 70 min |
| 4 | [Spectra and time-frequency in groups](lessons/04-spectra-and-time-frequency.md) | individual alpha frequency, aperiodic slope, ERSP after the go tone, what a dB difference can mean | 50 min |
| 5 | [The whole course as one script](lessons/05-script-and-summary.md) | run everything, check every number, what to take away | 20 min |

Every lesson follows the same pattern as the earlier courses: why, where to click
(numbered screenshot), the same step in code, the formula where there is one, and a short
check with answers.

## What these data show

| Measure | Result |
|---|---|
| participants | 12 young (19–27 y) and 12 older (52–70 y); 0 to 10 bad channels, 0 to 16 components removed; Young kept 99.2 and Older 90.0 of 100 go epochs on average |
| quality | ICLabel at 0.6 left blinks in 4 people (8 to 24 % of epochs above 75 µV at AF3/AF4) |
| reaction time | Older not slower: 321 vs 346 ms, p = 0.60 |
| go P3 at Pz, 250–450 ms | 2.61 vs 1.71 µV, p = 0.20, d = 0.54, 95 % CI −0.52 to 2.32 µV; latency equal (408 vs 405 ms) |
| every time point at Pz | 8 points p < 0.05 uncorrected, one before the tone; none after FDR or permutation |
| cluster permutation, go | all 24: Older > Young over frontal and central channels, 176–800 ms, p = 0.011; without the 4: also Young > Older over parietal and occipital channels, 360–800 ms, p = 0.012 |
| reading of the clusters | one topographic change: a more anterior late positivity in the older group |
| alpha frequency, slope | IAF 10.13 vs 9.95 Hz (p = 0.33); aperiodic slope −1.38 vs −1.26 (p = 0.39) |
| ERSP 300–600 ms | larger alpha and beta drop in the older group at all five channels (all 10 tests pass FDR; Pz alpha −1.24 vs −3.47 dB, p = 0.0006) |

## Data

The same open dataset as Courses 3 to 5: Ribeiro & Castelo-Branco, OpenNeuro
[ds003690](https://openneuro.org/datasets/ds003690), simple reaction time task, licence
CC0. This course uses the first 12 young and the first 12 older participants by ID, two
runs each, 48 files of about 68 MB (3.3 GB). [Lesson 1](lessons/01-participants-and-quality.md)
says step by step where to get them; the course script also downloads them.

## Software

MATLAB (tested with R2023b) and EEGLAB 2026.1.0 with the Picard, Zapline-plus, ICLabel
and **Fieldtrip-lite** extensions (**File → Manage EEGLAB extensions**; the script
installs what is missing). `ttest2` and `tinv` need the Statistics and Machine Learning
Toolbox.

## Code

| File | |
|---|---|
| [`code/course6_study.m`](code/course6_study.m) | the whole course as one script |
| [`code/c6_prepare.m`](code/c6_prepare.m) | download and clean one participant |
| [`code/c3_preprocess.m`](code/c3_preprocess.m) | the Course 2 cleaning pipeline |
| [`code/c6_epochtype.m`](code/c6_epochtype.m) | the event type at time 0 of each epoch |
| [`code/c6_clustermass.m`](code/c6_clustermass.m) | clusters of one t series, for the by-hand test |

## Folders

```
06-group-study/
├── README.md          this page
├── lessons/           the five lessons
├── figures/           diagrams and data figures
├── images/            EEGLAB screenshots, numbered
├── code/              the script and its functions
└── references.md      papers and datasets cited
```

[References](references.md) · previous: [Course 5 · Source localization](../05-source/README.md) · next: [EEGLAB hands-on test](../07-handson-test/README.md)
