# Lesson 2 · Steps 4 and 5: high-pass filtering and line noise

These two steps clean the signal itself. The high-pass filter removes slow drifts, and
the line-noise step removes the 60 Hz hum we found in Lesson 1. The one idea worth
learning well here is why we make **two** filtered copies of the data.

⏱ about 35 minutes · previous: [Lesson 1](01-check-the-raw-data.md) · next: [Lesson 3](03-bad-channels-and-reference.md)

---

## Step 4 · High-pass filter, two copies

### Why two copies

Slow drifts (sweat, small electrode movements) make the signal wander by tens of µV over
seconds. They're not brain activity, and they hurt two later steps in different ways:

- **ICA** (step 8) works much better when slow activity is removed with a **1 Hz**
  high-pass. Slow drifts are large and not stable over time, and ICA spends its effort on
  them instead of on eye blinks and brain sources (Winkler et al., 2015; Klug & Gramann,
  2021).
- **ERPs** contain real slow activity. The P300 and other late waves last hundreds of
  milliseconds, and a 1 Hz high-pass would shrink and distort them. For ERP analysis a
  high-pass of **0.1 Hz** or lower is the usual choice (Tanner et al., 2015).

So we make both. ICA learns from the 1 Hz copy, then in step 10 we copy its result onto
the 0.1 Hz copy, which is the one we analyse. This gives us a good ICA without giving up
the slow parts of the ERP.

### Where to click

**Tools → Filter the data → Basic FIR filter (new, default)**

![Filter dialog](../images/c2_03_filter_dialog.png)

1. **Lower edge of the pass band: 1** (Hz) for the ICA copy. Do it a second time with
   **0.1** for the analysis copy, starting from the unfiltered data both times.
2. **Higher edge: empty.** No low-pass. Leaving the top open keeps the data as they are
   above 1 Hz, which is what we want before ICA.
3. **Plot frequency response.** Worth ticking once, to see what the filter does.

Leave the filter order empty. `pop_eegfiltnew` picks it from the frequency you give it.
That's also why the two filters are so different in length: here the 1 Hz filter has
424 points (3.3 s) and the 0.1 Hz filter 4224 points (33 s). A sharper filter needs a
longer window.

### What the filters let through

![The two filter responses](../images/c2_04_filter_response.png)

The "lower edge" you type is where the filter **starts** to let everything through, not
where it cuts. EEGLAB puts the half-amplitude point (−6 dB) half a transition band below
it:

1. **0.1 Hz filter**: half amplitude at **0.05 Hz**, and everything above 0.1 Hz passes
   unchanged.
2. **1 Hz filter**: half amplitude at **0.5 Hz**, and full gain from 1 Hz up.

When you write your methods section, report both numbers: "high-pass FIR filter, pass
band edge 0.1 Hz, −6 dB cutoff 0.05 Hz, order 4224 (EEGLAB `pop_eegfiltnew`)".

### Before and after

![Before and after the high-pass](../images/c2_05_filter_before_after.png)

This is EOG1, the channel with the largest slow drift, over the first 60 s.

1. **Slow changes.** Over this minute the raw signal (grey) sits 6 µV below zero on
   average; the 0.1 Hz copy (blue) is back near zero. The dip at 42 to 45 s lasts a few
   seconds, so it's slow but not slow enough for the 0.1 Hz filter: it stays in the blue
   trace and only the 1 Hz filter (orange) takes it out.
2. **The blink shape.** The 1 Hz copy (orange) changes the shape of the large blink at
   about 4 s: it gets a dip after it that wasn't there. That's the price of a strong
   high-pass, and exactly why we only use this copy to train ICA.

```matlab
[A, ~, bA] = pop_eegfiltnew(raw, 'locutoff', 0.1);   % analysis copy
[I, ~, bI] = pop_eegfiltnew(raw, 'locutoff', 1);     % ICA copy
fprintf('orders: %d and %d\n', numel(bA)-1, numel(bI)-1);   % 4224 and 424
```

`pop_eegfiltnew` uses a zero-phase FIR filter, so it doesn't shift peaks in time. Filters
also behave badly across a gap in the data. If your recording has `boundary` events,
EEGLAB filters each piece separately, which is what you want.

## Step 5 · Remove line noise

### Which tool

There are three ways to remove line noise in EEGLAB, and I tried each one on this
recording. The number is how far the 60 Hz peak still stands above the frequencies next to
it (it was 23.8 dB):

| Method | 60 Hz peak afterwards |
|---|---|
| CleanLine, default (old) method | 20.1 dB |
| CleanLine, new method | 10.2 dB |
| **Zapline-plus**, automatic | **−0.2 dB** (gone) |

A notch filter is the fourth option, but it cuts a hole in the spectrum and causes ringing
in the time domain, so I don't use it. **Zapline-plus** (Klug & Kloosterman, 2022) worked
best by a wide margin. It finds the noise frequency itself, splits the data into chunks,
and removes the line-noise pattern that is shared across channels, leaving the rest of
the signal alone.

Install it from **File → Manage EEGLAB extensions** (search "zapline").

### Where to click

**Tools → Zapline-plus noise removal**

![Zapline-plus dialog](../images/c2_06_zapline_dialog.png)

1. **Line noise frequency: `line`.** This searches for 50 or 60 Hz by itself. You can also
   type the number, or leave it empty to search the whole range 17 to 99 Hz.
2. **Detector threshold: 4.** Lower values find more noise peaks.
3. **Divide data in chunks.** The noise can change during a session; chunks let
   Zapline-plus follow it.
4. **Detect the number of components automatically.** Leave it on.
5. **Plot results.** Shows a summary figure, worth a look the first time.

I ran it with the defaults on both copies. It found the noise at 60 Hz and removed 99% of
the power at that frequency.

### Before and after

![Spectrum before and after Zapline-plus](../images/c2_07_linenoise_before_after.png)

1. **The 60 Hz peak is gone.** Not cut out: the spectrum is smooth through 60 Hz.
2. **Alpha is untouched**, as is everything else below about 50 Hz. A line-noise method
   that changes the alpha peak is doing something wrong.

```matlab
zcfg = struct('plotResults', 0);
A = clean_data_with_zapline_plus_eeglab_wrapper(A, zcfg);
I = clean_data_with_zapline_plus_eeglab_wrapper(I, zcfg);
```

One surprise: telling Zapline-plus the frequency (`'noisefreqs', 60`) worked *worse* here
(6.1 dB left) than letting it detect the frequency (−0.2 dB). So I leave the detection on
and always check the spectrum afterwards.

The course script prints a slightly different number for this step: the 60 Hz power
itself, averaged over the EEG channels. It goes from 10.8 dB to −15.1 dB, a drop of about
26 dB, or roughly 400 times less power.

## Check

- Two datasets: one filtered at 0.1 Hz, one at 1 Hz, both from the same raw data
- The spectrum after step 5 has no peak at 50 or 60 Hz and the same alpha peak as before
