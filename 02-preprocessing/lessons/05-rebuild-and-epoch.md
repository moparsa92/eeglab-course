# Lesson 5 · Steps 12 to 16: rebuild the channels, then cut epochs

After ICA the continuous data are clean, but they may still be missing any channels we
took out in step 6. In this lesson I put those channels back, set the reference again,
cut the data into epochs and throw out the few epochs that are still too noisy. At the
end we compare the ERP before and after the whole pipeline.

⏱ about 40 minutes · previous: [Lesson 4](04-ica.md) · next: [Lesson 6](06-save-report-and-script.md)

---

## Step 12 · Interpolate the bad channels

**Tools → Interpolate electrodes**

![Interpolation dialog](../images/c2_17_interp_dialog.png)

1. **Select from data channels.** This rebuilds channels that are still in the dataset.
   I use it below only to test how well interpolation works.
2. **Use all channels from other dataset.** This is the one you normally want. Pick the
   dataset from before step 6, which still has every channel, and EEGLAB rebuilds the
   missing channels from their neighbours. In the script I keep that full channel list
   in the variable `fulllocs`.
3. **Spherical** spline interpolation, the default and the usual choice for EEG.

The first button, "Select from removed channels", is greyed out here because step 6 found
no bad channels in this recording. So for this dataset, step 12 changes nothing. I keep it
in the pipeline anyway, because with the next subject it will matter, and the script
should handle both cases without changes.

The note at the bottom of the dialog is worth knowing: in a group study you can also
interpolate at the STUDY level, so every subject ends up with the same channels. Course 6
comes back to this.

### How good is an interpolated channel?

Since nothing was missing, I tested the method on a channel I *do* have. I asked EEGLAB to
rebuild Pz from the other channels as if it were missing, then compared that with the
real Pz:

![Recorded Pz against interpolated Pz](../images/c2_17b_interp_check.png)

The two lines follow each other closely (r = 0.93). The difference between them is
5.1 µV (RMS), against 13.3 µV for the recorded signal. That's good, but it's not a real
recording: interpolation smooths the signal, and it can't bring back anything that only
that one electrode saw. Interpolating one or two channels is fine. If you have to
interpolate a large part of the head, the recording has a bigger problem.

```matlab
% normal use: bring back the channels removed in step 6
A = pop_interp(A, fulllocs, 'spherical');

% the test above: rebuild an existing channel and compare it with the real one
pz = find(strcmp({A.chanlocs.labels}, 'Pz'));
T  = pop_interp(A, pz, 'spherical');
corr(double(A.data(pz, :))', double(T.data(pz, :))')     % 0.93
```

## Step 13 · Average reference, again

**Tools → Re-reference the data**, with the same settings as in step 7 (average, EOG1 and
EOG2 left out).

In step 7 the average was taken without the bad channels, because they weren't there. Now
that they are back, the average should include them too, so I compute it once more. On this
recording nothing was interpolated, so the data change very little, but again the script
should work the same for every subject.

```matlab
eog = find(strcmp({A.chanlocs.type}, 'EOG'));
A = pop_reref(A, [], 'exclude', eog);
isequal({A.chanlocs.labels}, {fulllocs.labels})   % 1: same 32 channels, same order
```

The last line is a quick check I always do. Every subject should end with the same
channels in the same order, or group analysis gets messy.

When you run this step, EEGLAB writes a warning: some channels used for ICA were left out
of the re-reference, so it **deletes the ICA decomposition**. That's expected. We already
used ICA in step 11, and the decomposition no longer matches the channels, so it can go.

## Step 14 · Cut epochs

**Tools → Extract epochs**

![Epoch dialog](../images/c2_18_epoch_dialog.png)

1. **Event type: `square`.** These are the 80 target stimuli we counted in step 2.
2. **Limits: −1 to 2 s** around each event. An ERP only needs about −0.2 to 1 s, but
   Course 4 computes time-frequency on these epochs, and wavelets need extra time at both
   ends. Cutting long epochs now means I don't have to cut them again later.
3. **A name that tells you what's in it**, here "square epochs (clean)".

## Step 15 · Remove the baseline

**Tools → Remove epoch baseline**

![Baseline dialog](../images/c2_19_baseline_dialog.png)

1. **−200 to 0 ms.** For each epoch and channel, EEGLAB subtracts the mean of the 200 ms
   before the stimulus. After that, the ERP shows change relative to what was going on
   just before the stimulus.

