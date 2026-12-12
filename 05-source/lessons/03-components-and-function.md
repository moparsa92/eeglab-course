# Lesson 3 · From components back to function: rhythms, power changes and the ERP

Lesson 2 asked *where* the components are. This lesson asks what they *do*, and connects
them to what Courses 3 and 4 measured on the scalp. Three questions: which components
carry the alpha and mu rhythms, which of them change their power after the target, and
which of them build the target ERP. Working with components instead of channels changes
one conclusion of Course 4.

⏱ about 45 minutes · previous: [Lesson 2](02-dipole-fitting-of-components.md) · next: [Lesson 4](04-distributed-sources-eloreta.md)

---

## Step 1 · Alpha and mu components

The time course of component $k$ is row $k$ of $\mathbf{S} = \mathbf{W}\mathbf{X}$
(`eeg_getdatact`). Its spectrum is computed like a channel spectrum (Course 4,
[Lesson 1](../../04-frequency/lessons/01-power-spectra.md)): Welch, 2 s Hann windows, 50 %
overlap. To find the rhythmic components I ranked them by power in 8–12 Hz relative to
the neighbouring bands (3–6 and 15–25 Hz).

```matlab
X = eeg_getdatact(EEG, 'component', 1:59);  fs = EEG.srate;
[Pc, f] = pwelch(double(X'), hann(2*fs), fs, 2*fs, fs);  Pc = Pc';
rel = mean(Pc(:, f >= 8 & f <= 12), 2) ./ mean(Pc(:, (f >= 3 & f <= 6) | (f >= 15 & f <= 25)), 2);
[~, s] = sort(rel, 'descend');  s(1:5)'       % 5 3 4 10 13
```

![Alpha and mu components: maps and spectra](../figures/c5_alpha_mu_components.png)

