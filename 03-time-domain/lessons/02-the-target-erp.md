# Lesson 2 · The target ERP: look at it, then measure it

In this lesson I cut epochs around the target tone, look at the ERP in four different
views, and then turn it into numbers: peak amplitude, mean amplitude, latency, and global
field power. Each measure has a definition, and each has its weak points, so I write them
out as formulas first.

⏱ about 45 minutes · previous: [Lesson 1](01-task-data-and-averaging.md) · next: [Lesson 3](03-cue-and-cnv.md)

---

## Step 1 · Low-pass at 30 Hz, then cut epochs

Before epoching I low-pass the clean data at 30 Hz (**Tools → Filter the data → Basic FIR
filter (new, default)**, upper edge 30). The components in this lesson are all slower than
that, and high-frequency noise mostly harms the peak measures: a peak is the single largest
point in a window, so any noise on top of the wave pushes it up (Luck, 2014, ch. 9). The
filter is applied to the continuous data, never to short epochs, because a filter needs
data on both sides of every point.

**Tools → Extract epochs**

![Epoch dialog for the target](../images/c3_03_epoch_go_dialog.png)

1. The event to lock to: `go`, the target tone.
2. From 200 ms before to 800 ms after the target. The slowest key presses come at 702 ms,
   so the window holds every response.
3. A name for the new dataset.

Then **Tools → Remove epoch baseline** with −200 to 0 ms, and **Tools → Reject data epochs →
Reject extreme values** at ±100 µV on the scalp channels, as in Course 2. All 100 epochs
pass.

```matlab
EEG = pop_eegfiltnew(EEG, 'hicutoff', 30);
T   = pop_epoch(EEG, {'go'}, [-0.2 0.8], 'newname', 'target epochs');
T   = pop_rmbase(T, [-200 0]);
eeg = find(strcmp({T.chanlocs.type}, 'EEG'));
T   = pop_eegthresh(T, 1, eeg, -100, 100, T.xmin, T.xmax, 0, 1);   % 100 of 100 kept
```

> **A baseline that isn't flat.** The 200 ms before the target are not a resting period:
> the CNV (Lesson 3) is still building there, and it stops when the target arrives.
> Subtracting this baseline is still correct, but part of what follows the target is the
> CNV ending, not a response to the tone. When you compare conditions with different
> preparation, the baseline can differ between them. Lesson 3 comes back to this.

## Step 2 · Look at every channel at once

**Plot → Channel ERPs → With scalp maps**

![Dialog for ERP with scalp maps](../images/c3_04_timtopo_dialog.png)

1. The time range to plot. The data end at 796 ms (the last sample at 250 Hz), so asking
   for 800 gives an error; use `-200 796`.
2. The latencies for the maps. I chose 120 and 310 ms after looking at the butterfly plot
   once. `NaN` lets EEGLAB pick the moment of largest spread instead.
3. Window size: `0` draws the map of one sample. A value such as `40` would average ±20 ms
   around each latency, which gives steadier maps.

![Target ERP with scalp maps](../images/c3_10_timtopo_target.png)

Every line is one of the 61 scalp channels. Before the target (box 3) they lie on top of
each other: that's the baseline. After it, they spread:

1. **About 120 ms: the N1.** Negative over the front and centre of the head, positive at
   the back. The auditory N1 comes mainly from auditory cortex on the upper surface of the
   temporal lobes (Näätänen & Picton, 1987). Its dipoles point up toward the vertex, which
   puts the negative end at fronto-central sites.
2. **About 310 ms: the P3.** Positive over parietal sites, largest near Pz. This is the
   P3b: it appears when a stimulus is task-relevant and has to be acted on (Polich, 2007).

The positive back of the head at 120 ms and the negative front at 310 ms are partly a
consequence of the average reference: the potentials over the whole head sum to zero at
every moment, so a strong negative region has to be balanced by positive ones. **Don't read
a component off one channel without looking at the map.**

**Plot → ERP map series → In 2-D** draws maps at many latencies:

![Map series of the target ERP](../images/c3_12_topo_series_target.png)

Single-sample maps are noisy. For the measurement windows used below I averaged the maps
over the whole window:

