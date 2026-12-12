# Lesson 2 · Loading a dataset and reading the EEG structure

Here we load the tutorial recording and look at how EEGLAB stores it. Every later lesson,
and every course after this one, works on this same structure, so this is the lesson that
makes the rest make sense.

⏱ about 20 minutes · previous: [Lesson 1](01-eeglab-and-its-menus.md) · next: [Lesson 3](03-import-other-formats.md)

---

## The recording

`eeglab_data.set` is the dataset used in the official EEGLAB tutorial. It's 238 seconds of
32-channel EEG sampled at 128 Hz, from a visual attention task: squares are flashed on a
screen and the participant presses a button for targets. Two kinds of events are marked in
the file: `square` when a square appears (80 of them) and `rt` when the button is pressed
(74 of them).

## Where to click

**File → Load existing dataset**, then pick `eeglab_data.set` in the EEGLAB `sample_data`
folder.

![File menu](../images/c1_02_file_import_menu.png)

The File menu is worth a look while it's open, because the next two lessons use it too:

1. **File**
2. **Import data**: every way of reading a file that isn't already an EEGLAB dataset
3. **Using EEGLAB functions and plugins**: the readers we'll use
4. **From ASCII/float file or MATLAB array** (Lesson 4)
5. **From EDF/EDF+/GDF files (BIOSIG toolbox)** (Lesson 3)
6. **From BIDS folder structure** (Lesson 3)
7. **From Brain Vis. Rec. .vhdr or .ahdr file** (Lesson 3)
8. **Load existing dataset**: what we want now
9. **Manage EEGLAB extensions**: the plugin manager from Lesson 1

## What the panel tells you

![Dataset loaded](../images/c1_03_dataset_loaded.png)

1. **Channels per frame: 32.** 30 scalp channels plus two eye channels (EOG1 and EOG2).
2. **Frames per epoch: 30504.** A "frame" is one sample. The recording is continuous, so
   all 30504 samples belong to a single epoch.
3. **Events: 154.** That's the 80 squares plus the 74 responses.
4. **Sampling rate: 128 Hz.** 30504 samples ÷ 128 Hz = 238.3 s, which matches "Epoch end".
5. **Channel locations: Yes.** The file already knows where each electrode sits on the
   head, so we can draw scalp maps straight away.

"Reference: unknown" means the file doesn't name a reference electrode. We'll deal with
the reference properly in Course 2. "ICA weights: No" means no ICA has been run yet.

## Dataset info

**Edit → Dataset info** shows the same information as editable fields.

![Dataset info dialog](../images/c1_04_editset_dialog.png)

1. **Dataset name.** Give every dataset a name that says what was done to it. It shows at
   the top of the panel and in the Datasets menu.
2. **Sampling rate, points, start time, channels, reference.** These are filled in
   from the data. Don't change them here: changing the sampling rate in this box only
   relabels the data, it doesn't resample it. Real resampling is in
   **Tools → Change sampling rate** (Course 2).
3. **Subject, condition, group, session, run.** Empty for now. These matter once you
   combine many people in a STUDY (Course 6), so it's a good habit to fill them in early.

Press **Cancel**.

## The Edit menu

![Edit menu](../images/c1_27_edit_menu.png)

The rest of the Edit menu works on the other parts of the dataset:

1. **Event values**: see and change every event (used in Lesson 4)
2. **Channel locations**: the channel editor (Lesson 4)
3. **Select data**: keep or remove channels, a time range, or trials
4. **Copy current dataset**: make a copy before you try something you might want to undo

## The same thing in code

```matlab
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;              % start EEGLAB
sd  = fullfile(fileparts(which('eeglab')), 'sample_data');
EEG = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);  % add it to the list in memory
eeglab redraw                                            % refresh the main window
```

`EEG` is the dataset you're working on. `ALLEEG` holds every dataset in memory, and
`CURRENTSET` says which one is current. `eeg_store` adds `EEG` to `ALLEEG`; without it the
main window wouldn't know the dataset exists.

## Inside the EEG structure

Type `EEG` in the command window. These are the fields I use all the time:

| Field | In this dataset | What it holds |
|---|---|---|
| `EEG.data` | 32 × 30504 double | the signal, channels × samples, in µV |
| `EEG.srate` | 128 | samples per second |
| `EEG.nbchan`, `EEG.pnts`, `EEG.trials` | 32, 30504, 1 | sizes of `EEG.data` |
| `EEG.xmin`, `EEG.xmax` | 0, 238.305 | start and end time in seconds |
| `EEG.times` | 1 × 30504 | the time of each sample (ms) |
| `EEG.event` | 1 × 154 struct | `type`, `latency`, `position`, `urevent` |
| `EEG.chanlocs` | 1 × 32 struct | `labels`, `type`, `X`, `Y`, `Z`, `theta`, `radius`, ... |
| `EEG.history` | text | every command that made this dataset |

A few things in `EEG.event` that trip people up:

```matlab
EEG.event(1)
%      type: 'square'
%  position: 2
%   latency: 129.009
%   urevent: 1
```

- `latency` is in **samples**, not seconds, and EEGLAB counts the first sample as 1.
  So this square appeared at (129.009 − 1) / 128 = **1.0001 s**.
- `type` is the event code. Here it's text; in many files it's a number.
- `urevent` points back to the original event list (`EEG.urevent`). It stays correct even
  after you delete events or cut the data into epochs.

```matlab
types = {EEG.event.type};
sum(strcmp(types, 'square'))   % 80
sum(strcmp(types, 'rt'))       % 74
lat_s = ([EEG.event.latency] - 1) / EEG.srate;   % all event times in seconds
```

## Check

- `size(EEG.data)` gives `32 30504`
- `EEG.pnts / EEG.srate` gives about 238.3
- `numel(EEG.event)` gives 154
- `{EEG.chanlocs.labels}` starts with `'FPz' 'EOG1' 'F3' 'Fz' 'F4' 'EOG2'`
