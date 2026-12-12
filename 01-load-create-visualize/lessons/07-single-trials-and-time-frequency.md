# Lesson 7 · Single trials and time-frequency

An average hides two things: how the single trials differ from each other, and any
activity that isn't perfectly time-locked. The ERP image shows the first, and a
time-frequency plot shows the second. Both work on the same epochs as Lesson 6.

⏱ about 35 minutes · previous: [Lesson 6](06-epochs-and-erps.md) · next: [Lesson 8](08-scripts-and-history.md)

---

## 1. The ERP image

**Plot → Channel ERP image**. Channel `Pz`, smoothing `10` trials, and under sorting:
event type `rt`, field `latency`. This sorts the trials by reaction time.

![ERP image sorted by reaction time](../images/c1_25_erpimage_rt.png)

Every row is one trial, coloured by voltage (red is positive, blue negative). The trials
are sorted from the fastest response at the bottom to the slowest at the top. Each row is
smoothed with its neighbours (10 trials) so the pattern is easier to see.

1. **The reaction time** of each trial, drawn as a black curve. Only the 75 epochs that
   contain a response are shown. The median reaction time is 406 ms, the range 332 to
   1082 ms.
2. **The stimulus** at time zero.
3. **The average** of the plotted trials, the same ERP as in Lesson 6.

The important thing is what the positive (red) band does. It doesn't sit at a fixed
time after the square: it moves with the black curve, later on slow trials and earlier
on fast ones. So this activity is linked to the response as much as to the stimulus. You
can't see that from the average at all, which is exactly why this plot is worth making.

```matlab
pz = find(strcmpi({EEG.chanlocs.labels}, 'Pz'));
figure;
pop_erpimage(EEG, 1, pz, [], 'Pz', 10, 1, {'rt'}, [], 'latency', ...
             'yerplabel', '\muV', 'erp', 'on', 'cbar', 'on', ...
             'topo', {pz EEG.chanlocs EEG.chaninfo});
```

The arguments in order: data type (1 = channels), channel, projection (empty), title,
smoothing, decimation, the event type to sort by, sorting window (empty = whole epoch),
and the event field to sort on.

## 2. Time-frequency: ERSP and ITC

**Plot → Time-frequency transforms → Channel time-frequency**. Channel `Pz`, wavelet
cycles `3 0.8`, and in the options: baseline `-500 0`, frequencies `3 50`, phase plot off.

![Time-frequency at Pz](../images/c1_26_timef.png)

EEGLAB splits each trial into frequencies with short wavelets and plots two things:

1. **ERSP** (event-related spectral perturbation): the change in power at each frequency
   and time, in dB, relative to the 500 ms before the stimulus. Red means more power than
   in the baseline, blue means less. The curve on the left is the baseline spectrum; the
   curves underneath show the largest and smallest change at each moment.
2. **ITC** (inter-trial coherence): how similar the **phase** is across trials, from 0
   (random) to 1 (identical in every trial). Below it is the ERP.
3. **The stimulus** at time zero.

How I read this one: below about 8 Hz there is a strong power increase from about 250 to
550 ms, and the ITC is high in the same place. Power that is also phase-locked across
trials is mostly the ERP itself, seen in the frequency domain. Around 12 to 16 Hz there's
another increase, at about 300 to 600 ms and again around 1000 to 1300 ms, with almost no
ITC. That part isn't phase-locked to the stimulus, so averaging the trials in Lesson 6
cancelled it out. Treat these as first impressions: it's one channel, 80 uncleaned
trials, and no statistics. Course 4 does time-frequency properly.

Two settings worth understanding:

- **Wavelet cycles `3 0.8`.** At the lowest frequency (3 Hz) the wavelet is 3 cycles
  long, about 1.1 s. The number of cycles grows with frequency, but more slowly than the
  frequency itself (that's the 0.8): EEGLAB reports 10 cycles at 50 Hz, which is only
  200 ms. So high frequencies get short windows and good timing, and low frequencies get
  long windows and sharp frequency. This is the usual compromise in EEGLAB. It computed
  24 frequencies, evenly spaced from 3 to 50 Hz.
- **The time axis is shorter than the epoch.** The epoch runs from −1000 to 1992 ms, but
  the plot only covers −441 to 1434 ms. The longest window is 1.12 s, and a window
  centred near the edge of the epoch would run off the end, so EEGLAB leaves those times
  out. If you need a long baseline or late times, cut longer epochs.

```matlab
figure;
pop_newtimef(EEG, 1, pz, [EEG.xmin EEG.xmax]*1000, [3 0.8], ...
             'topovec', pz, 'elocs', EEG.chanlocs, 'chaninfo', EEG.chaninfo, ...
             'caption', 'Pz', 'baseline', [-500 0], 'freqs', [3 50], ...
             'plotphase', 'off', 'padratio', 1);
```

## Check

- In the ERP image, the red band bends with the reaction-time curve
- In the time-frequency plot, you can point to one effect that is phase-locked (high ITC)
  and one that isn't