![Maps averaged over the N1 and P3 windows](../images/c3_15_target_window_maps.png)

**Plot → Channel ERPs → In scalp/rect. array** puts each channel's ERP at its place on the
head, which is the fastest way to find which channels carry a component:

![ERPs at every channel](../images/c3_11_plottopo_target.png)

## Step 3 · Look at the single trials: the ERP image

An average hides how the trials differ. An ERP image plots every trial as one coloured
row, so you can see whether a component is in every trial or only in some, and whether
it is tied to the stimulus or to the response.

**Plot → Channel ERP image**

![ERP image dialog](../images/c3_05_erpimage_dialog.png)

1. The channel. Click the `...` button to choose Pz by name.
2. Smoothing: each row is averaged with its neighbours (here 5 trials) so that the image
   isn't pure noise.
3. and 4. Sort the trials by the latency of the `press` event: each trial's reaction time.
   Leave "Event time range" empty: each target epoch holds exactly one key press.
5. Colour limits. Use the same limits when you compare images, for example `-15 15`.

![ERP image at Pz, trials sorted by reaction time](../images/c3_13_erpimage_pz_rt.png)

1. The black curve is the key press in each trial, from the fastest (bottom) to the slowest
   (top).
2. In the fast trials the positivity sits just before the press. In the slow ones it is
   weaker and later. The P3 in a reaction-time task is partly tied to the response, not
   only to the stimulus (Verleger et al., 2005), and averaging over trials with different
   RTs smears it: the average peak (box 3) is lower and wider than the positivity in most
   single trials.

```matlab
pz = find(strcmp({T.chanlocs.labels}, 'Pz'));
figure; pop_erpimage(T, 1, pz, [], 'Pz', 5, 1, {'press'}, [], 'latency', ...
                     'erp', 'on', 'cbar', 'on', 'caxis', [-15 15]);
```

## Step 4 · Measure the components

Choose the time window and the channel **before** you look at the effect you care about.
Choosing them by looking for the biggest difference inflates it, and with enough freedom
almost any comparison can be made "significant" (Luck & Gaspelin, 2017). Here I use windows
that are standard for these components: 80 to 140 ms for the auditory N1 at FCz and 250 to
500 ms for the P3 at Pz.

Write $\bar{x}(t)$ for the ERP at one channel and $W = [a, b]$ for the window, with $|W|$
samples in it.

**Mean amplitude**

$$A_W = \frac{1}{|W|}\sum_{t \in W} \bar{x}(t)$$

It uses every sample in the window, so noise partly averages out. It is also linear: the
mean amplitude of an average equals the average of single-trial mean amplitudes, so it is
not biased by the number of trials. That's why it's the measure most ERP papers report.

**Peak amplitude and peak latency**

$$A_{\text{peak}} = \max_{t \in W} \bar{x}(t), \qquad t_{\text{peak}} = \arg\max_{t \in W} \bar{x}(t)$$

(with $\min$ for a negative component). Easy to read off a plot, but it depends on a single
sample. Noise adds to whichever sample happens to be highest, so the peak is biased away
from zero, and more so with fewer trials. Comparing peaks between conditions with different
numbers of trials is unfair to the smaller one.

**50 % fractional area latency**

The time $t_{50}$ at which the area under the positive part of the wave reaches half of
the total area in the window:

$$\int_{a}^{t_{50}} \max\big(\bar{x}(t), 0\big)\,dt \;=\; \tfrac{1}{2}\int_{a}^{b} \max\big(\bar{x}(t), 0\big)\,dt$$

It uses the whole window instead of one point, so it is much less affected by noise than
the peak latency (Kiesel et al., 2008). The catch: it depends on the window, and it only
makes sense if the window holds most of the component.

![The measures on this recording](../figures/c3_erp_measures.png)

| Channel | Component | Window | Peak | Peak latency | Mean | 50 % area latency |
|---|---|---|---|---|---|---|
| FCz | N1 | 80–140 ms | −1.24 µV | 128 ms | −0.85 µV | |
| Pz | P3 | 250–500 ms | 3.60 µV | 312 ms | 2.25 µV | 348 ms |

