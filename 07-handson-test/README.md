# EEGLAB hands-on test

This is the last part of the series, and it's different from the courses. There are no
lessons here. Instead you get a new dataset you haven't seen, a set of tasks, and 30
questions, and you do the whole analysis yourself: loading, cleaning, ERPs, spectra,
time-frequency, components and sources, and group statistics. Everything you need was
covered in Courses 1 to 6. The answers are in a separate key, and one script reproduces
every number in it, so you can check yourself honestly.

I chose a dataset that is close enough to the courses that every method carries over,
but different enough that you have to think: a different EEG system, a different task,
eyes closed instead of open, three stimulus types instead of two, and a within-subject
design instead of two groups.

![The six parts of the test](figures/ht_parts.png)

## The project

**Question:** does the brain respond differently to a rare tone you have to detect, a
rare noise you can ignore, and a frequent tone? And are those responses the same
component, or two different ones?

This is the classic three-stimulus auditory oddball. A frequent *standard* tone
(500 Hz, 70 %) alternates with a rare *oddball* tone (1000 Hz, 15 %) that the participant
answers with a button press, and a rare *noise* burst (white noise, 15 %) that needs no
response. The expected result has a long history: the rare target gives a parietal P3b,
the rare unexpected noise gives an earlier and more fronto-central P3a (Squires, Squires
& Hillyard 1975; Polich 2007). Your job is to find out whether these data show that, and
how sure you can be.

![The task and the shapes we expect](figures/ht_paradigm.png)

## The data

Delorme, A. (2020). *EEG data from an auditory oddball task.* OpenNeuro
[ds003061](https://openneuro.org/datasets/ds003061), licence CC0. Recorded in Rishikesh,
India (mains at 50 Hz), at 1024 Hz and resampled to 256 Hz before release.

| | |
|---|---|
| participants | 13 adults, 24 to 58 years; 7 F, 6 M |
| system | Biosemi ActiveTwo, 64 scalp channels plus 8 external and 7 physiological channels (79 in the file), 256 Hz |
| recording | three runs of about 13 minutes; **this test uses run 1 only** |
| task | 750 stimuli per run, one per second with a 25 ms jitter, each 60 ms long; eyes closed, lights off; key press to the 1000 Hz tone |
| events | `standard`, `oddball_with_reponse`, `oddball` (a miss), `noise`, `noise_with_reponse` (a false alarm), `response`, `ignore` |
| extra | `participants.tsv` gives sex, age, and whether the air conditioning was on in the room |

Note the spelling `reponse` in the event names. It's how the dataset writes it, so your
code has to use it too.

### Download, step by step

You need run 1 of each person: 13 files of about 63 MB, about 0.8 GB in all.

1. Go to <https://openneuro.org/datasets/ds003061>. The **Download** button offers the
   whole dataset (all three runs of everyone, through the OpenNeuro tool, DataLad or S3).
   You only need one run per person, so it's easier to get single files.
2. On the dataset page open **sub-001 → eeg** in the file tree and click the download icon
   next to `sub-001_task-P300_run-1_eeg.set`. Do the same for sub-002 to sub-013. Also get
   `participants.tsv` from the top level.
3. Or use the direct link, which works in a browser, with `websave` in MATLAB, or with
   `curl`:
   ```
   https://s3.amazonaws.com/openneuro.org/ds003061/sub-001/eeg/sub-001_task-P300_run-1_eeg.set
   https://s3.amazonaws.com/openneuro.org/ds003061/participants.tsv
   ```
   Change `sub-001` (twice) for the other people.
4. Keep the BIDS layout on your disk:
   ```
   ds003061/
   ├── participants.tsv
   ├── sub-001/eeg/sub-001_task-P300_run-1_eeg.set
   ├── sub-002/eeg/sub-002_task-P300_run-1_eeg.set
   └── ...
   ```
   The `.set` files hold the data, the events and the channel information in one file, so
   you don't need the `.tsv` and `.json` files next to them for this test.

The solution script downloads anything that is missing, so you can also let it do this.

## How to do the test

1. Read [questions.md](questions.md) once to the end, so you know where you are going.
2. Work through Parts 1 to 6 in order. Use the EEGLAB menus, a script, or both. Each
   part says which course it builds on, so go back to that course when you're stuck.
3. Write your answers down, with numbers, before you look at the key.
4. Then open [answers/answer-key.md](answers/answer-key.md). Where your numbers differ,
   find out why: a different setting is fine if you chose it on purpose; a different
   event, channel or window usually isn't.

Plan on about 6 to 8 hours, most of it thinking rather than waiting. The cleaning of 13
people takes about 30 to 60 minutes of computer time.

**One technical note for Part 5.** The cleaning pipeline ends with an average reference
over all 64 channels, including the ones it interpolated. ICA never saw those channels,
so EEGLAB removes the ICA fields at that step (it says so in the command window). The copy
of `c3_preprocess.m` in this folder keeps the decomposition in `EEG.etc.ica_full`, and
Part H of the solution script shows how to put it back on the channels it was learned
from. If you clean the data your own way, keep your ICA before the last re-reference.

## Software

MATLAB (tested with R2023b) and EEGLAB 2026.1.0 with the Picard, Zapline-plus, ICLabel,
DIPFIT and Fieldtrip-lite extensions. `pwelch` needs the Signal Processing Toolbox;
`ttest` and `ttest2` need the Statistics and Machine Learning Toolbox.

## Code

| File | |
|---|---|
| [`code/ht_solution.m`](code/ht_solution.m) | the answer key as one script: prints every number, tagged by part |
| [`code/ht_prepare.m`](code/ht_prepare.m) | download, import and clean one participant |
| [`code/c3_preprocess.m`](code/c3_preprocess.m) | the Course 2 cleaning pipeline (this copy also keeps the ICA) |
| [`code/c5_dipole_area.m`](code/c5_dipole_area.m) | the nearest brain area of a dipole, from Course 5 |

Try the test before you run the solution. Reading the script first gives the answers away.

## Folders

```
07-handson-test/
├── README.md          this page
├── questions.md       the tasks and the 30 questions
├── answers/           the answer key and the output of the solution script
├── figures/           diagrams and result figures
└── code/              the solution script and its functions
```

## References

- Delorme, A. (2020). EEG data from an auditory oddball task. OpenNeuro ds003061.
  doi:10.18112/openneuro.ds003061.v1.1.2
- Polich, J. (2007). Updating P300: an integrative theory of P3a and P3b. *Clinical
  Neurophysiology*, 118(10), 2128–2148.
- Squires, N. K., Squires, K. C., & Hillyard, S. A. (1975). Two varieties of long-latency
  positive waves evoked by unpredictable auditory stimuli in man. *Electroencephalography
  and Clinical Neurophysiology*, 38(4), 387–401.
- Every method reference is in the reference list of the course that teaches it.

previous: [Course 6 · Group statistics with STUDY](../06-group-study/README.md) · [Start here](../00-start-here/README.md)
