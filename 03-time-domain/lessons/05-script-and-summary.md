# Lesson 5 · The whole course as one script, and what to take away

Everything in Lessons 1 to 4 runs from one script,
[`course3_time_domain.m`](../code/course3_time_domain.m), with two helper functions next to
it. This lesson explains how the script is organised, lists every number it should print,
and ends with the points from this course that I'd want to remember a year from now.

⏱ about 20 minutes · previous: [Lesson 4](04-readiness-potential-and-lrp.md)

---

## The files

| File | What it does |
|---|---|
| [`course3_time_domain.m`](../code/course3_time_domain.m) | the whole course: Part A (ds003690) and Part B (Reading data) |
| [`c3_preprocess.m`](../code/c3_preprocess.m) | the Course 2 cleaning pipeline as a function, with the Lesson 1 changes |
| [`c3_reading2eeglab.m`](../code/c3_reading2eeglab.m) | converts one Reading participant to an EEGLAB dataset, with FCz restored |

Set `dataroot` at the top to your data folder. The script downloads the two ds003690 runs if
they aren't there. The Reading zip is large, so download it yourself first (Lesson 4).
All settings sit in the struct `P` at the top, so you can see every choice in one place and
change it in one place.

## How it is organised

| Section | Lesson | What it does |
|---|---|---|
| A1–A3 | 1 | download, load, drop non-EEG channels, standard positions, event names, merge, label cues |
| A4 | 1 | clean with `c3_preprocess`, save, low-pass at 30 Hz |
| A5 | 2 | target epochs, N1 and P3 measures, GFP, plus–minus average, ERP plots |
| A6 | 3 | cue-only and cue-target epochs, CNV per channel, high-pass comparison |
| A7 | 3 | response-locked average |
| B1–B2 | 4 | unzip, check the tap sensor, average each person per condition |
| B3 | 4 | RP (tap − rest), contralateral vs ipsilateral, LRP, t-tests across people |
| B4 | 4 | the high-pass simulation |

On my laptop (16 GB RAM) the whole script ran in about 5 minutes; ICA is about 2 of them.

## What it should print

These are the numbers from my verification run, a fresh MATLAB session running the script
from start to end. The line marked *may vary* depends on ICA, which starts from a random
point. `c3_preprocess` fixes the random seed, and two runs on my laptop gave identical
results, but another MATLAB version or another computer can give slightly different
components, and then every Part A number moves a little.

| Tag | Value |
|---|---|
| `[ev]` | cue_go 100, cue_only 20, go 100, press 100, slow_feedback 1 |
| `[ev]` | foreperiod 1.51 to 2.66 s, median 1.67 s |
| `[rt]` | 100 responses, median 380 ms, IQR 315–462, range 196–702 ms |
| `[prep]` | bad FT8, rank 59, components 1, 2 and 7 removed: blink (Eye 0.92), eye movement (0.64), muscle (*may vary*) |
| `[tgt]` | 100 of 100 epochs kept |
| `[tgt]` | FCz N1 peak −1.24 µV at 128 ms, mean −0.85 µV |
| `[tgt]` | Pz P3 peak 3.60 µV at 312 ms, mean 2.25 µV, 50 % area latency 348 ms |
| `[tgt]` | GFP max 2.61 µV at 308 ms |
| `[cnv]` | cue_only 20 kept, cue_go 100 kept; Cz −1.97 µV (SE 0.95) |
| `[cue]` | Cz N1 −0.81 µV at 112 ms, positivity 1.30 µV at 228 ms |
| `[hp]` | Cz cue-only CNV: 0.1 Hz −1.83, 0.5 Hz +0.68, 1 Hz +0.76 µV |
| `[resp]` | 100 epochs, FCz minimum −3.84 µV at 16 ms |
| `[subj]` | 40 trials per condition, except participant 2 (35) and 6 (37) |
| `[rp]` | Cz tap − rest, −200..0 ms: −1.88 µV, t(13) = −3.75, 12 of 14 negative |
| `[lrp]` | −200..0 ms: −1.22 µV, t(13) = −2.67, 9 of 14 negative |
| `[sim]` | 0.5 Hz: −3.24 µV at the tap (true −5), +0.67 at −1 s (true −0.56) |

Part B doesn't use ICA, so its numbers are exactly reproducible.

## Using it on your own data

The script is written for these two datasets, but most of it carries over. What you have to
change:

1. **Events.** The code table in A2 and the cue labelling in A3 are specific to this task.
2. **Channels.** Check what is not EEG (ECG, pupil, EOG) and set the types. Check the
   positions by plotting them (**Plot → Channel locations → By name**) before anything else.
3. **Windows and channels for measures.** Decide them before you look at your conditions,
   from the literature or from a pilot, and write them into `P`.
4. **The high-pass.** If you care about slow waves (CNV, RP, late positivity), keep it at
   0.1 Hz or below for the analysed data.

## What to take away

- **An ERP is an estimate.** Its noise falls with $\sqrt{N}$, and the plus–minus average shows
  you how big that noise still is. A bump smaller than that is not a finding.
- **Look at maps, not one channel.** With an average reference every negativity has a
  positive counterpart somewhere. The map tells you which one is the component.
- **Prefer mean amplitude over peak.** Peaks are biased by noise and by the number of trials.
  Choose windows in advance.
- **The baseline is part of the result.** Before the target, the "baseline" holds the CNV.
- **High-pass filters change slow potentials, and can flip their sign.** Lesson 3 showed it
  on real data, Lesson 4 on someone else's preprocessed data, and the simulation shows why.
- **Check the inputs.** Electrode positions decided whether ICA cleaning worked at all. The
  tap sensor confirmed where t = 0 is. Counting trials found a participant with fewer than
  the README says.

## Check

- The script runs from start to end on your machine and prints the values above
- You can find in the script where each number of the course comes from
- You can name the three things you'd change first to use it on another dataset

Course 4 moves from the time domain to frequency and time-frequency: what the EEG does
*between* the events, and how event-related changes in rhythms differ from ERPs.