Two things in the figure are worth a second look. The mean N1 (−0.85 µV) is smaller than
the peak (−1.24 µV), as it must be: the window also holds the rise and fall. And the P3
has a sharp peak at 312 ms on top of a broad plateau, so its peak latency (312 ms) and its
50 % area latency (348 ms) differ by 36 ms. Neither is "the" latency; they describe
different things.

The N1 here is small. A typical auditory N1 at fronto-central sites is several microvolts.
Part of the reason is the average reference, part is that this is one person, and part
may be that the target tone follows the cue by only 1.5 to 2.6 s: the N1 shrinks when
sounds come close together, and recovers over several seconds (Näätänen & Picton, 1987).

### Global field power

Every measure so far uses one channel. Global field power (Lehmann & Skrandies, 1980)
summarises all $C$ channels in one curve: the spread of the potential across the head at
each moment.

$$\mathrm{GFP}(t) = \sqrt{\frac{1}{C}\sum_{c=1}^{C}\big(v_c(t) - \bar{v}(t)\big)^2}, \qquad \bar v(t) = \frac{1}{C}\sum_{c=1}^{C} v_c(t)$$

It does not depend on the reference, because it subtracts the mean over channels at each
moment. With an average reference $\bar v(t) = 0$, so GFP is simply the standard deviation
over channels. On this recording GFP is largest at **308 ms (2.61 µV)**, the P3. GFP peaks
mark moments of strong, stable maps, so they are a good, reference-free way to pick map
latencies.

```matlab
erp = mean(T.data(eeg, :, :), 3);              % channels x time
t   = T.times;
c   = @(l) strcmp({T.chanlocs(eeg).labels}, l);

w = t >= 80 & t <= 140;                        % N1 at FCz
[pk, k] = min(erp(c('FCz'), w));  tw = t(w);
fprintf('N1 peak %.2f uV at %.0f ms, mean %.2f uV\n', pk, tw(k), mean(erp(c('FCz'), w)));

w = t >= 250 & t <= 500;                       % P3 at Pz
x = max(erp(c('Pz'), w), 0);  cs = cumsum(x);  tw = t(w);
fprintf('P3 mean %.2f uV, 50%% area latency %.0f ms\n', mean(erp(c('Pz'), w)), tw(find(cs >= cs(end)/2, 1)));

gfp = std(erp, 1, 1);                          % population SD over channels
[g, k] = max(gfp .* (t > 50));  fprintf('GFP max %.2f uV at %.0f ms\n', g, t(k));
```

`cumsum` approximates the integral by a sum over samples; with samples 4 ms apart the result
can only fall on the 4 ms grid.

## Step 5 · How much of the ERP is noise?

The standard error tells you how uncertain the ERP is at each point. A second check, which
needs no formula, is the **plus–minus average** (Schimmel, 1967): flip the sign of every
second trial before averaging. The signal, the same in every trial, cancels; the noise,
random in sign anyway, stays the same size. What is left is a picture of the noise in your
average.

$$\bar{x}_{\pm}(t) = \frac{1}{N}\sum_{k=1}^{N} (-1)^k\, x_k(t)$$

At Cz the plus–minus average has an RMS of **0.34 µV**, and the ERP itself (0 to 600 ms)
has an RMS of **0.47 µV**. So at Cz, much of what looks like the ERP is noise. At Pz the P3
is several times larger than that. Before you interpret a bump, compare it with the size of
the plus–minus average.

```matlab
cz = find(strcmp({T.chanlocs.labels}, 'Cz'));
s  = reshape((-1).^(1:T.trials), 1, 1, []);
pm = mean(T.data(cz, :, :) .* s, 3);
fprintf('plus-minus RMS %.2f uV\n', sqrt(mean(pm.^2)));
```

## Check

- All 100 target epochs survive the ±100 µV test
- You can find the N1 (front, about 120 ms) and P3 (Pz, about 310 ms) in the butterfly plot and the maps
- FCz N1: −1.24 µV peak at 128 ms; Pz P3: 2.25 µV mean, 348 ms 50 % area latency; GFP peak at 308 ms
- You can say why the mean amplitude is preferred over the peak, and why windows must be chosen in advance
- You can read an ERP image sorted by reaction time
