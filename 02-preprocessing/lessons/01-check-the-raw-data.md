# Lesson 1 · Steps 1 to 3: check the raw data

Cleaning starts with looking. Before any filter touches the data, I want to know what's
wrong with it, so that every later step has a reason. These three steps change nothing in
the data (step 3 only if you need it), but they decide what the other fourteen do.

⏱ about 25 minutes · next: [Lesson 2](02-filter-and-line-noise.md)

---

![The pipeline](../figures/preprocessing-pipeline.png)

All the cleaning tools live in the **Tools** menu. This is where each step of the
pipeline is:

![Tools menu with the step numbers](../images/c2_00_tools_menu.png)

Step 10 has no menu entry (it's one short block of code), and step 17 is in the File
menu. Steps 1 and 2 use the Plot and Edit menus from Course 1.

We work on the same tutorial recording as Course 1, `eeglab_data.set`: 32 channels,
128 Hz, 238 s, 80 `square` stimuli and 74 `rt` button presses.

## Step 1 · Inspect the raw data

Scroll through the whole recording (**Plot → Channel data (scroll)**) and look at the
spectrum (**Plot → Channel spectra and maps**). Course 1,
[Lesson 5](../../01-load-create-visualize/lessons/05-look-at-continuous-data.md), shows
both in detail. What matters here is what you write down. For this recording:

- **Blinks** on FPz, EOG1, F3, Fz, F4 and EOG2, for example at 3.7 s (Course 1 screenshot)
- **Slow drifts**, mostly on the eye channels
- **No flat or obviously broken channel** while scrolling

The spectrum adds one thing you can't see while scrolling. This time I set the frequency
range to `1 64` (the highest frequency a 128 Hz recording can show) and asked for maps at
10 and 60 Hz:

![Raw spectrum up to 64 Hz](../images/c2_01_spectrum_raw.png)

1. **Alpha at 10 Hz**, the normal peak at the back of the head.
2. **A sharp peak at 60 Hz.** That's line noise: the 60 Hz mains electricity in the
   building (50 Hz in Europe and most of Asia) picked up by the electrodes and cables.
   On average it stands 24 dB above the frequencies next to it, which is about 240 times
   the power. Course 1 never showed it because its spectra stopped at 50 Hz.
3. **The 60 Hz map** is patchy rather than smooth. Brain activity gives smooth maps;
   line noise depends on each electrode's contact and cable, so it looks uneven.

```matlab
sd  = fullfile(fileparts(which('eeglab')), 'sample_data');
raw = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
pop_eegplot(raw, 1, 1, 1);
figure; pop_spectopo(raw, 1, [0 raw.xmax*1000], 'EEG', 'percent', 100, ...
                     'freq', [10 60], 'freqrange', [1 64], 'electrodes', 'off');
```

## Step 2 · Check events and channels

Three questions, all answered in the Edit menu (Course 1,
[Lesson 4](../../01-load-create-visualize/lessons/04-create-a-dataset.md)):

1. **Are the events what the experiment says?** Here: 80 `square` and 74 `rt`. If the
   experiment had 80 trials and you find 79 events, find out why now, not after the
   analysis.
2. **Does every channel have a position?** Interpolation (step 12) and scalp maps need
   them. Here all 32 do.
3. **Are the non-scalp channels marked?** EOG1 and EOG2 are eye channels. I set their
   type to `EOG` so that later steps can leave them out of the bad-channel search and the
   average reference.

```matlab
raw = pop_chanedit(raw, 'settype', {'2 6', 'EOG'}, 'settype', {'1 3:5 7:32', 'EEG'});
types = {raw.event.type}; u = unique(types);
for k = 1:numel(u), fprintf('%-7s %d\n', u{k}, sum(strcmp(types, u{k}))); end
sum(cellfun(@isempty, {raw.chanlocs.X}))     % channels without a position: 0
```

## Step 3 · Resample if needed

**Tools → Change sampling rate**

![Resample dialog](../images/c2_02_resample_dialog.png)

1. **The new sampling rate.** It shows the current one, 128 Hz.

Many systems record at 500, 1000 Hz or more. For ERPs and for frequencies up to about
40 Hz, 250 Hz is plenty, and it makes every later step (above all ICA) several times
faster. `pop_resample` applies an anti-aliasing low-pass filter before it drops samples,
so it's safe to use.

This recording is already at 128 Hz, so I press **Cancel** and keep it. Never resample
upward to "improve" data: it adds no information.

```matlab
% only if your data are recorded at a high rate:
% EEG = pop_resample(EEG, 250);
```

Two cautions. If you're interested in high gamma (above about 80 Hz), keep a higher
rate. And resample **before** filtering and ICA, not after, so that every later step
works on the final rate.

## Check

- You have a short list of problems: blinks, drifts, 60 Hz line noise
- The event counts match the experiment
- Every channel has a position and the eye channels are typed `EOG`
