# Lesson 3 · The cue, the CNV, and what a high-pass filter does to slow waves

The cue tells the listener that a target is coming in 1.5 to 2.6 seconds. The brain uses
that time to get ready, and the EEG shows it as a slow negative shift that builds until the
target arrives: the **contingent negative variation** (CNV, Walter et al., 1964). In this
lesson I measure the cue ERP and the CNV, show why the choice of trials matters, and then
show how easily a common filter setting erases the CNV or even turns it positive.

⏱ about 40 minutes · previous: [Lesson 2](02-the-target-erp.md) · next: [Lesson 4](04-readiness-potential-and-lrp.md)

---

## Which trials can show the CNV?

![The cue, the CNV and the target ERP on one trial](../figures/time-domain-signals.png)

On cue-target trials the target arrives 1.51 to 2.66 s after the cue, and its ERP lands on
top of the CNV. Two clean options remain:

- **Cue-only trials** (20 here). No target ever comes, so the whole epoch shows the cue
  ERP and the CNV with nothing on top. The price is a small number of trials.
- **All 120 cues, but only up to 1510 ms.** Until the earliest possible target, the listener
  cannot know which kind of trial this is, so cue-only and cue-target trials are the same
  up to that point. The 1000 to 1500 ms window I use below ends just before it.

## Step 1 · Epochs around the cue

**Tools → Extract epochs**

![Epoch dialog for the cue](../images/c3_06_epoch_cue_dialog.png)

1. Lock to `cue_only` (and in a second run to `cue_go`).
2. From 0.5 s before to 3 s after the cue: long enough to see the CNV keep building on
   cue-only trials, when the listener waits past the usual target time.

Baseline −200 to 0 ms and the ±100 µV test on scalp channels, as before. All 20 cue-only
and all 100 cue-target epochs pass. I keep the 30 Hz low-pass from Lesson 2.

```matlab
C1 = pop_rmbase(pop_epoch(EEG, {'cue_only'}, [-0.5 3]), [-200 0]);
C1 = pop_eegthresh(C1, 1, eeg, -100, 100, C1.xmin, C1.xmax, 0, 1);   % 20 of 20
C2 = pop_rmbase(pop_epoch(EEG, {'cue_go'},   [-0.5 3]), [-200 0]);
C2 = pop_eegthresh(C2, 1, eeg, -100, 100, C2.xmin, C2.xmax, 0, 1);   % 100 of 100
```

## Step 2 · The cue ERP and the CNV

![Cz: cue ERP and CNV, and the effect of the high-pass filter](../figures/c3_cnv_filters.png)

Panel **A** shows Cz. The shaded band is ±1 standard error of the cue-only average, the
quantity from Lesson 1, $\hat\sigma(t)/\sqrt{N}$, here with $N = 20$.

- **The cue ERP.** At Cz a small negativity peaks at 112 ms (−0.81 µV) and a positivity at
  228 ms (1.30 µV): the auditory N1 and the positive wave after it.
- **The CNV.** From about 300 ms on, the signal drifts negative and stays there. In the
  1000 to 1500 ms window the cue-only mean at Cz is **−1.97 µV** (SE 0.95 µV over the
  20 trials). The cue-target trials (grey) are at −1.19 µV in the same window: the same
  process, with a difference that is within the noise of 20 trials, as it should be
  before the listener can tell the trials apart.
- **After 1510 ms** the two curves part. On cue-target trials the target comes, the
  listener responds, and the negativity resolves. On cue-only trials the listener keeps
  waiting, and the negativity keeps growing to about −4 µV.

The SE here is the standard error over trials of one person. It says how precisely this
person's CNV is estimated, not whether CNVs exist in people in general; that needs many
participants (Course 6).

The maps over the three windows show where each part sits:

![Cue-only maps over three windows](../images/c3_21_cue_window_maps.png)

| Channel | Fz | FCz | Cz | CPz | Pz | Oz | C3 | C4 |
|---|---|---|---|---|---|---|---|---|
| Cue-only, mean 1000–1500 ms (µV) | −1.55 | −2.13 | −1.97 | −2.02 | −0.44 | +0.75 | +0.74 | −0.19 |

The CNV is fronto-central to central, largest at FCz, Cz and CPz, and gone at Pz. That fits
what we know: the late CNV mixes motor preparation from the supplementary and premotor
areas with anticipation of the coming stimulus (Brunia et al., 2012). With 20 trials the
map is noisy; the table is the more reliable summary.

