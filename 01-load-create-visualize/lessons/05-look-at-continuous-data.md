# Lesson 5 · Looking at continuous data

Before I filter or clean anything, I look at the raw recording in four ways: the signal
itself, where the electrodes are, the power spectrum, and a close-up of single channels.
Everything we decide in Course 2 depends on what we see here.

⏱ about 35 minutes · previous: [Lesson 4](04-create-a-dataset.md) · next: [Lesson 6](06-epochs-and-erps.md)

---

Load `eeglab_data.set` again (Lesson 2), then open the **Plot** menu:

![Plot menu for continuous data](../images/c1_28_plot_menu.png)

1. **Channel locations**: where the electrodes are
2. **Channel data (scroll)**: the raw signal
3. **Channel spectra and maps**: power spectrum plus scalp maps
4. **Channel properties**: one channel in detail
5. **Time-frequency transforms**: Lesson 7

*Channel ERP image*, *Channel ERPs* and *ERP map series* are greyed out. They need trials,
and this dataset is still one long recording. They come alive in Lesson 6.

## 1. Scrolling through the signal

**Plot → Channel data (scroll)**

![Scrolling the raw data](../images/c1_15_scroll.png)

1. **Events.** Each vertical line is an event: green for `square`, red for `rt`. The
   first square is at 1.0 s, as we saw in the event list.
2. **An eye artifact.** At about 3.7 s there's a large, box-shaped jump on FPz, EOG1, F3,
   Fz, F4 and EOG2, the channels closest to the eyes. That's a blink or eye movement.
   The eye is electrically charged (front positive, back negative), so when it moves or
   the lid closes, the nearby channels see a big change. Course 2 removes this with ICA.
3. **Scale.** The bar shows how many µV one division is (80 here). Use the **+** and
   **−** buttons at the bottom to change it.
4. **Moving through time.** `<<` and `>>` jump one window, `<` and `>` move a little,
   and you can type a start time in the box.
5. **Stack / Norm.** *Stack* draws all channels on top of each other; *Norm* scales each
   channel to its own range, which helps when channels have very different sizes.

Two settings I change almost every time, from the window's **Settings** menu: **Time
range to display** (5 s by default, I often use 10) and **Number of channels to display**.

What to look for while scrolling: flat channels, channels much noisier than their
neighbours, sudden jumps, slow drifts, muscle bursts (fast, spiky activity, often at the
temporal channels) and regular 50/60 Hz hum. Write down what you find. In Course 2 we'll
check each of these with numbers.

```matlab
pop_eegplot(EEG, 1, 1, 1);     % first 1 = channel data (0 would show ICA components)
```

## 2. Where the electrodes are

**Plot → Channel locations → By name**

![Channel locations in 2-D](../images/c1_16_locs_2d.png)

This is the head seen from above, nose at the top. Check three things: the nose points
up, the left hemisphere is on the left (F3, C3 and P3 should be on the left), and every
label sits where it should. EOG1 and EOG2 fall outside the head circle, which is right:
they sit next to the eyes, below the level of the scalp electrodes.

![Channel locations in 3-D](../images/c1_17_locs_3d.png)

The 3-D view (from the channel editor's **Plot 3-D (xyz)** button) is a quick way to spot
an electrode that has been put in the wrong place by a bad locations file.

```matlab
figure; topoplot([], EEG.chanlocs, 'style', 'blank', 'electrodes', 'labelpoint', 'chaninfo', EEG.chaninfo);
figure; plotchans3d([[EEG.chanlocs.X]' [EEG.chanlocs.Y]' [EEG.chanlocs.Z]'], {EEG.chanlocs.labels});
```

## 3. Power spectrum and scalp maps

**Plot → Channel spectra and maps**

![Spectrum dialog](../images/c1_18_spectopo_dialog.png)

1. **Time range** in ms. The default is the whole recording.
2. **Frequencies for scalp maps.** One map is drawn for each frequency listed (6, 10 and
   22 Hz by default).
3. **Frequency range to plot.** The default is 2 to 25 Hz. I set it to **1 50** to also
   see the higher frequencies.

![Spectrum with scalp maps](../images/c1_19_spectopo.png)

Each coloured line is one channel. The y-axis is power in decibels, 10·log10(µV²/Hz), so
one step of 10 is a factor of ten in power.

1. **The alpha peak** at about 10 Hz. Nearly every awake adult shows one. If you can't
   find it, something is usually wrong with the recording.
2. **The 10 Hz map.** Alpha is strongest at the back of the head; the channel with the
   most 10 Hz power here is POz. That's the textbook alpha topography, which tells us the
   channel locations are right as well.

Also look at the overall shape: power falls as frequency goes up (the "1/f" shape, which
Course 4 is partly about), and a single line far above the others would point to a noisy
channel. With a sampling rate of 128 Hz, nothing above 64 Hz (half the sampling rate)
can be shown at all. We'll check for line noise properly in Course 2.

```matlab
figure;
[spec, freqs] = pop_spectopo(EEG, 1, [0 EEG.xmax*1000], 'EEG', 'percent', 100, ...
                             'freq', [6 10 22], 'freqrange', [1 50], 'electrodes', 'on');
[~, i10] = min(abs(freqs - 10));
[~, best] = max(spec(:, i10));
EEG.chanlocs(best).labels          % 'POz'
```

## 4. One channel in detail

**Plot → Channel properties**, then type the channel. I use Pz (channel 22).

![Channel properties for Pz](../images/c1_20_chan_properties.png)

1. **Where the channel is** on the head.
2. **Its spectrum**, with the alpha peak at 10 Hz.

The middle image cuts the continuous recording into 200 equal pieces (152 samples, about
1.2 s each) and stacks them as rows, first piece at the bottom. EEGLAB reuses the layout
it draws for trials, which is why the axes say "Trials" and "Time (ms)": for continuous
data the x-axis really counts samples within each piece, not milliseconds. A steady
channel looks like even texture all the way down. A channel that goes
bad halfway through the session shows up as a band of different colour, which is easy to
miss while scrolling.

```matlab
pz = find(strcmpi({EEG.chanlocs.labels}, 'Pz'));
pop_prop(EEG, 1, pz, NaN, {'freqrange', [2 50]});
```

## Check

- You found the blink at about 3.7 s and can name the channels it affects
- The alpha peak is near 10 Hz and its map is largest at the back
- Your notes list anything that looked odd, ready for Course 2
