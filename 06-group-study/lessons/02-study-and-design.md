# Lesson 2 · The STUDY and its design

A STUDY is EEGLAB's way of handling many datasets as one experiment. It doesn't copy or
change the data. It is a list of dataset files, each labelled with who it belongs to
and which group that person is in, plus one or more **designs** that say which
comparisons you want. From the design EEGLAB knows which measures to compute for each
person and which statistical test fits each comparison.

This lesson builds the STUDY for our 24 people, defines the 2 × 2 design, and
precomputes the ERPs and spectra that Lessons 3 and 4 test.

⏱ about 40 minutes · previous: [Lesson 1](01-participants-and-quality.md) · next: [Lesson 3](03-group-erp-statistics.md)

---

![From 24 recordings to one group result](../figures/c6_study_pipeline.png)

## Step 1 · Why one value per person

Before the clicks, the one idea that every group analysis rests on. Each person $i$
gives many trials $k$. A simple model of the amplitude in a window is

$$y_{ik} = \mu_{g(i)} + b_i + e_{ik}, \qquad b_i \sim \mathcal{N}(0, \sigma_b^2), \quad e_{ik} \sim \mathcal{N}(0, \sigma_e^2)$$

with $\mu_g$ the mean of the person's group, $b_i$ how far this person is from their
group, and $e_{ik}$ the trial-to-trial noise. The question "do the groups differ?" is
about $\mu_{\text{Young}} - \mu_{\text{Older}}$, and the variation that matters for it is
$\sigma_b^2$, the differences **between people**. If you put all 2,300 go trials into one
t-test, you treat 100 trials of one person as 100 independent people and the test is far
too confident.

The standard fix (the "summary statistics" approach, as in fMRI group analysis; Holmes &
Friston, 1998) is to average within each person first:

$$\bar y_i = \mu_{g(i)} + b_i + \bar e_i, \qquad \operatorname{Var}(\bar y_i) = \sigma_b^2 + \frac{\sigma_e^2}{N_i}$$

and to test the 24 values $\bar y_i$. This is what the STUDY does: it precomputes one
ERP (or spectrum) per person and condition, and every test in EEGLAB's STUDY statistics
has n = number of people. The formula also shows the cost of few trials: a person with
$N_i = 59$ adds more noise than one with $N_i = 100$, but both count once.

## Step 2 · Create the STUDY

**File → Create study → Browse for datasets**, then fill in one line per dataset. With
our files the `subject` and `group` fields are already set (Lesson 1, Step 4), so EEGLAB
fills those columns for you.

![Create a STUDY](../images/c6_01_study_edit.png)

1. **Name and task** of the STUDY. Only labels, but they are saved with the `.study`
   file.
2. **One dataset per line**: the epoched file of one person.
3. **subject**: the key field. Datasets with the same subject name are treated as the
   same person, which is how EEGLAB knows a comparison is paired.
4. **group**: Young or Older. Any text works; the design will use it.
5. Ten lines per page; the arrows go to the other 14 datasets.
6. **Ok** builds the STUDY and loads every dataset.

The same in code, with one `'commands'` entry per dataset:

```matlab
cmd = {};
for s = 1:24
    cmd{end+1} = {'index', s, 'load', fullfile(ep, [subs{s} '_epochs.set']), ...
                  'subject', subs{s}, 'group', grp{s}};
end
[STUDY, ALLEEG] = std_editset([], [], 'name', 'ds003690 simple RT, young vs older', ...
    'task', 'simpleRT', 'filename', 'c6_study.study', 'filepath', cd6, ...
    'commands', cmd, 'updatedat', 'off', 'savedat', 'off');
```

The main EEGLAB window now describes the STUDY instead of a single dataset:

![EEGLAB main window with the STUDY](../images/c6_00_eeglab_study.png)

1. The STUDY name.
2. **24 subjects, 2 groups.** "1 condition per subject" looks wrong but isn't: cue and
   go are not separate datasets here, they are epoch types *inside* each dataset. The
   design (Step 3) picks them out by the epoch field `type`.
3. **61 channels with locations** in every dataset: the interpolation in Lesson 1 made
   all datasets have the same channels, which channel statistics need.
4. **Status: Missing ICA dec.** EEGLAB checks `EEG.icaweights` in every dataset and
   shows this when at least one of them has no ICA decomposition stored. For this course
   it doesn't matter, because we analyse channels. Clustering independent components
   across people (**Study → Build preclustering array**) would need every dataset to keep
   its decomposition, and the status would then read "Ready to precluster".

## Step 3 · The design

**Study → Select/Edit study design(s)**

![Study design](../images/c6_02_design.png)

1. **Subjects to include.** Empty means all. This is where you would leave people out
   for a sensitivity analysis (Lesson 3 does it in code).
2. **Design name.** A STUDY can hold several designs; each has its own precomputed
   files and results.
3. **Independent variables.** Variable 1 is `type` with values cue and go, read from
   the epochs. Variable 2 is `group`, Young and Older, read from the dataset labels.
4. Save the STUDY with the design.
5. **Ok**.

```matlab
STUDY = std_makedesign(STUDY, ALLEEG, 1, 'name', 'type x group', ...
    'variable1', 'type',  'values1', {'cue', 'go'},      'vartype1', 'categorical', ...
    'variable2', 'group', 'values2', {'Young', 'Older'}, 'vartype2', 'categorical');
STUDY.design(1).variable(1).pairing    % 'on':  every subject has cue and go
STUDY.design(1).variable(2).pairing    % 'off': each subject is in one group
```

