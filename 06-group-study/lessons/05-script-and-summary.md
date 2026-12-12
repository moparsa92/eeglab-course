# Lesson 5 · The whole course as one script, and what to take away

Everything in Lessons 1 to 4 runs from one script,
[`course6_study.m`](../code/course6_study.m). This lesson explains how it is organised,
lists every number it should print, and ends with what I'd want to remember from this
course.

⏱ about 20 minutes · previous: [Lesson 4](04-spectra-and-time-frequency.md)

---

## The files

| File | What it does |
|---|---|
| [`course6_study.m`](../code/course6_study.m) | the whole course, sections A1 to D2 |
| [`c6_prepare.m`](../code/c6_prepare.m) | one participant: download both runs if needed, events, channel types and template positions, merge, clean |
| [`c3_preprocess.m`](../code/c3_preprocess.m) | the Course 2 cleaning pipeline (same file as in Courses 3 and 4) |
| [`c6_epochtype.m`](../code/c6_epochtype.m) | the event type at time 0 of every epoch (cue or go) |
| [`c6_clustermass.m`](../code/c6_clustermass.m) | clusters and cluster masses of one t series (Lesson 3, Step 4) |

Set `dataroot` at the top to your data folder. The first run downloads 48 files (about
3.3 GB) and cleans 24 people, which took about 4 hours on my laptop; each finished
person is saved, and later runs skip them. Everything after the cleaning (epochs, STUDY,
precompute, all statistics) took **230 s**. The script installs the Picard,
Zapline-plus and Fieldtrip-lite extensions if they're missing. All settings sit in the
struct `P` at the top.

## How it is organised

| Section | Lesson | What it does |
|---|---|---|
| A1 | 1 | clean every participant with `c6_prepare`; skip those already done |
| A2 | 1 | reaction times; epochs around cue and go, baseline, ±150 µV rule; save one epoch file per person with `subject` and `group` |
| A3 | 1 | quality check: blinks left at AF3/AF4; each person's average ERP for cue and go |
| B1 | 2 | build the STUDY (`std_editset`) and the 2 × 2 design (`std_makedesign`) |
| B2 | 2 | precompute ERPs and spectra (`std_precomp`) |
| C1 | 3 | one window at Pz: Welch t, Cohen's d, 95 % CI; 50 % area latency |
| C2 | 3 | EEGLAB statistics at every time point at Pz: none, FDR, permutation + FDR; the EEGLAB figure |
| C3 | 3 | FieldTrip cluster-based permutation over 61 channels × 0–800 ms: cue, go, and go without the flagged people |
| C4 | 3 | the cluster test by hand at Fz |
| D1 | 4 | individual alpha frequency and aperiodic slope at Oz |
| D2 | 4 | ERSP per person with `newtimef`, alpha and beta at five channels, FDR and Bonferroni, with and without the flagged people |
| E | | save the results to `course6_results.mat` |

## What it should print

These are the numbers from my verification run: the course script run from start to
end in a fresh MATLAB session, with the 24 clean datasets already on disk. Every number
in Lessons 1 to 4 comes from this run.

| Tag | Value |
|---|---|
| `[rt]` | Young median 346 ms (IQR 307–378), Older 321 ms (IQR 290–359); Welch t(20.6) = 0.53, p = 0.60 |
| `[qc]` | one line per person; more than 5 % of epochs with blinks left: sub-AB15 sub-AB28 sub-AB7 sub-AB23 |
| `[study]` | 24 datasets, 24 subjects; design: cue/go × Young/Older |
| `[erp]` | cue Pz 300–600 ms: 1.58 vs 1.49 µV, t(21.2) = 0.20, p = 0.84, d = 0.08, CI [−0.90, 1.09] |
| `[erp]` | go Pz 250–450 ms: 2.61 vs 1.71 µV, t(17.8) = 1.33, p = 0.20, d = 0.54, CI [−0.52, 2.32] |
| `[lat]` | 408 ms (sd 44) vs 405 ms (sd 90); t(15.9) = 0.13, p = 0.90 |
| `[stat]` | no correction: cue 20 points (−108 to 312 ms), go 8 points (−84 to 304 ms); FDR and permutation + FDR: none |
| `[clust]` | neighbours: 61 channels, 6.6 each; cue, 12 + 12: no significant cluster |
| `[clust]` | go, 12 + 12: Young < Older, p = 0.0110, 931 points, 176–800 ms, −2.01 µV, 23 channels |
| `[clust]` | go, 10 + 10: Young > Older, p = 0.0115, 983 points, 360–800 ms, +1.98 µV, 18 channels; Young < Older, p = 0.0035, 1203 points, 240–800 ms, −2.24 µV, 24 channels |
| `[byhand]` | Fz go: threshold 2.074; cluster 280–604 ms, mass −263.2; null 95th percentile 84.3; p = 0.0040 |
| `[iaf]` | 10.13 Hz (sd 0.53) vs 9.95 Hz (sd 0.34); t(18.9) = 1.00, p = 0.33 |
| `[slope]` | −1.38 (sd 0.37) vs −1.26 (sd 0.26); t(19.8) = −0.88, p = 0.39 |
| `[ersp]` | all 24: 10 of 10 tests pass FDR, 3 pass Bonferroni; strongest Pz alpha −1.24 vs −3.47 dB, t(21.7) = 4.04, p = 0.0006 |
| `[ersp]` | without the flagged: 10 of 10 pass FDR, 2 pass Bonferroni; Pz alpha p = 0.0006 |

The permutation results use `rng(0)` before each test, so your run should give the same
cluster p-values on the same MATLAB version. The warnings printed on the way are
expected: `std_precomp` asks whether you also want to remove the single-trial baseline
(the epochs already have one), FieldTrip warns that CB2 has no neighbour, and EEGLAB
cannot draw groups on one panel when statistics use a fixed threshold.

## What to take away

1. **One value per person.** The unit of a group analysis is the participant, not the
   trial. A STUDY precomputes one ERP or spectrum per person and condition, and every
   test has n = number of people.
2. **The same pipeline for everyone, the settings in one place.** And then a quality
   table for every person before any group test.
3. **Fixed thresholds fail quietly.** ICLabel at 0.6 left blinks in four of 24 people.
   A simple check at AF3/AF4 found them. Decide what to do about such people before you
   look at the group effect.
4. **The design decides the test.** Within-subject factors are paired, between-subject
   factors are not; EEGLAB works it out from the `subject` field.
5. **"Not significant" is not "no effect".** With 12 per group, a t-test has about 24 %
   power for d = 0.54. Report effect sizes and confidence intervals.
6. **Testing every point needs a correction.** Without one, 89 % of pure-noise
   experiments show a "significant" point; here the uncorrected test found effects
   before the stimulus.
7. **Cluster-based permutation finds where effects are spread out**, and controls the
   error over all channels and times. Its p-value is for "there is a difference", not for
   the exact onset or each channel.
8. **With an average reference, scalp differences come in pairs.** The frontal
   Older > Young and posterior Young > Older clusters describe one change in the
   topography: a more anterior late positivity in older adults.
9. **A ratio has two sides.** The older group's deeper alpha and beta drop (ERSP, dB)
   could be a larger decrease or a higher baseline. Check the baseline before you
   explain it.

This is the end of the EEGLAB courses. The
[EEGLAB hands-on test](../../07-handson-test/README.md) puts all six courses to work on
a new dataset, with questions and a full answer key.
