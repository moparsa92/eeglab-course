# Lesson 3 · Importing other file formats: EDF+, BrainVision and BIDS

Your own data will almost never arrive as an EEGLAB `.set` file. In this lesson I import
three of the formats you're most likely to meet, using open data, and show the small
problems each one brings with it.

⏱ about 30 minutes · previous: [Lesson 2](02-load-a-dataset.md) · next: [Lesson 4](04-create-a-dataset.md)

---

## Which reader for which file

| Your files | Menu (File → Import data → Using EEGLAB functions and plugins) | Function | Plugin |
|---|---|---|---|
| `.edf`, `.bdf`, `.gdf` | From EDF/EDF+/GDF files (BIOSIG toolbox) | `pop_biosig` | Biosig |
| `.vhdr` + `.vmrk` + `.eeg` | From Brain Vis. Rec. .vhdr or .ahdr file | `pop_loadbv` | bva-io |
| a BIDS folder | From BIDS folder structure | `pop_importbids` | EEG-BIDS |
| a MATLAB matrix or text | From ASCII/float file or MATLAB array | `pop_importdata` | core (Lesson 4) |

## 1. EDF+ from PhysioNet

I use one run from the open **EEG Motor Movement/Imagery Dataset** on PhysioNet
(Schalk et al., 2004). Subject 1, run 4 is a motor imagery run: the person imagines
opening and closing the left or the right fist when a target appears on the screen.
Download it (2.6 MB) from:

<https://physionet.org/files/eegmmidb/1.0.0/S001/S001R04.edf>

or from MATLAB:

```matlab
websave('S001R04.edf', 'https://physionet.org/files/eegmmidb/1.0.0/S001/S001R04.edf');
```

**File → Import data → Using EEGLAB functions and plugins → From EDF/EDF+/GDF files
(BIOSIG toolbox)**, pick the file, and this dialog opens:

![BIOSIG import dialog](../images/c1_05_biosig_dialog.png)

1. **Channel list.** Empty means all channels. You can type, say, `1:64` to leave out
   extra channels such as a status channel.
2. **Data range in seconds.** Empty means the whole file. Useful for testing on a short
   piece of a long recording.
3. **Extract event from marker channel.** Some systems (BioSemi, for example) store
   triggers in a status channel. EEGLAB turns that channel into events.
4. **Import EDF+ annotations.** EDF+ files can store events as text annotations. This
   file does, so leave it ticked.

Press **Ok** and open **Plot → Channel data (scroll)**:

![EDF+ data scrolled](../images/c1_06_edf_scroll.png)

1. **Labels end in dots.** EDF stores each label in a fixed 4-character field, and this
   file pads short names with dots: `Fc5.`, `C3..`, `Iz..`. EEGLAB can't match `C3..` to a
   position, so we'll clean the names below.
2. **EDF+ annotations became events.** `T0` is rest, `T1` is the left fist and `T2` the
   right fist. A new cue comes about every 4.2 s.

![EDF+ dataset panel](../images/c1_07_edf_panel.png)

1. **64 channels**
2. **29 events**: 14 × `T0`, 8 × `T1`, 7 × `T2`
3. **160 Hz**
4. **Channel locations: No.** EDF doesn't store positions, so we have to add them.

Clean the labels and look up positions from the standard 10-05 template:

```matlab
EEG = pop_biosig('S001R04.edf');
for k = 1:EEG.nbchan
    EEG.chanlocs(k).labels = strrep(EEG.chanlocs(k).labels, '.', '');   % 'C3..' -> 'C3'
end
elc = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');
EEG = pop_chanedit(EEG, 'lookup', elc);
EEG.setname = 'PhysioNet S001R04 (EDF+)';
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0); eeglab redraw
```

The lookup ignores upper and lower case, so `Fc5` finds `FC5`. Afterwards, check that
every channel got a position:

```matlab
missing = cellfun(@isempty, {EEG.chanlocs.X});
{EEG.chanlocs(missing).labels}     % should be empty
```

## 2. BrainVision

A BrainVision recording is always **three files** with the same name: `.vhdr` (the header,
in plain text), `.vmrk` (the markers) and `.eeg` (the samples). Keep them together in one
folder and always open the `.vhdr`. If you rename one file, the header won't find the
others.

EEGLAB comes with a small test recording, `testbva.vhdr`, in `sample_data/test_data`.
**File → Import data → Using EEGLAB functions and plugins → From Brain Vis. Rec. .vhdr or
.ahdr file**:

![BrainVision dataset panel](../images/c1_07b_bv_panel.png)

1. **The new dataset is #2.** The EDF dataset is still #1. You can switch between them in
   the **Datasets** menu. It's 32 channels at 200 Hz, 10.55 s long, with 17 events, and
   the header did contain channel positions.

The thing to watch with BrainVision is the event codes. They look like `S  1`, with **two
spaces** between the `S` and the number (the field is padded to a fixed width). When you
epoch on a code later, you need to type it exactly, spaces included:

```matlab
td  = fullfile(fileparts(which('eeglab')), 'sample_data', 'test_data');
EEG = pop_loadbv(td, 'testbva.vhdr');
unique({EEG.event.type})        % 'S  1' 'S  2' 'S  3' 'S  4' 'boundary'
```

A `boundary` event marks a place where the recording was paused or a piece of data was
removed. Filters and epoching in EEGLAB know not to cross it.

## 3. BIDS

BIDS (Brain Imaging Data Structure) is a standard way of organising a whole study in
folders: one folder per participant, with the recording plus small text files that
describe the channels (`channels.tsv`), electrode positions (`electrodes.tsv`) and events
(`events.tsv`). Most open EEG data on OpenNeuro is in BIDS, so this importer is the one
you'll use most for public data.

**File → Import data → Using EEGLAB functions and plugins → From BIDS folder structure**,
then select the top folder of the dataset (here `sample_data/test_data/BIDS_test`):

![BIDS import dialog](../images/c1_08_bids_dialog.png)

1. **Use BIDS electrodes.tsv for channel locations.** Leave this on. If the dataset has no
   electrode file, EEGLAB looks the positions up from the channel names instead.
2. **Use BIDS events.tsv for events.** The menu next to it lists the columns of
   `events.tsv`, so you can choose which one becomes the event type. In this small test
   folder there is nothing to choose (`n/a`).
3. **Study output folder.** BIDS import doesn't give you one dataset. It converts every
   recording to a `.set` file, saves them in this folder, and builds a **STUDY** that
   links them. That's the starting point for group analysis in Course 6.

The other options limit the import to some tasks, sessions, runs or participants, which is
handy for large datasets. The test folder has one participant, so the STUDY holds a single
dataset with 15 channels.

If other datasets are already loaded, EEGLAB may warn that the study "was not compatible
any more with the datasets present in memory". Click **Ok**. Nothing is lost, because the
STUDY and its datasets are saved in the output folder. To avoid it, import BIDS data into
a fresh EEGLAB session.

```matlab
bids = fullfile(td, 'BIDS_test');
[STUDY, ALLEEG] = pop_importbids(bids, 'outputdir', fullfile(tempdir, 'bids_test_study'));
CURRENTSTUDY = 1; EEG = ALLEEG; CURRENTSET = 1:numel(ALLEEG); eeglab redraw
```

## Check

- EDF: `EEG.nbchan` is 64, `EEG.srate` is 160 and no label contains a dot
- BrainVision: `EEG.srate` is 200 and the event types include `S  1`
- BIDS: the output folder contains one `.set` file per recording and a `.study` file
