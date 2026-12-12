# Lesson 8 · Turning clicks into a script

Clicking is the best way to learn EEGLAB, but it's a bad way to analyse 30 participants.
The good news is that EEGLAB writes down the code for everything you click, so moving
from the menus to a script takes very little extra work.

⏱ about 20 minutes · previous: [Lesson 7](07-single-trials-and-time-frequency.md) · next course: [Course 2 · Preprocessing](../../02-preprocessing/README.md)

---

## Where the code is kept

Every time you run something from a menu, EEGLAB stores the matching command in two
places:

- **`EEG.history`** belongs to the dataset. It lists every command that changed this
  dataset, and it's saved inside the `.set` file. Open the tutorial file and you'll even
  see the paths from the computers it was originally made on.
- **`ALLCOM`** belongs to the session. It holds every command you ran since starting
  EEGLAB, across all datasets, including plots.

Type `eegh` in the command window to print the session history.

One catch: this only happens for the **menus**. When you call `pop_epoch` or any other
function yourself in a script, nothing is added to `EEG.history`. For scripted work, your
script is the record, so keep it with your data.

## Saving the history as a script

**File → History scripts** has three entries:

- **Save dataset history script**: writes `EEG.history` to a `.m` file
- **Save session history script**: writes the whole session (`ALLCOM`) to a `.m` file
- **Run script**: runs a `.m` file

The usual way I use it: do one participant by clicking, save the session history, then
clean that file up into a proper script.

## Cleaning up a history script

A saved history script works, but it's not yet a good script. These are the changes I
always make:

1. **Remove what you don't need.** Plots, things you tried and undid, and the repeated
   `eeg_checkset` lines.
2. **Replace fixed paths with variables.** A history file is full of lines like
   `'filepath','C:\Users\...\sample_data\'`. Put the folders in variables at the top so
   the script works on another computer.
3. **Put the numbers you chose at the top.** Epoch limits, baseline, frequencies. Then
   anyone can see every decision in one place, and you can change them in one place.
4. **Add checks.** A line such as `fprintf('%d epochs\n', EEG.trials)` after each step
   costs nothing and catches mistakes early.
5. **Loop over participants** once it works for one.

## The script for this course

[`code/course1_load_create_visualize.m`](../code/course1_load_create_visualize.m) runs
every step of this course, lesson by lesson, and prints the numbers used in the text. I
ran it from start to finish in EEGLAB 2026.1.0; this is what it printed:

```
[L2] 32 channels, 30504 samples, 128 Hz, 238.3 s, 154 events
[L2] square: 80, rt: 74
[L2] first event: square at sample 129.009 = 1.0001 s
[L3] EDF: 64 channels, 160 Hz, 124.99 s, 29 events (T0 x14, T1 x8, T2 x7)
[L3] EDF channels without a position after lookup: 0
[L3] BrainVision: 32 channels, 200 Hz, 10.55 s, 17 events, types: 'S  1' 'S  2' 'S  3' 'S  4' 'boundary'
[L3] BIDS: 1 datasets in the STUDY
[L4] same data: 1, events: 154, largest latency difference: 0.0067 samples, types: EEG EOG
[L5] most 10 Hz power at POz
[L6] data size [32 384 80], -1.000 to 1.992 s, 157 events
[L6] Pz peak 31.1 uV at 430 ms
[L7] 75 epochs with a response, median RT 406 ms (332 to 1082)
```

If your numbers are different, check the EEGLAB version first, then the plugin versions
(listed when EEGLAB starts).

## What's next

You can now get data into EEGLAB in any common format, build a dataset by hand, and look
at it in every way EEGLAB offers. You've also seen the problems in the raw data: blinks in
the frontal channels, slow drifts, and an average that's partly made of artifacts.
[Course 2](../../02-preprocessing/README.md) fixes those, in a fixed order, one step at a
time.