We already high-passed at 0.1 Hz, so the slow drift is mostly gone. The baseline takes care
of what's left in each single epoch.

```matlab
E = pop_epoch(A, {'square'}, [-1 2], 'newname', 'square epochs (clean)', 'epochinfo', 'yes');
E = pop_rmbase(E, [-200 0]);
```

## Step 16 · Reject the epochs that are still bad

ICA took out the eye activity, but a sudden movement or a loose electrode can still leave
a few epochs with very large values. A simple amplitude threshold finds them.

**Tools → Reject data epochs → Reject extreme values**

![Threshold dialog](../images/c2_20_threshold_dialog.png)

1. **Electrodes: `1:32`**, all channels.
2. **Minimum: −100 µV.**
3. **Maximum: 100 µV.** An epoch is marked if any channel goes outside ±100 µV at any time
   in the epoch. With 0.1 Hz filtering and baseline correction, clean EEG stays well
   inside that range.
4. **Reject marked trial(s).** Tick this box. If you leave it empty, EEGLAB only *marks*
   the epochs and keeps them in the data.

```matlab
n0 = E.trials;
E = pop_eegthresh(E, 1, 1:E.nbchan, -100, 100, E.xmin, E.xmax, 0, 1);   % last 1 = reject
fprintf('%d of %d epochs kept\n', E.trials, n0);
```

One epoch went over the limit, so 79 of the 80 were kept. In another run of the same
script I got 78, because ICA came out slightly differently (see Lesson 4). Losing 1 or
2 epochs out of 80 is a good sign. If a threshold like this removes more than about a
quarter of the epochs, go back and look at the data before you change the number.

## The result

![Dataset panel after preprocessing](../images/c2_21_clean_epochs_panel.png)

1. **79 epochs** of 384 samples each (3 s at 128 Hz). The 155 events are the 79 `square`
   events plus the other events that fall inside the epoch windows.
2. **Reference: average.**
3. **ICA weights: No.** They were removed by the re-reference in step 13, as explained
   above.

## Raw versus clean ERP

Here is the ERP at a frontal channel (FPz) and at a parietal channel (Pz), from the raw
data (grey) and from the end of the pipeline (blue):

![Raw and clean ERP at FPz and Pz](../images/c2_22_erp_raw_vs_clean.png)

At **FPz** the raw ERP has a large, broad positive wave (20.6 µV at about 360 ms). Much of
it is eye activity: FPz sits just above the eyes, where blinks and eye movements are
largest. After ICA the peak is 12.3 µV at about 280 ms.

At **Pz** the drop is even bigger, from **31.1 µV** in the raw data (1) to **9.1 µV**
after the pipeline (2). It would be easy to say that this was all artifact, but that
isn't what happened. To find out, I ran one more test: the raw data with *only* the
average reference added, and nothing else.

| Pz, largest peak between 250 and 700 ms | µV | at |
|---|---|---|
| raw | 31.1 | 430 ms |
| raw + average reference only | 9.6 | 430 ms |
| full pipeline | 9.1 | 430 ms |

Almost all of the change at Pz comes from **the reference**. The raw data were recorded
against a different reference. Changing the reference subtracts a different signal from
every channel, so amplitudes change everywhere. Cleaning removed only about 0.5 µV more at
Pz. This is why you should always report the reference with an ERP amplitude, and why you
should never compare amplitudes between studies that used different references.

The last figure shows all 32 channels of the clean ERP together, with the scalp map at the
moment where the channels differ most:

![Clean ERP butterfly plot with scalp map](../images/c2_23_timtopo_clean.png)

1. **The map at 386 ms**, where the spread between channels is largest. It is positive
   over the front and centre of the head and negative at the back. In the script, the
   same plot picks 378 ms, because ICA came out slightly differently there.
2. **Time zero**, the onset of the `square` stimulus. Before it, all channels stay close
   to zero, which is what a good baseline looks like.

```matlab
figure; pop_timtopo(E, [-200 800], NaN, 'Clean ERP');    % NaN = the time of largest spread
```

What these components mean is for Course 3. For now, the point is that the clean ERP has a
flat baseline, no eye-shaped activity at the front, and peaks that are about the same
across runs.

## Check

- 32 channels, in the same order as the raw data
- The reference is average and the EOG channels were left out of it
- Epochs from −1 to 2 s around `square`, with the baseline at −200 to 0 ms
- Most epochs are kept (here 79 of 80), and you've written the number down
- You know which part of the ERP change comes from the reference and which from cleaning
