# Lesson 2 · Time-frequency: wavelets, ERSP and ITC

A spectrum tells you which rhythms are in the recording, but not *when*. Around an event,
rhythms change: alpha and beta power drop when someone prepares and makes a movement, theta
power rises after an important stimulus. None of this needs to show up in the ERP, because
an oscillation whose phase differs from trial to trial averages to zero. This lesson
computes power at each frequency *and* each moment, trial by trial, and averages the power
instead of the voltage.

⏱ about 50 minutes · previous: [Lesson 1](01-power-spectra.md) · next: [Lesson 3](03-evoked-and-induced.md)

---

## The idea in one picture

![From trials to ERSP and ITC](../figures/c4_pipeline.png)

For each trial and each frequency $f$, we slide a short wave (a wavelet) along the signal.
At every moment the match between the two is a complex number with an amplitude and a
phase. Squaring the amplitude and averaging over trials gives the **event-related spectral
perturbation (ERSP)**. Keeping only the phase and averaging gives the **inter-trial
coherence (ITC)**. Both were introduced to EEGLAB by Makeig (1993) and Delorme & Makeig
(2004); the underlying wavelet method is described in Tallon-Baudry & Bertrand (1999) and,
at length, in Cohen (2014).

## Step 1 · The Morlet wavelet

A complex Morlet wavelet at frequency $f$ is a complex sine wave under a Gaussian envelope:

$$w_f(t) = A\, e^{i 2\pi f t}\, e^{-t^2 / (2\sigma_t^2)}, \qquad \sigma_t = \frac{n}{2\pi f}$$

$n$ is the number of cycles. It sets the width of the envelope relative to the period
$1/f$. Convolving trial $k$ with the wavelet gives the complex coefficient

$$F_k(f, t) = \big(x_k * w_f\big)(t) = |F_k(f,t)|\, e^{i\varphi_k(f,t)}$$

Its amplitude $|F_k|$ is how strong the $f$ rhythm is around time $t$; its angle
$\varphi_k$ is where that rhythm is in its cycle.

A wavelet with a Gaussian of width $\sigma_t$ in time has a Gaussian of width

$$\sigma_f = \frac{1}{2\pi\sigma_t} = \frac{f}{n}$$

in frequency. So the product $\sigma_t \sigma_f = 1/(2\pi)$ is fixed. **You can't be precise
in time and in frequency at once.** More cycles mean finer frequency resolution and coarser
time resolution, and the reverse.

![Two Morlet wavelets and the trade-off](../figures/c4_wavelets.png)

EEGLAB lets the number of cycles grow with frequency. The setting `[3 0.8]` means 3 cycles at
the lowest frequency (4 Hz here), rising linearly to $3 \times (40/4) \times (1 - 0.8) = 6$
cycles at the highest (40 Hz). EEGLAB prints this when it runs: *"Using 3 cycles at lowest
frequency to 6 at highest."* The result (panel B above): at 6 Hz, $\sigma_t$ = 84 ms and
$\sigma_f$ = 1.9 Hz; at 25 Hz, 30 ms and 5.3 Hz. Low frequencies get good frequency
resolution, high frequencies good time resolution, which suits EEG, where slow rhythms are
narrow and fast ones change quickly.

The price of the wavelet's length: `newtimef` needs a full window around each output time.
With 3 cycles at 4 Hz that window is 209 samples (836 ms), so with epochs from −1200 to
1500 ms the output only runs from about **−784 to 1080 ms**. Always cut epochs longer than
the time range you want to see.

## Step 2 · ERSP: power relative to a baseline

Power at each frequency and time, averaged over the $N$ trials:

$$P(f, t) = \frac{1}{N}\sum_{k=1}^{N} |F_k(f, t)|^2$$

Raw power falls steeply with frequency (the 1/f background of Lesson 1), so on its own it
would show nothing but a dark top and a bright bottom. The ERSP divides each frequency by
its own mean power $B(f)$ in a baseline window, and converts to decibels:

$$\mathrm{ERSP}(f, t) = 10 \log_{10} \frac{P(f, t)}{B(f)}, \qquad B(f) = \frac{1}{|T_b|}\sum_{t \in T_b} P(f, t)$$

0 dB means "as in the baseline", −3 dB half the baseline power, +3 dB about double. This
is what EEGLAB calls a divisive baseline (DIV), the default in `pop_newtimef`.

**Choosing the baseline.** It should be a time when nothing related to the event is going
on, and it must lie inside the output range. Here the target comes 1.5 to 2.6 s after the
cue, so I use −700 to −200 ms: late enough that the cue's own response is over, and
ending 200 ms before the target, so that only the tails of the slowest wavelets
($\sigma_t$ = 119 ms at 4 Hz) reach the response to the target. But it is *not* a resting baseline: the person is
waiting for the target (the CNV of Course 3, Lesson 3). Everything after the target is
measured relative to an already prepared state.

