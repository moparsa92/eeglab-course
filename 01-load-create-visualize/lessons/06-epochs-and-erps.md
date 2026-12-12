# Lesson 6 · Cutting epochs and looking at ERPs

An event-related potential (ERP) is the small voltage change that is time-locked to an
event. A single trial is too noisy to see it, so we cut the recording into short pieces
around every event of one type and average them. This lesson does the cutting and shows
the three main ways EEGLAB draws the result.

⏱ about 35 minutes · previous: [Lesson 5](05-look-at-continuous-data.md) · next: [Lesson 7](07-single-trials-and-time-frequency.md)

---

> **These epochs are not cleaned.** I epoch the raw data on purpose, so you can see what
> blinks and noise do to an average. Course 2 does this properly, with filtering, ICA and
> trial rejection first.

![Continuous and epoched data](../figures/continuous-vs-epoched.png)

## Extract epochs

**Tools → Extract epochs**

- **Time-locking event type**: `square`
- **Epoch limits**: `-1 2` (seconds, so one second before to two seconds after)
- Name the new dataset `square epochs (not cleaned)`

Then remove the baseline with **Tools → Remove epoch baseline**, range `-200 0` (ms). Baseline correction subtracts
each channel's mean over the 200 ms before the stimulus from the whole epoch, so every
trial starts from zero and slow drifts don't add up in the average. If EEGLAB opens the
baseline window by itself right after epoching, enter the same range there.

![Epoched dataset](../images/c1_21_epoched_panel.png)

1. **384 frames per epoch.** 3 s × 128 Hz = 384 samples.
2. **80 epochs**, one per `square`.
3. **−1.000 to 1.992 s.** The end isn't exactly 2 because the last sample is one sample
   (7.8 ms) short of it.

The event count went up from 154 to 157. That isn't a mistake: an epoch keeps every event
that falls inside its 3 s window. When two squares are less than 3 s apart, the second
square (and the response to it) shows up in both epochs.

```matlab
EEG = pop_epoch(EEG, {'square'}, [-1 2], 'newname', 'square epochs (not cleaned)', 'epochinfo', 'yes');
EEG = pop_rmbase(EEG, [-200 0]);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0); eeglab redraw
size(EEG.data)      % 32 384 80
```

Now the Plot menu has more to offer:

![Plot menu for epoched data](../images/c1_29_plot_menu_epochs.png)

1. **Channel ERP image** (Lesson 7)
2. **Channel ERPs**: averages, drawn per channel
3. **ERP map series**: scalp maps over time

## 1. The ERP at every electrode

**Plot → Channel ERPs → In scalp/rect. array**

![ERPs at each electrode](../images/c1_22_plottopo.png)

Every small plot is one channel's average, drawn where that electrode sits on the head.
This is the view I use to get a feel for where the response is.

1. **Pz.** A clear positive wave a few hundred ms after the square.
2. **EOG2, an eye channel.** The frontal and eye channels are dominated by large slow
   waves. That's the blinks we saw in Lesson 5, which haven't been removed yet.
3. **The scale**: ±33.4 µV and −1000 to 1992 ms for every small plot. Click any plot to
   open it on its own, full size.

```matlab
figure; pop_plottopo(EEG, 1:EEG.nbchan, 'square epochs (not cleaned)', 0, 'ydir', 1);
```

`'ydir', 1` draws positive up. Some ERP labs draw negative up; whichever you use, label it.

## 2. The ERP with scalp maps

**Plot → Channel ERPs → With scalp maps**. I asked for maps at `100 170 380` ms and a
time range of −200 to 800 ms.

![ERP with scalp maps](../images/c1_23_timtopo.png)

All 32 channel averages are drawn on top of each other (a "butterfly plot"), and each map
shows the voltage over the whole head at one moment.

1. **The map at 380 ms** shows a positive area over the centre and back of the head. Its
   timing and location fit a P300-like response to the squares (more on the P300 in
   Course 3). At Pz this wave peaks at 31 µV at 430 ms.
2. **Time zero**, when the square appeared.

The 100 and 170 ms maps catch the earlier, smaller visual responses.

```matlab
figure; pop_timtopo(EEG, [-200 800], [100 170 380], 'ERP with scalp maps at 100, 170 and 380 ms');
```

## 3. A series of maps

**Plot → ERP map series → In 2-D**, with latencies `0:100:700`.

![ERP map series](../images/c1_24_map_series.png)

One map every 100 ms, all on the same colour scale. You can follow the response as it
builds up at the back of the head around 300 to 400 ms and fades by 600 to 700 ms. Using
one colour scale for all maps matters: if every map had its own scale, a weak moment
would look just as strong as the peak.

```matlab
pop_topoplot(EEG, 1, 0:100:700, 'ERP map series', [2 4], 0, 'electrodes', 'on');
```

## Getting the numbers yourself

```matlab
pz  = find(strcmpi({EEG.chanlocs.labels}, 'Pz'));
erp = mean(EEG.data(pz, :, :), 3);            % average over trials
win = EEG.times > 250 & EEG.times < 700;
[amp, i] = max(erp(win));  t = EEG.times(win);
fprintf('Pz peak %.1f uV at %.0f ms\n', amp, t(i));     % 31.1 uV at 430 ms
```

## Check

- The panel shows 80 epochs of 384 samples
- The Pz average has a positive peak at about 430 ms
- You can explain why the frontal averages look so messy
