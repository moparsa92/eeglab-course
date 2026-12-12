# Lesson 1 · The task, the data, and why averaging works

Time-domain analysis means looking at the EEG voltage as it changes over time, locked to
an event. Before running any analysis, you need to know two things: what happened in
each trial, and what an average can and can't tell you. This lesson covers both.

⏱ about 35 minutes · next: [Lesson 2](02-the-target-erp.md)

---

## The task

![The cued reaction time task](../figures/task-cued-rt.png)

The data come from Ribeiro & Castelo-Branco (2019), shared on OpenNeuro as
[ds003690](https://openneuro.org/datasets/ds003690) under a CC0 licence. Participants heard a
short warning tone (the **cue**, 1500 Hz). After a wait of 1.5 to 2.6 s, a second tone
(the **target**, 1700 Hz) told them to press a key as fast as they could. In 1 of 6 trials
the target never came (**cue-only** trials). The paradigm is an S1–S2 design: S1 warns,
S2 asks for a response.

This single task holds all three signals of this course:

| Signal | Time-locked to | Trials we use | Lesson |
|---|---|---|---|
| ERP to the target (N1, P2, P3) | target onset | cue-target trials | 2 |
| ERP to the cue and the CNV | cue onset | cue-only trials (and cue-target trials) | 3 |
| Activity before the key press | key press | cue-target trials | 3 |

The readiness potential needs movements with no cue at all, so Lesson 4 uses a second
dataset.

## The recording

We use one young participant, `sub-AB10` (21 years old, right-handed), and both runs of
the simple reaction time task.

| | |
|---|---|
| System | Neuroscan, 64-channel Quik-Cap |
| Channels | 61 EEG, VEOG and HEOG, ECG, 2 pupil channels |
| Sampling rate | 500 Hz |
| Recording reference | between Cz and CPz |
| Line frequency | 50 Hz (Portugal) |
| Length | 2 runs × about 8.4 minutes |

## Get the data

1. Create a folder for the data, for example `D:\eeg-courses-data\ds003690\sub-AB10\eeg`.
2. Download these files from the dataset's
   [S3 folder](https://s3.amazonaws.com/openneuro.org/ds003690/sub-AB10/eeg/) (or the
   OpenNeuro page): `sub-AB10_task-simpleRT_run-1_eeg.set` and
   `sub-AB10_task-simpleRT_run-2_eeg.set`, about 68 MB each. The events and channel
   files next to them are useful for reading but not needed: the `.set` files already
   contain the events and channel positions.

Or let MATLAB do it:

```matlab
d = 'D:\eeg-courses-data\ds003690\sub-AB10\eeg';  if ~isfolder(d), mkdir(d); end
B = 'https://s3.amazonaws.com/openneuro.org/ds003690/sub-AB10/eeg/';
for run = 1:2
    f = sprintf('sub-AB10_task-simpleRT_run-%d_eeg.set', run);
    websave(fullfile(d, f), [B f]);
end
```

## Load, name the events, merge the runs

Load each run with **File → Load existing dataset**. Two things in these files need fixing
before anything else.

### 1. Event names

The event codes are numbers. The dataset's `events.json` says what they mean:

| Code | Meaning | Name I give it |
|---|---|---|
| 1 | warning cue | `cue` |
| 2 | target (go) tone | `go` |
| 5 | key press | `press` |
| 3 | feedback tone after a too-slow response | `slow_feedback` |
| 9, 10 | start and end of the task | `task_start`, `task_end` |

You can rename them one by one in **Edit → Event values**, but with 600 events per run a
loop is the sensible way:

```matlab
for k = 1:numel(EEG.event)
    v = EEG.event(k).type;  if ischar(v), v = str2double(v); end
    switch v
        case 1,  EEG.event(k).type = 'cue';
        case 2,  EEG.event(k).type = 'go';
        case 5,  EEG.event(k).type = 'press';
        case 3,  EEG.event(k).type = 'slow_feedback';
        case 9,  EEG.event(k).type = 'task_start';
        case 10, EEG.event(k).type = 'task_end';
    end
end
```

### 2. Electrode positions

The files carry positions measured with a 3-D digitizer on this participant's head. That
is usually the best you can have, but here they are tilted and off-centre: the head
outline EEGLAB fits around them is shifted, Cz sits at a radius of 0.124 instead of near
0, and T7 falls outside the head.

![Digitized positions against standard positions](../images/c3_02b_positions_before_after.png)

This is not only cosmetic. Every scalp map is drawn from these positions, and so is the
input to ICLabel, which judges components partly by their maps. With the stored
positions ICLabel gave the blink component an "Eye" probability of only 0.41, so it was
never removed. I first tried **Opt. head center** (box 2 below), which re-centres the
sphere fit; it did not help. Replacing the positions with the standard 10-05 positions
for the same labels did: the blink component then scored 0.92.

**Edit → Channel locations**

![Channel locations dialog](../images/c3_02_lookup_dialog.png)

1. **Look up locs** matches every channel label against a template file and copies its
   position. Choose `standard_1005.elc` (the file sits in
   `plugins/dipfit/standard_BEM/elec/`).
2. **Opt. head center** fits the best sphere to the stored positions. Useful when the
   positions are only off-centre; not enough here.
3. **Nose along +X**: the template uses the same convention, so leave it.

Channels the template doesn't know keep no position. Here those are CB1 and CB2
(cerebellar sites) and the two EOG channels. EOG channels never go into scalp maps or
ICA, so that's fine; CB1 and CB2 are kept in the data but left out of any map.

```matlab
elc = fullfile(fileparts(which('eeglab')), 'plugins', 'dipfit', 'standard_BEM', 'elec', 'standard_1005.elc');
EEG = pop_chanedit(EEG, 'lookup', elc);
```

Using a template for a person whose head was measured is a trade: you lose individual
accuracy and gain a layout that tools such as ICLabel were trained on. For source
localization (Course 5) the measured positions matter much more, and there you would fix
them (re-centre and co-register them to a head model) instead of replacing them.

### 3. Merge the two runs

**Edit → Append datasets**

![Append datasets dialog](../images/c3_01_merge_dialog.png)

1. The datasets to join, in order: `1 2`.
2. Leave this unticked: neither run has ICA weights yet.

EEGLAB puts a `boundary` event where the runs meet, so no epoch is ever cut across the
join, and filters treat the two parts separately.

```matlab
EEG = pop_mergeset(ALLEEG, [1 2], 0);
```

### 4. Which cues had a target?

The file doesn't say which cues were followed by a target, so I work it out: a cue whose
next event is `go` becomes `cue_go`, any other cue becomes `cue_only`. Do this after
merging, and skip the `boundary` event that the merge adds.

```matlab
ty = {EEG.event.type};
for k = find(strcmp(ty, 'cue'))
    nxt = find(~strcmp(ty(k+1:end), 'boundary'), 1) + k;     % next event that isn't a boundary
    if ~isempty(nxt) && strcmp(ty{nxt}, 'go')
        EEG.event(k).type = 'cue_go';
    else
        EEG.event(k).type = 'cue_only';
    end
end
```

After merging, the counts are:

| Event | Count | Expected |
|---|---|---|
| `cue_go` | 100 | 2 runs × 50 |
| `cue_only` | 20 | 2 runs × 10 |
| `go` | 100 | |
| `press` | 100 | one response to every target |
| `slow_feedback` | 1 | one response was too slow |

From the event times we can also read the behaviour:

- **Foreperiod** (cue to target): 1.51 to 2.66 s, median 1.67 s.
- **Reaction time** (target to key press): median 380 ms, middle half 315 to 462 ms,
  range 196 to 702 ms.

Both numbers matter later. The shortest foreperiod (1.51 s) sets how long after the cue we
can look at the CNV before a target can arrive. The reaction times tell us where the key
press falls inside the target ERP.

## Clean the data

I clean the merged recording with the Course 2 pipeline, packed into one function,
[`c3_preprocess.m`](../code/c3_preprocess.m). Five settings differ from Course 2, and each
has a reason:

1. **High-pass at 0.05 Hz instead of 0.1 Hz** for the analysis copy. The CNV is a slow wave
   that builds over more than a second, and Lesson 3 shows what stronger filters do to it.
   The ICA copy is still filtered at 1 Hz.
2. **Bad channels are searched on an average-referenced copy.** This recording was
   referenced between Cz and CPz. Channels next to the reference record almost nothing,
   so the bad-channel test wrongly flags Cz, C2 and CPz, exactly where the CNV and P3 are
   largest. On an average-referenced copy they look normal, and the test flags only FT8.
3. **ICA uses the 61 scalp channels only**, not VEOG and HEOG. ICLabel was trained on scalp
   maps, and the EOG channels have no scalp position.
4. **ICA runs on a 125 Hz copy, with Picard.** ICA doesn't use the order of samples in
   time, so a 125 Hz copy (everything below 62.5 Hz kept) gives practically the same
   components in half the time. Picard (Ablin et al., 2018) fits the same Infomax model as
   `runica` but converges much faster. On this laptop `runica` needed 15 to 25 seconds for
   each of its several hundred steps; Picard finished in about 2 minutes. Install it from **File → Manage EEGLAB extensions** if you don't have it.
5. **ICLabel threshold 0.6 instead of 0.9.** I always check the maps, not only the number.
   Here the blink component scored 0.92, but the horizontal eye-movement component scored
   0.64, and its map is the textbook one: positive on one side of the forehead, negative
   on the other. At 0.9 it would have stayed in the data.

```matlab
P = struct('srate', 250, 'hp_analysis', 0.05, 'hp_ica', 1, 'ic_thresh', 0.6, 'srate_ica', 125);
[EEG, info] = c3_preprocess(EEG, P);
```

What it found on this recording:

| Step | Result |
|---|---|
| bad channels | FT8 (interpolated back later) |
| rank of the ICA input | 59 (61 scalp channels, minus FT8, minus 1 for the average reference) |
| components removed | 3: blink (Eye 0.92), horizontal eye movement (Eye 0.64), muscle (0.83) |
| target epochs over ±100 µV | 0 of 100 |

Before I switched to the standard positions, the same pipeline removed no eye component at
all, and 27 of the 100 target epochs failed the ±100 µV test, most likely because of blinks
after the key press (a large positivity over AF3 and AF4 from about 550 ms on). If a cleaning result looks too good or too bad, check the channel positions.

## Why averaging works

Every epoch $k$ contains the response we're after plus everything else the brain and the
equipment were doing at that moment:

$$x_k(t) = s(t) + n_k(t), \qquad k = 1, \dots, N$$

$s(t)$ is the event-related signal, assumed to be **the same in every trial**. $n_k(t)$ is
the "noise": background EEG and leftover artifact, assumed to have mean zero and to have
nothing to do with the event. The ERP is the average over epochs:

$$\bar{x}(t) = \frac{1}{N}\sum_{k=1}^{N} x_k(t) = s(t) + \frac{1}{N}\sum_{k=1}^{N} n_k(t)$$

The signal stays as it is and the noise term shrinks. If the noise has standard deviation
$\sigma$ and is independent across trials, the noise left in the average is

$$\mathrm{SD}\big[\bar{x}(t) - s(t)\big] = \frac{\sigma}{\sqrt{N}}$$

so four times as many trials halve the noise. The same quantity, estimated from the data
as $\hat\sigma(t)/\sqrt{N}$, is the standard error of the ERP at each time point.

![Single trials and the noise in the average](../figures/c3_averaging_noise.png)

**A.** Twelve single trials at Pz swing by ±10 µV and more; the P3 near 300 ms is hard to
see in any one of them. The average of all 100 trials shows it clearly. **B.** I took
random subsets of $N$ trials (200 subsets for each $N$), averaged them and measured the RMS
of the baseline, where the true signal is zero. The points follow $\sigma/\sqrt{N}$ (the
orange line, anchored at $N = 1$) closely. Near $N = 100$ they fall a little below the line:
the subsets are drawn from only 100 trials, so they overlap more and more and stop being
independent samples. At $N = 100$ there is only one possible subset.

Two of these assumptions are never quite true. The response is not identical in every
trial: if its latency jitters, the average is smeared, lower and wider than any single
trial. And the noise is not independent from one sample to the next: alpha and other
rhythms make it smooth, so the noise that is left in an average looks like slow bumps, not
fine fuzz. Both points come back when we measure components in Lesson 2.

### Baseline correction

For each epoch and channel we subtract the mean over a baseline window $B$ before the event:

$$x'_k(t) = x_k(t) - \frac{1}{|B|}\sum_{\tau \in B} x_k(\tau)$$

Subtraction and averaging can be done in either order, so correcting each epoch and then
averaging gives the same ERP as averaging first and correcting once. The baseline window
must not contain the effect you want to measure: for the target ERP, the 200 ms before the
target fall inside the CNV, which is still building. Lesson 3 returns to this.

## Check

- 100 `cue_go`, 20 `cue_only`, 100 `go` and 100 `press` events after merging
- You know the shortest foreperiod (1.51 s) and the median reaction time (380 ms)
- Standard positions are in place: Cz plots at the centre of the head
- Cleaning flags FT8 only, keeps Cz and CPz, and removes the blink and eye-movement components
- You can say why the noise in an average falls with $\sqrt{N}$, and what latency jitter does to an average