You don't tell EEGLAB which variable is paired. It works it out: `type` is
**within-subject** because every person has both values, and `group` is
**between-subject** because each person has only one. That decides the test:

![Design and tests](../figures/c6_design_tests.png)

The interaction row is worth a second look. In a 2 × 2 design with one within and one
between factor, the interaction F of the mixed ANOVA is exactly $t^2$ of an unpaired,
pooled-variance t-test on each person's difference go − cue. So "does the go-minus-cue
effect depend on age?" is a two-sample test on 24 difference values.

## Step 4 · Precompute

EEGLAB computes the measures for each person once and stores them next to the
datasets (`sub-AB4_epochs.daterp`, `.datspec`, ...). Plots and statistics then read
these files.

**Study → Precompute channel measures**

![Precompute channel measures](../images/c6_03_precomp.png)

1. **Interpolate missing channels.** Needed when datasets have different channels; ours
   already have the same 61, so it changes nothing.
2. **ERPs.** One average per person per condition. I also give a baseline,
   `'rmbase', [-200 0]`, the same as the epochs.
3. **Power spectrum.** `'specmode', 'fft'` takes the FFT of each epoch,
   averages power over the epochs and converts to dB. With 2.5 s epochs the frequency
   step is $1/2.5\,\mathrm{s} = 0.4$ Hz.
4. **ERSP and ITC.** Time-frequency, as in Course 4. See the note below.
5. **Overwrite**: recompute even if files exist. Use it whenever you change a setting.
6. **Ok**.

```matlab
[STUDY, ALLEEG] = std_precomp(STUDY, ALLEEG, {}, 'savetrials', 'on', 'recompute', 'on', ...
    'erp',  'on', 'erpparams',  {'rmbase', [-200 0]}, ...
    'spec', 'on', 'specparams', {'specmode', 'fft', 'logtrials', 'off', 'freqrange', [1 40]});
```

`{}` means all channels. `'savetrials', 'on'` keeps single trials in the files as well;
in this EEGLAB version `std_precomp` refused `'off'` for that option when I tried it.
Also, despite `'freqrange', [1 40]`, the spectra read back with `std_readdata` covered
0.4 to 125 Hz in my run, so select the frequencies you need when you read or plot.

> **About ERSP in the STUDY.** The ERSP option precomputed without error, but reading
> the result back with `std_erspplot` failed in my run of EEGLAB 2026.1.0 with
> "Unrecognized field name chan1". Rather than work around it inside EEGLAB, Lesson 4
> computes the ERSP of each person with `newtimef` directly, exactly as in Course 4. That
> is also more transparent: you see every setting.

## Step 5 · Look, then read the numbers

**Study → Plot channel measures**

![Plot channel measures](../images/c6_04_chanplot.png)

1. The design to plot.
2. The channel(s). "All" means the group average over people for that channel.
3. **STATS** opens the statistics settings (Lesson 3).
4. **Plot ERPs** for the channels selected in 2.
5. One person at a time, to check individual data.

The **Params** buttons set what the plots show. For ERPs:

![ERP plotting options](../images/c6_05_erpparams.png)

1. Time range of the plot (ms).
2. A low-pass filter for plotting only; the data are not changed.
3. Put cue and go, or Young and Older, on the same axes instead of side by side.
4. With many channels: one plot per channel, or their average.

And for spectra:

![Spectrum plotting options](../images/c6_07_specparams.png)

1. Frequency range of the plot.
2. Subtract each person's mean spectrum before averaging. This removes overall power
   differences between people (skull thickness, electrode impedance) so that the shape
   of the spectrum is compared, not its height.

For statistics you want the numbers, not the plot. `std_readdata` returns one matrix per
design cell, time × people:

```matlab
[STUDY, erp, times] = std_readdata(STUDY, ALLEEG, 'channels', {'Pz'}, 'datatype', 'erp');
size(erp)          % [2 2]: rows = type (cue, go), columns = group (Young, Older)
size(erp{2, 1})    % [625 12]: 625 time points x 12 young people, go trials
```

Every test in the next two lessons starts from cells like these: one column per person.

## Check yourself

1. Why is `subject` the most important column in the STUDY, and what would happen if two
   people had the same subject name?
2. Our design has a within-subject and a between-subject factor. Which test compares cue
   and go in the older group, and how many degrees of freedom does it have?
3. Why are the cue and go conditions not separate datasets, and how does the design
   still find them?
4. The spectrum frequency step is 0.4 Hz. What would it be with epochs of −1 to 1 s?

<details><summary>Answers</summary>

1. It tells EEGLAB which datasets come from the same person, which is what makes a
   comparison paired. Two people with the same name would be treated as one person:
   their data would be pooled and the tests would be wrong.
2. A paired t-test on the 12 older people's (go − cue) values: df = 12 − 1 = 11.
3. Both are epoch types inside each person's dataset. The design variable `type` reads
   the event type at time 0 of every epoch and splits them.
4. 1 / 2 s = 0.5 Hz.

</details>

---

previous: [Lesson 1 · Many participants and a quality check](01-participants-and-quality.md) · next: [Lesson 3 · Group ERP statistics](03-group-erp-statistics.md)
