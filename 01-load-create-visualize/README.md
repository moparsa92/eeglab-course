# Course 1 · Load, create and visualize EEG data in EEGLAB

This is the first course in the series. It covers everything before any cleaning:
getting a recording into EEGLAB, building a dataset yourself when there's no reader for
your files, and looking at the data in every way EEGLAB offers, from scrolling the raw
signal to time-frequency plots.

![Course 1 map](figures/course1-map.png)

## Lessons

| # | Lesson | What you'll do | Time |
|---|---|---|---|
| 1 | [Starting EEGLAB and its menus](lessons/01-eeglab-and-its-menus.md) | install, start, learn what each menu is for, add two plugins | 10 min |
| 2 | [Loading a dataset and the EEG structure](lessons/02-load-a-dataset.md) | load the tutorial data, read the panel, look inside `EEG` | 20 min |
| 3 | [Importing other formats](lessons/03-import-other-formats.md) | EDF+ from PhysioNet, BrainVision, BIDS | 30 min |
| 4 | [Creating a dataset from scratch](lessons/04-create-a-dataset.md) | data matrix, events, channel locations and types, save | 30 min |
| 5 | [Looking at continuous data](lessons/05-look-at-continuous-data.md) | scroll, electrode positions, spectrum and maps, channel properties | 35 min |
| 6 | [Epochs and ERPs](lessons/06-epochs-and-erps.md) | cut epochs, ERPs on the scalp, ERP with maps, map series | 35 min |
| 7 | [Single trials and time-frequency](lessons/07-single-trials-and-time-frequency.md) | ERP image sorted by reaction time, ERSP and ITC | 35 min |
| 8 | [Turning clicks into a script](lessons/08-scripts-and-history.md) | history, cleaning up a script, the full course script | 20 min |

Every lesson follows the same pattern: why the step matters, where to click (with a
numbered screenshot), the same step in code, and a short check.

## Plots covered

| Question | Plot | Menu | Function | Lesson |
|---|---|---|---|---|
| What does the raw signal look like? | scrolling traces | Plot → Channel data (scroll) | `pop_eegplot` | 5 |
| Are the electrodes in the right place? | 2-D and 3-D montage | Plot → Channel locations | `topoplot`, `plotchans3d` | 5 |
| Which frequencies, and where on the head? | spectrum with scalp maps | Plot → Channel spectra and maps | `pop_spectopo` | 5 |
| Is this one channel OK over the session? | channel properties | Plot → Channel properties | `pop_prop` | 5 |
| Where is the response on the scalp? | ERPs in a scalp layout | Plot → Channel ERPs → In scalp/rect. array | `pop_plottopo` | 6 |
| When is it strongest, and what's the map? | butterfly plot with maps | Plot → Channel ERPs → With scalp maps | `pop_timtopo` | 6 |
| How does the map change over time? | map series | Plot → ERP map series → In 2-D | `pop_topoplot` | 6 |
| Do single trials differ? | ERP image | Plot → Channel ERP image | `pop_erpimage` | 7 |
| Which rhythms change, and are they phase-locked? | ERSP and ITC | Plot → Time-frequency transforms → Channel time-frequency | `pop_newtimef` | 7 |

## Data

All of it is open:

- `eeglab_data.set`, the EEGLAB tutorial dataset (comes with EEGLAB, `sample_data` folder)
- `S001R04.edf` from the [EEG Motor Movement/Imagery Dataset](https://physionet.org/content/eegmmidb/1.0.0/) on PhysioNet
- `testbva.vhdr` and the `BIDS_test` folder (come with EEGLAB, `sample_data/test_data`)

## Software

- MATLAB R2023b (R2019b or newer should work)
- EEGLAB 2026.1.0
- Plugins: Biosig and bva-io (installed in Lesson 1); EEG-BIDS and dipfit (included)

## Code

[`code/course1_load_create_visualize.m`](code/course1_load_create_visualize.m) repeats
the whole course. Run it section by section. It writes its files to `code/data/`.

## Folder contents

```
01-load-create-visualize/
├── README.md          this page
├── lessons/           the eight lessons
├── images/            annotated screenshots
├── figures/           diagrams
├── code/              the course script
└── references.md
```

Next: [Course 2 · Preprocessing](../02-preprocessing/README.md)