## Step 3 · ITC: how consistent is the phase?

Divide each coefficient by its own amplitude, so that every trial counts as a unit vector
pointing at its phase, and average:

$$\mathrm{ITC}(f, t) = \left|\frac{1}{N}\sum_{k=1}^{N} \frac{F_k(f, t)}{|F_k(f, t)|}\right| = \left|\frac{1}{N}\sum_{k=1}^{N} e^{i\varphi_k(f, t)}\right|$$

If the phase is the same in every trial the vectors line up and ITC = 1. If it is random
they cancel and ITC is near 0. ITC ignores amplitude altogether, so one large trial can't
dominate it. Tallon-Baudry et al. (1996) called the same quantity the phase-locking factor.

**ITC is never exactly 0, even for random phases.** With $N$ trials of random phase, its
expected value is about $\sqrt{\pi / (4N)}$, which for our 100 trials is **0.09**. To decide
whether an ITC value is more than chance, use the Rayleigh test: for random phases,

$$p \approx e^{-N \cdot \mathrm{ITC}^2} \quad\Longrightarrow\quad \mathrm{ITC}_{\text{crit}} = \sqrt{\frac{-\ln p}{N}}$$

For $N = 100$ and $p = 0.01$ this gives **0.21**. A value below that, at a single point, is
not evidence of phase locking. (Across a whole time-frequency plane you test thousands of
points, so the right test corrects for that; EEGLAB's bootstrap option does it, and Course 6
covers the statistics.)

## Step 4 · Epochs for the time-frequency analysis

The epochs need three changes from Course 3:

1. **Longer.** −1.2 to 1.5 s around the target (`go`), for the wavelet edges.
2. **No low-pass at 30 Hz.** We want beta up to 30 Hz and more, so start from the cleaned
   continuous data of Lesson 1, not from the ERP data.
3. **No ERP baseline.** Subtracting a pre-target voltage baseline changes nothing in the
   power above a few Hz. I remove the mean of the whole epoch instead
   (**Tools → Remove epoch baseline**, with the whole epoch as the range), so that a slow
   offset doesn't leak into the 4 Hz bin.

Then reject epochs beyond ±150 µV on the EEG channels (**Tools → Reject data epochs →
Reject extreme values**). All 100 epochs pass.

```matlab
T = pop_epoch(A, {'go'}, [-1.2 1.5]);
T = pop_rmbase(T, []);                                    % [] = remove the whole-epoch mean
eeg = find(strcmp({T.chanlocs.type}, 'EEG'));
T = pop_eegthresh(T, 1, eeg, -150, 150, T.xmin, T.xmax, 0, 1);
fprintf('%d epochs\n', T.trials);                         % 100
```

## Step 5 · ERSP and ITC in EEGLAB

**Plot → Time-frequency transforms → Channel time-frequency**

![newtimef dialog](../images/c4_02_newtimef_dialog.png)

1. The channel. Type `25` (Cz in this dataset), or click `...` and choose Cz by name.
2. The time range of the epoch in ms, filled in for you: `-1200 1496` (the last sample is
   at 1496 ms at 250 Hz).
3. Frequencies: `4 40`. I also typed `'nfreqs', 37` in *Optional newtimef() arguments*
   to get one row per hertz.
4. Baseline: `-700 -200`, divisive (DIV).
5. Wavelet cycles: `3 0.8`.
6. Bootstrap significance: left empty here, so every value is shown. Typing `0.01` would
   mask everything that isn't different from the baseline at p < 0.01.

![ERSP and ITC at Cz](../images/c4_20_newtimef_cz.png)

The top panel is the ERSP, the bottom panel the ITC, and the ERP is drawn under the ITC.
The panel left of the ERSP is the baseline spectrum $B(f)$ in dB; the one under it shows
the most positive and most negative ERSP at each time. The dashed line is the target.

1. **A theta increase** from about 0 to 500 ms, strongest at 4 to 7 Hz: **+1.45 dB** on
   average over 100 to 300 ms, about 40 % more power than in the baseline.
2. **An alpha and beta decrease** after about 450 ms, between 8 and 25 Hz, at the time of
   the key press (median reaction time 380 ms).
3. **Phase locking at 4 to 7 Hz** between about 250 and 550 ms, peaking at **0.27** (6 Hz,
   396 ms). That is above the 0.21 threshold, at the time of the P3.

Look at the timing of 1 and 3. The theta *power* rises right after the target, but its
*phase* is locked only later. Averaged over 100 to 300 ms the ITC at 4 to 7 Hz is 0.09,
exactly the chance level. So the early theta increase is not the ERP seen through a
wavelet. Lesson 3 tests this properly.

