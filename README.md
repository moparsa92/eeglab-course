# EEG analysis with EEGLAB

A step-by-step course series on EEG analysis in EEGLAB, from loading a file to group
statistics, built entirely on open datasets. Every lesson explains why a step is done,
shows where to click (annotated screenshots), gives the same step as MATLAB code, writes
out the formula where there is one, and ends with a check. Every number in the lessons is
reproduced by the course's script.

![Series map](00-start-here/figures/series-map.png)

| | Course | Data |
|---|---|---|
| 0 | [Start here: how the series is organised](00-start-here/README.md) | |
| 1 | [Load, create and visualize](01-load-create-visualize/README.md) | EEGLAB sample data |
| 2 | [Preprocessing](02-preprocessing/README.md) | EEGLAB sample data |
| 3 | [Time domain: ERPs, the CNV and the readiness potential](03-time-domain/README.md) | OpenNeuro ds003690; finger tapping (Wairagkar 2017) |
| 4 | [Frequency and time-frequency](04-frequency/README.md) | OpenNeuro ds003690; finger tapping (Wairagkar 2017) |
| 5 | [Source localization](05-source/README.md) | OpenNeuro ds003690 |
| 6 | [Group statistics with STUDY](06-group-study/README.md) | OpenNeuro ds003690, 24 people |
| 7 | [EEGLAB hands-on test](07-handson-test/README.md) | OpenNeuro ds003061, 13 people |

Take them in order. Course 7 has no lessons: it's a project on a new dataset with 30
questions and a separate answer key.

## What you need

- MATLAB (tested with R2023b), with the Signal Processing and the Statistics and Machine
  Learning toolboxes
- EEGLAB 2026.1.0 and the extensions named in each course (Picard, Zapline-plus, ICLabel,
  clean_rawdata, DIPFIT, Fieldtrip-lite)
- About 5 GB of disk space for the data (each course says where to download it), plus room for the files the scripts write

No data are included here. All datasets are public and released under CC0 or CC BY 4.0;
each course names its data, licence and size, and cites them.
