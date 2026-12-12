# Lesson 1 · Many participants, one pipeline, and a quality check

Courses 3 to 5 followed one person, sub-AB10, very closely. One person can show you how
a method works, but not whether a result holds for people in general. For that you need
a group, and with a group come two new jobs. Every recording has to go through exactly
the same steps, and before any group test you have to look at each person's data and
decide, for reasons you can write down, whose data you trust.

This lesson cleans 24 people, 12 young and 12 older adults, and builds the quality table
that the rest of the course depends on. It also finds a problem that a fixed ICLabel
threshold misses.

⏱ about 45 minutes, plus about 4 hours of computer time the first time · next: [Lesson 2](02-study-and-design.md)

---

## Step 1 · The question and the people

The dataset is the one from Courses 3 to 5: Ribeiro & Castelo-Branco, OpenNeuro
[ds003690](https://openneuro.org/datasets/ds003690), CC0. It has 36 young and 39 older
adults doing an auditory cued simple reaction time task: a 1500 Hz cue tone, then 1.5 to
2.7 s later a 1700 Hz go tone, and a button press as fast as possible. Each person has
two runs of about 8 minutes, 120 cues and 100 go tones in total (20 cues are not
followed by a go tone).

The question for this course is simple: **do older adults respond to the go tone with a
different brain response than young adults?** The ERP from Course 3 (the P3 over the
back of the head), the alpha rhythm from Course 4 and the power drop after the target
are the measures we compare.

I took the first 12 participants of each group in ID order (the list is in the script).
That keeps the download at about 3.3 GB and the cleaning at a few hours:

| Group | n | Age, mean (range) | Women | Right-handed |
|---|---|---|---|---|
| Young | 12 | 22.1 (19–27) | 11 | 9 |
| Older | 12 | 60.2 (52–70) | 11 | 12 |

Two things to keep in mind from this table. Twelve per group is small: Lesson 3 shows
what that means for the differences we can detect. And "older" here means 52 to 70,
not very old.

## Step 2 · Get the data

Each participant has two files,
`sub-ABxx/eeg/sub-ABxx_task-simpleRT_run-1_eeg.set` and `..._run-2_eeg.set`, about 68 MB
each. In this dataset the signal is stored inside the `.set` file, so there is no `.fdt`
to download.

1. Open [openneuro.org/datasets/ds003690](https://openneuro.org/datasets/ds003690). The
   **Download** button offers the whole dataset (all 75 people and both tasks, much
   more than we need) through the browser, the OpenNeuro command line tool or DataLad.
2. For only our 24 people, the files are also on OpenNeuro's public Amazon S3 bucket,
   one URL per file:
   `https://s3.amazonaws.com/openneuro.org/ds003690/sub-AB4/eeg/sub-AB4_task-simpleRT_run-1_eeg.set`
3. You don't have to do either by hand: `c6_prepare.m` downloads each file with
   `websave` the first time it needs it, into `D:\eeg-courses-data\ds003690\sub-ABxx\eeg\`
   (change `dataroot` at the top of the script to use another folder).

Also download `participants.tsv` from the dataset page: it holds age, sex, group and
handedness, which is where the table above comes from.

## Step 3 · The same pipeline for every person

Nothing in the cleaning is new. [`c6_prepare.m`](../code/c6_prepare.m) does what Course 3
did for sub-AB10, for one participant:

1. load both runs, drop the ECG and pupil channels, mark VEO and HEO as EOG;
2. look up template positions (`standard_1005.elc`) for the 61 scalp channels;
3. name the event codes (1 cue, 2 go, 5 press, ...) and merge the two runs;
4. run [`c3_preprocess.m`](../code/c3_preprocess.m), the Course 2 pipeline: resample to
   250 Hz, a 0.05 Hz high-pass for the data we keep and a 1 Hz copy for ICA,
   Zapline-plus, bad channels, average reference, Picard ICA, ICLabel, removal of
   components with an Eye or Muscle probability of at least 0.6, interpolation of the bad
   channels, average reference again.

```matlab
P.clean = struct('srate', 250, 'hp_analysis', 0.05, 'hp_ica', 1, 'srate_ica', 125, 'ic_thresh', 0.6);
for s = 1:numel(subs)
    f = [subs{s} '_task-simpleRT_clean.set'];
    if isfile(fullfile(cd6, f)), continue; end          % already done: skip
    [A, info] = c6_prepare(subs{s}, rawdir, P.clean);
    pop_saveset(A, 'filename', f, 'filepath', cd6);
end
```

The point of the loop is that the settings live in one struct, `P.clean`, and no person
gets a hand-tuned exception. On my laptop each person took 2 to 22 minutes including the
download, about 4 hours for all 24. Because finished people are skipped, you can stop
the loop and start it again.

> **A note on Fp1 and Fp2.** The cap has no Fp1, Fpz or Fp2 channels. The dataset
> README explains why: the participants' heads rested on a forehead rest, the pressure
> made those three electrodes unusable, and the authors removed them. So the electrodes
> closest to the eyes in these data are **AF3 and AF4**. That matters in Step 6.

## Step 4 · Epochs, the same way for everyone

Each clean dataset is cut into epochs around the cue and the go tone, from −1 to 1.5 s,
with a −200 to 0 ms baseline. Epochs where any scalp channel goes beyond ±150 µV are
dropped. The EOG channels are removed after that, because the STUDY should only contain
scalp channels.

```matlab
E = pop_epoch(A, {'cue', 'go'}, [-1 1.5]);
E = pop_rmbase(E, [-200 0]);
eegi = find(strcmp({E.chanlocs.type}, 'EEG'));
E = pop_eegthresh(E, 1, eegi, -150, 150, E.xmin, E.xmax, 0, 1);   % last 1: reject now
E = pop_select(E, 'channel', eegi);
E.subject = subs{s};  E.group = grp{s};      % the STUDY reads these two fields
pop_saveset(E, 'filename', [subs{s} '_epochs.set'], 'filepath', ep);
```

Why 1.5 s after the event? The shortest cue-to-go interval is 1.51 s (Course 3, Lesson 1),
so a cue epoch never contains the next go tone. The 1 s before the go tone is the late
foreperiod: the person is waiting for the tone. Keep that in mind for the time-frequency
baseline in Lesson 4.

The `subject` and `group` fields are what turns a folder of files into a group design.
Lesson 2 builds on them.

The reaction time of each go trial is the time to the first press within 1.5 s; each
person gets the median of their trials:

$$\mathrm{RT}_i = \operatorname{median}_k \left( t^{\text{press}}_{ik} - t^{\text{go}}_{ik} \right)$$

| | Young | Older |
|---|---|---|
| median of the 12 RTs (IQR) | 346 ms (307–378) | 321 ms (290–359) |

The older group is **not** slower (Welch t(20.6) = 0.53, p = 0.60). That is worth
knowing before we compare their brain responses: any difference we find is not simply
because one group pressed later.

## Step 5 · The quality table

Before any group test, I put every person's numbers in one figure:

![Quality overview of 24 participants](../figures/c6_qc_overview.png)

Read it row by row, then column by column:

- **A, bad channels.** Most people lose 0 to 2 channels. Six lose 6 to 10 (AB25, AB26,
  AB28, AB19, AB22, AB32), mostly over the temples (FT7, FT8, T7, T8,
  M1, M2), where muscle and poor contact are common. They are interpolated, so every
  dataset ends with the same 61 channels, but the data rank goes down: 50 to 60 instead
  of 61, and ICA can only find that many components.
- **B, components removed.** Typically 1 to 3. AB14 is the outlier with 16, almost all
  muscle; AB14 also kept the fewest epochs (C). Five people had no component removed at
  all, which is not normal for 17 minutes of EEG with blinks. Hold that thought.
- **C, go epochs kept.** Most keep 98 to 100 of 100. AB14 (62), AB17 (59) and AB23 (72)
  lose many to the ±150 µV rule. On average Young kept 99.2 and Older 90.0 go epochs.
  Fewer epochs mean a noisier average for that person, which is one reason group
  comparisons should weigh people, not trials (Lesson 2).
- **D, blinks left after ICA.** This column needs its own step.

## Step 6 · Blinks that ICA left in

A blink is a large positive deflection at the front of the head, usually 100 µV or more
at Fp1/Fp2 and still several tens of µV at AF3/AF4. After good ICA cleaning, the
frontal channels should rarely go far beyond 50 µV in a −200 to 800 ms window. So for
each person I counted the share of epochs where AF3 or AF4 passed 75 µV:

$$\text{blink share}_i = \frac{100}{N_i}\sum_{k=1}^{N_i} \mathbb{1}\left[\max_{c\,\in\{\mathrm{AF3},\mathrm{AF4}\}}\ \max_{-200 \le t \le 800\,\mathrm{ms}} |x_{ick}(t)| > 75\,\mu\mathrm{V}\right]$$

```matlab
fp = ismember({E.chanlocs.labels}, {'AF3', 'AF4'});  w = E.times >= -200 & E.times <= 800;
mx = reshape(max(max(abs(E.data(fp, w, :)), [], 1), [], 2), [], 1);   % one value per epoch
blink = 100 * mean(mx > 75);
```

Twenty people are at 0 to 2 %. Four are not:

| Participant | Group | Epochs above 75 µV | Highest ICLabel Eye probability | Components removed |
|---|---|---|---|---|
| AB15 | Young | 24.3 % | 0.52 | 1 (muscle) |
| AB7 | Older | 15.5 % | 0.23 | 0 |
| AB23 | Older | 14.9 % | 0.26 | 0 |
| AB28 | Young | 7.8 % | 0.29 | 0 |

The last two columns explain it. In AB15 ICLabel gave the blink component an Eye
probability of 0.52, just under our 0.6 rule, so it stayed in. In the other three no
component looked like an eye component to ICLabel at all, so the blinks are spread over
several components or mixed with brain activity. A single fixed threshold is a good
default, and it is what makes the pipeline the same for everyone, but it fails quietly.
This table is how you notice.

What can you do with such people? There are three honest options:

1. **Fix the cleaning** for them: look at their components, remove the blink component
   by hand, and say so in the methods.
2. **Exclude** them, with the rule written down (here: more than 5 % of epochs above
   75 µV at AF3/AF4).
3. **Keep** them and check that the conclusions don't depend on them.

Whatever you choose, choose it **before** you look at the group result. If you look at
the group difference first and then decide who to drop, you can make almost any result
appear (Luck & Gaspelin, 2017). In this course I keep all 24 as the main analysis,
because that is what the pre-set pipeline produced, and I report every key test a second
time without the four flagged people. Lesson 3 shows that this second analysis changes
the picture in an instructive way.

## Check yourself

1. Why does the loop skip people whose clean file already exists, and why is that safe
   here but would be dangerous if you changed `P.clean` between runs?
2. AB26 lost 10 channels and still has 61 channels after cleaning. How many independent
   components could ICA find in AB26, and why?
3. An older participant has 59 good go epochs and a young one 100. Both give one ERP to
   the group test. What differs between those two ERPs?
4. Why does an AF3/AF4 threshold of 75 µV catch blinks, and what else could make a
   frontal channel pass it?

<details><summary>Answers</summary>

1. Every person must go through the same steps. Skipping is safe while the settings are
   unchanged. If you change `P.clean`, the old files were made with other settings, so
   delete them and run everyone again.
2. At most 50: the rank after removing 10 channels and re-referencing to the average is
   61 − 10 − 1 = 50 (the log says rank 50). Interpolation adds channels but no
   information.
3. The noise. Averaging N trials reduces the noise by $\sqrt{N}$ (Course 3), so the
   59-trial average has about $\sqrt{100/59} \approx 1.3$ times more noise. Both still
   count as one person.
4. Blinks are large (often over 100 µV at the front) and AF3/AF4 are the electrodes
   closest to the eyes here. Large slow drifts, sweat or electrode pops at AF3/AF4 could
   also pass it, so look at the epochs before you call it a blink.

</details>

---

previous: [Course 6 overview](../README.md) · next: [Lesson 2 · The STUDY and its design](02-study-and-design.md)