(The sign of a component is arbitrary: ICA can flip a map and its time course together
without changing the data. That's why some maps here are blue where EEGLAB draws them red.)

The five components with the strongest 8–12 Hz peak are all brain components with good
dipoles:

| IC | Peak | 8–12 Hz vs neighbours | Dipole | Rhythm |
|---|---|---|---|---|
| 5 | 11.0 Hz, second peak near 22 Hz | 11.3 × | left centro-parietal, RV 4.6 % | left sensorimotor **mu** |
| 3 | 10.0 Hz | 7.1 × | right occipital (lingual), RV 2.4 % | occipital **alpha** |
| 4 | 10.0 Hz | 5.5 × | medial occipital, RV 2.7 % | occipital **alpha** |
| 10 | 10.0 Hz | 5.4 × | left occipital (pericalcarine), RV 3.6 % | occipital **alpha** |
| 13 | 10.5 Hz | 5.2 × | right precentral, RV 5.1 % | right sensorimotor **mu** |

The mu rhythm of IC5 has a second peak at about twice its frequency. That is typical of
the mu rhythm, whose waveform is arch-shaped, not sinusoidal; part of its "beta" is a
harmonic of the same rhythm, and part is an independent beta rhythm (Pfurtscheller &
Lopes da Silva, 1999). On the scalp, IC3, IC4 and IC10 all add up at O1, Oz, O2 and Pz,
and IC5 and IC13 at C3 and C4. ICA separates five rhythms that a channel mixes.

## Step 2 · What these components do after the target

The same target epochs and wavelets as Course 4,
[Lesson 2](../../04-frequency/lessons/02-time-frequency-ersp-itc.md): −1.2 to 1.5 s around
the target, epochs beyond ±150 µV removed (100 kept), Morlet wavelets with 3 cycles at
4 Hz rising to 6 at 40 Hz, divisive baseline −700 to −200 ms. Only the input changes: a
component's time course instead of a channel.

**Plot → Time-frequency transforms → Component time-frequency** (the same dialog as
Course 4, with a component number instead of a channel)

```matlab
T   = pop_rmbase(pop_epoch(EEG, {'go'}, [-1.2 1.5]), []);
T   = pop_eegthresh(T, 1, eegi, -150, 150, T.xmin, T.xmax, 0, 1);
act = eeg_getdatact(T, 'component', 1:59);                 % components x time x trials
x   = double(squeeze(act(13, :, :)));
[ersp, ~, ~, tms, frq] = newtimef(x, T.pnts, [T.xmin T.xmax]*1000, T.srate, [3 0.8], ...
    'freqs', [4 40], 'nfreqs', 37, 'timesout', 200, 'baseline', [-700 -200], ...
    'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off');
```

![ERSP and ITC of IC13](../images/c5_14_newtimef_ic13.png)

1. From about 300 ms after the target, power from 8 to about 15 Hz falls, and it is
   still down at 1 s. The colour scale saturates at −3 dB; the mean over 8–12 Hz is
   −5.3 dB from 600 to 1000 ms.
2. The component's map: right central. Because a component has no fixed sign or unit,
   EEGLAB draws its map next to the plot; the ERSP in dB doesn't depend on either.

The same numbers for all nine brain components:

| IC | Area | Alpha 8–12 Hz, 300–600 ms | Alpha, 600–1000 ms | Beta 15–25 Hz, 300–600 ms |
|---|---|---|---|---|
| 5 | left mu | **−5.07 dB** | **−5.17 dB** | **−2.41 dB** |
| 13 | right mu | **−3.23 dB** | **−5.27 dB** | −1.17 dB |
| 8 | left central, deep | −1.00 dB | −1.55 dB | −1.29 dB |
| 19 | right precentral | −0.51 dB | −1.69 dB | −0.68 dB |
| 35 | right postcentral | −0.79 dB | −0.62 dB | −0.37 dB |
| 4 | occipital alpha | −1.35 dB | −0.03 dB | −0.33 dB |
| 3 | occipital alpha | +0.29 dB | +1.72 dB | −0.09 dB |
| 10 | occipital alpha | +0.24 dB | +1.15 dB | −0.44 dB |
| 16 | medial parietal | −0.14 dB | −0.29 dB | +0.28 dB |

Two clear patterns:

- **Both mu components are suppressed**, the left one (IC5) as much as the right one
  (IC13). In Course 4 the alpha drop was −4.06 dB at C4 and only −1.28 dB at C3, which
  looked like a one-sided motor response. The components say otherwise: the
  desynchronization is bilateral. Why the channels disagree is mostly geometry: C4
  sits right on the pole of IC13's map, while the pole of IC5 lies behind C3, over left
  parietal electrodes, so C3 picks up a smaller share of it, mixed with sources that
  don't change. A channel is a weighted sum; a component is much closer to one source.
- **Occipital alpha goes the other way late in the epoch** (ICs 3 and 10, +1 to +2 dB
  from 600 ms). Visual alpha recovers or rises once the stimulus has been handled while
  the sensorimotor rhythm stays down: two rhythms at the same frequency with different
  behaviour, which on a channel like Pz would partly cancel.

As in Course 4, this is one person and these are descriptions, not tests.

## Step 3 · Which components make the target ERP?

The P3-like positivity of Course 3 peaks over Pz between about 250 and 500 ms. A
component contributes $\mathbf{a}_k\,\bar{s}_k(t)$ to the ERP, its map times its averaged
time course, and the ERP is the sum over all components. EEGLAB measures each
contribution with the **percent variance accounted for** in a time window:

$$\mathrm{pvaf}_k = 100\left(1 - \frac{\operatorname{mean}_t\ \operatorname{var}_{\mathrm{ch}}\big(\mathbf{X}(t) - \mathbf{a}_k\bar{s}_k(t)\big)}{\operatorname{mean}_t\ \operatorname{var}_{\mathrm{ch}}\big(\mathbf{X}(t)\big)}\right)$$

where $\mathbf{X}(t)$ is the ERP over all channels at time $t$ and the variance is taken
**across channels** at each moment, then averaged over the window. It asks: if I removed
this one component, how much of the map's shape would disappear? Three things follow:

- pvaf values **do not add up** to 100 %. Two components with similar maps can each
  "explain" a lot of the same variance; one with an opposite map can make another's pvaf
  look larger. Several values here are negative.
- Variance across channels ignores what is common to all channels at a moment, which is
  natural with an average reference.
- It depends on the window. I use 250–500 ms (EEGLAB rounds it to 252–500 ms, the nearest
  samples).

Eye and muscle components are removed from the ERP first (`'subcomps'`), so the
question is about brain activity only.

**Plot → Component ERPs → With largest contributions**, or:

```matlab
L = pop_eegfiltnew(EEG, 'hicutoff', 30);
E = pop_rmbase(pop_epoch(L, {'go'}, [-0.2 0.8]), [-200 0]);
E = pop_eegthresh(E, 1, eegi, -100, 100, E.xmin, E.xmax, 0, 1);   % 95 epochs kept
figure; pop_envtopo(E, [-200 796], 'limcontrib', [250 500], 'compsplot', 5, ...
    'subcomps', [1 2 7], 'sortvar', 'pv', 'electrodes', 'off');
```

`'sortvar','pv'` sorts by pvaf. The default (`'mp'`) sorts by the largest power of the
back-projection at any one moment, a different question with a different order.

![Largest contributions to the target ERP](../images/c5_15_envtopo_pv.png)

The thick black lines are the envelope of the ERP (the most positive and most negative
channel at each moment), the light blue area the envelope of the five components
together, and the coloured lines the envelope of each one.

1. The window, 250–500 ms.
2. The five largest components together account for **68.4 %** of the variance in it.

| IC | ICLabel | Dipole | pvaf, 250–500 ms | Adds at Pz |
|---|---|---|---|---|
| 6 | Other 0.73 | deep, below the midline [0 −24 −33], RV 9.0 % | 22.6 % | +0.80 µV |
| 4 | Brain 0.93 | medial occipital, RV 2.7 % | 18.4 % | +0.25 µV |
| 5 | Brain 0.99 | left mu, RV 4.6 % | 16.9 % | +0.22 µV |
| 9 | Other 0.58 | left anterior cingulate, RV 5.0 % | 15.9 % | +0.12 µV |
| 16 | Brain 0.97 | medial parietal (isthmus cingulate), RV 7.1 % | 14.4 % | +0.32 µV |
| 13 | Brain 0.66 | right mu, RV 5.1 % | 11.4 % | −0.01 µV |
| 3 | Brain 0.97 | right occipital alpha, RV 2.4 % | 4.3 % | +0.01 µV |

"Adds at Pz" is the component's back-projection at Pz, averaged over 250–500 ms. The
ERP there is 2.24 µV, or 2.34 µV once the eye and muscle components are taken out; the
five components in the plot add 1.71 µV of it.

How to read this:

- **No single component is "the P3".** Several sources overlap in time, as is known for
  the P3 complex (Polich, 2007). At Pz the largest part comes from components with medial
  maps: IC6 (+0.80 µV), IC16 (+0.32 µV) and IC4 (+0.25 µV).
- **IC6 is the largest and the hardest to place.** Its map is broad and positive over the
  centre of the head. One dipole fits it reasonably (RV 9 %), but puts it 18 mm below any
  cortex, under the middle of the brain. A broad map is what a deep source makes, but
  also what a large, spread-out area of cortex makes, or several areas at once. ICLabel
  doesn't call it brain either. I'd describe it as "a broad central positivity", not as a
  brainstem generator.
- **pvaf and the size at one channel are different questions.** IC9 (a fronto-central
  map) and IC13 (right mu) have a high pvaf but add almost nothing at Pz (+0.12 and
  −0.01 µV): they change the *shape* of the map elsewhere on the head in this window. If
  your question is about Pz, look at the back-projection at Pz; if it is about the whole
  map, use pvaf.

## Check

- You can compute a component's spectrum and say which components are alpha and which mu
- You can say why the components change the Course 4 conclusion about the hand
- You can write the pvaf formula and explain why pvaf values don't add to 100 %
- You know what `'subcomps'` and `'sortvar','pv'` do in `envtopo`
- You can explain why a broad map with a deep dipole is not proof of a deep source