Now the same at C4 (in the code below, or the dialog with channel 27):

![ERSP, induced ERSP and ITC at Cz and C4](../figures/c4_ersp_itc.png)

In this figure I computed the same transform myself (left column) and added two things:
the median reaction time as a dashed line at 380 ms, and the 0.21 ITC threshold as a white
mark on the colour bar. The middle column comes in Lesson 3.

At C4 the decrease is much stronger than at Cz: alpha (8–12 Hz) falls by **−4.06 dB** over
300 to 600 ms (to about 40 % of the baseline power) and by **−5.37 dB** over 600 to
1000 ms, and beta (15–25 Hz) by −2.02 dB. At C3, over the other hemisphere, alpha falls
by only −1.28 dB. This is the mu and beta desynchronization of the motor cortex. A
movement suppresses these rhythms most over the hemisphere opposite to the hand
(Pfurtscheller & Lopes da Silva, 1999), so it is tempting to read the stronger drop at C4
as a left-hand response. That reading doesn't hold up. The dataset doesn't say which hand was used, and a
channel mixes several sources: in Course 5, Lesson 3, independent components separate
a left and a right sensorimotor mu rhythm in this recording, and **both** fall by about
5 dB by 600–1000 ms. The C3/C4 difference here says more about how the sources project to those two
electrodes than about the hand.

```matlab
cz = find(strcmp({T.chanlocs.labels}, 'Cz'));
figure; pop_newtimef(T, 1, cz, [-1200 1496], [3 0.8], 'freqs', [4 40], 'nfreqs', 37, ...
    'baseline', [-700 -200], 'topovec', cz, 'elocs', T.chanlocs, 'chaninfo', T.chaninfo, ...
    'caption', 'Cz, target', 'plotphase', 'off', 'padratio', 1);

% the numbers, without plotting
x = double(squeeze(T.data(cz, :, :)));                    % time x trials
[ersp, itc, ~, tms, frq] = newtimef(x, T.pnts, [T.xmin T.xmax]*1000, T.srate, [3 0.8], ...
    'freqs', [4 40], 'nfreqs', 37, 'timesout', 200, 'baseline', [-700 -200], ...
    'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off');
itc = abs(itc);                                           % newtimef returns complex ITC
th = frq >= 4 & frq <= 7;  w = tms >= 100 & tms <= 300;
fprintf('theta 100-300 ms: %+.2f dB, ITC %.2f\n', mean(ersp(th, w), 'all'), mean(itc(th, w), 'all'));
fprintf('Rayleigh threshold p<0.01: %.2f\n', sqrt(-log(0.01) / T.trials));
```

Note that `newtimef` returns the ITC as complex numbers: the magnitude is the ITC, the
angle is the mean phase. Take `abs` before you average it.

## What these data show

Target-locked, 100 trials, baseline −700 to −200 ms:

| Channel | Theta 4–7 Hz, 100–300 ms | Alpha 8–12 Hz, 300–600 ms | Beta 15–25 Hz, 300–600 ms | ITC maximum (0–500 ms) |
|---|---|---|---|---|
| Cz | +1.45 dB | −0.72 dB | −0.68 dB | 0.27 at 6 Hz, 396 ms |
| FCz | +1.45 dB | −0.96 dB | −0.60 dB | 0.22 at 14 Hz, 460 ms |
| Pz | +1.51 dB | −0.62 dB | −0.36 dB | 0.34 at 5 Hz, 348 ms |
| C3 | +0.63 dB | −1.28 dB | −0.93 dB | 0.22 at 6 Hz, 144 ms |
| C4 | +1.20 dB | **−4.06 dB** | **−2.02 dB** | **0.44 at 4 Hz, 404 ms** |
| Oz | +1.04 dB | −1.30 dB | −0.74 dB | 0.33 at 4 Hz, 40 ms |

This is one person, so these are descriptions, not tests. With 37 frequencies and 200
times, some cells cross any threshold by chance; the peak ITC values I report were picked
from the plane, which is exactly the kind of choice that inflates them. The theta increase
and the C4 suppression are large and fit the literature; I'd trust those. The single ITC
maxima at FCz (14 Hz) and Oz (40 ms) I would not interpret.

## Check

- You can explain why more wavelet cycles give better frequency resolution and worse time
  resolution, with $\sigma_f = f/n$
- You know why the time-frequency output is shorter than the epoch, and how much shorter
- You can say what −3 dB ERSP means in words
- You know what ITC measures, what its chance level is, and why it is not 0
- You can name one reason the baseline in this task is not a "resting" baseline