## Step 3 · What a high-pass filter does to a slow wave

Panel **B** of the figure above shows the cue-only average at Cz after four different
high-pass filters, each applied to the same continuous data before epoching:

| High-pass (passband edge) | −6 dB cutoff | Filter length | Cz, mean 1000–1500 ms |
|---|---|---|---|
| 0.05 Hz (used in this course) | 0.025 Hz | 16500 samples (66 s) | −1.97 µV |
| 0.1 Hz (Course 2 default) | 0.05 Hz | 8250 samples (33 s) | −1.83 µV |
| 0.5 Hz | 0.25 Hz | 1650 samples (6.6 s) | **+0.68 µV** |
| 1 Hz (the ICA copy setting) | 0.5 Hz | 826 samples (3.3 s) | **+0.76 µV** |

At 0.1 Hz the CNV is almost untouched. At 0.5 and 1 Hz it is not just smaller: it has the
**wrong sign**. A study that filtered at 0.5 Hz would report a positivity where the brain
produced a negativity.

### Why

EEGLAB's high-pass is built by spectral inversion of a low-pass filter with the same
cutoff (Widmann et al., 2015). If $g$ is that low-pass kernel, the high-passed signal is
the original minus its smoothed version:

$$y(t) = x(t) - (g * x)(t)$$

$(g * x)(t)$ is a moving weighted average of $x$ over the length of the kernel, several
seconds for a 0.5 Hz filter, and it is centred on $t$ (the filter is zero-phase). So the
smoothed version of a slow negative shift is already negative **before** the shift starts,
including in the baseline before the cue, and it is less negative than the shift itself
while the shift lasts. Subtract it, then subtract the baseline, and the shift shrinks or
flips. The longer and slower the wave, the more of it a given cutoff removes.

In the frequency domain: a shift that lasts about 1.5 s has most of its energy below
about 0.7 Hz, and a filter with a 0.25 Hz cutoff takes out a large part of that.
High-pass filters above about 0.1 Hz are known to create false effects in ERPs (Tanner et
al., 2015). For slow potentials, stay at 0.1 Hz or below, and keep stronger filters for
the ICA copy only, as in Course 2.

```matlab
for hp = [0.1 0.5 1]
    [B, ~, b] = pop_eegfiltnew(EEG, 'locutoff', hp);           % b: the filter kernel
    Cb = pop_rmbase(pop_epoch(B, {'cue_only'}, [-0.5 3]), [-200 0]);
    cz = find(strcmp({Cb.chanlocs.labels}, 'Cz'));  w = Cb.times >= 1000 & Cb.times <= 1500;
    fprintf('%.1f Hz (order %d): %.2f uV\n', hp, numel(b) - 1, mean(mean(Cb.data(cz, w, :), 3)));
end
```

Lesson 4 shows the same effect again, this time in data that someone else filtered before
sharing.

## Step 4 · Locking to the key press

The last view of this task: epochs locked to the key press, from 1.2 s before to 0.6 s
after it, with the baseline at −1200 to −1000 ms (before the target on every trial).

![Response-locked average](../figures/c3_response_locked.png)

- The **Pz** positivity peaks about 50 ms before the press. It is the P3 from Lesson 2,
  seen from the response's point of view. It is sharper here than in the target-locked
  average because, as the ERP image showed, it is partly tied to the response.
- **FCz** turns negative from about 100 ms before the press and reaches −3.8 µV just
  after it. This is where motor activity for the press would appear, but the target ERP
  (grey bars: target times) is smeared over the same stretch, so this average cannot
  separate the two.
- There is **no slow negative ramp** before the press. In this task the person gets ready
  during the foreperiod, and the CNV is that preparation. The press itself is triggered by
  the target, a few hundred milliseconds later.

To see the slow build-up that precedes a movement the person decides to make, we need
movements with no warning and no trigger at all. That's Lesson 4.

## Check

- 20 cue-only and 100 cue-target epochs, none rejected
- CNV at Cz, cue-only trials, 1000–1500 ms: about −2 µV, largest at FCz, Cz and CPz
- You can explain why the window ends at 1500 ms, and why cue-target trials can be used before 1510 ms
- A 0.5 Hz high-pass turns the CNV positive, and you can explain why with $y = x - g * x$
