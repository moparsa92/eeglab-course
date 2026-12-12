# EEGLAB hands-on test · Answer key

Every number here is printed by [`code/ht_solution.m`](../code/ht_solution.m), with the
tag in brackets, so you can find it in the script's output ([solution-output.txt](solution-output.txt) is
that output from my run). Where your number is close
but not equal, check your settings against the table at the top of
[questions.md](../questions.md) before you worry. Where the question asked you to explain,
I give the points a good answer should contain.

![The quality table and the behaviour](../figures/ht_behaviour_cleaning.png)

---

## Part 1 · The data and the behaviour

**1.** 79 channels: 64 EEG, 11 MISC (EXG1–8, the two Erg channels and Plet), 2 GSR, one
Resp and one Temp, at 256 Hz. Run 1 of sub-001 lasts 758 s, about 12.6 minutes. `[raw]`

**2.** The Fp1 channel has a mean of −259 360 µV, Oz +11 444 µV `[raw]`. A Biosemi
system records every channel against its CMS/DRL electrodes and leaves the choice of
reference to you; the file is saved without one, and each channel carries its own large
electrode offset. That is not a fault: the offsets are constant or drift slowly, and
the brain signal rides on top. Two steps remove them. The **high-pass filter** (0.05 Hz
for the data you keep) takes out the constant offset and the slow drift, and the
**average reference** removes whatever is common to all channels. If you open the scroll
plot before either step, every channel is a flat line far off the screen, and that is
the first sign that you need to filter before you can look.

**3.** sub-001: `standard` 522, `oddball_with_reponse` 112, `noise` 111, `response` 113,
`ignore` 3, `noise_with_reponse` 1, `oddball` 1 `[raw]`. The stimuli are `standard`,
`oddball_with_reponse` (an oddball answered), `oddball` (an oddball missed), `noise` and
`noise_with_reponse` (a noise burst wrongly answered): 747 stimuli in this run. `response`
is the key press itself. `ignore` is not a real event; the dataset's own description
says so.

**4.** Median 1.008 s; 90 % of the intervals fall between 0.938 and 1.074 s `[raw]`. An
epoch from −1 to 1.5 s therefore contains the previous stimulus at about −1 s and the next
one at about +1 s. That's harmless for the ERP window (−200 to 800 ms), but it matters for
anything late or slow: the end of the epoch holds the response to the next tone, and a
baseline that reached back to −1 s would hold the response to the previous one. This is
why the baseline is −200 to 0 ms, and why Part 4 asks you to think about it.

**5.** For the 10 people kept: mean hit rate 0.906, lowest 0.580 (sub-008, who missed 47
of 112 oddballs); 9 false alarms to noise and 21 to standards in total (11 of them from
sub-007); median reaction time to oddballs 484 ms on average (SD 87, range 348–600 ms)
`[beh]`.

**6.** Only oddballs need a key press. So the oddball ERP contains motor preparation and
execution, and the response-locked activity that comes with it, about 480 ms after the
tone, right in the P3b window. The standard and the noise ERPs don't. A difference between
oddball and standard is therefore partly a difference in *doing something*, not only in
*detecting something*. The noise burst is the cleaner contrast for "rare and
surprising" without a response; the classic three-stimulus design was built for exactly
this reason. A better design would also have a rare target that is counted silently.

---

## Part 2 · Cleaning

**7.** sub-001: Fp1, FT7, C5, T7, TP7, P9 and T8 were removed (7 channels), which leaves
57; the ICA input has rank 56 `[prep]`. The average reference makes the channels sum to
zero at every sample, so one channel is always minus the sum of the others: the data live
in a space with one dimension fewer than the number of channels. ICA can't find more
independent sources than the rank, and asking it for 57 would give a degenerate component
(Course 2).

The quality table for all 13:

| person | run (s) | bad channels | rank | ICs removed | AC |
|---|---|---|---|---|---|
| sub-001 | 758 | 7 | 56 | 2 | on |
| sub-002 | 753 | **25** | 38 | 1 | on |
| sub-003 | 753 | 6 | 57 | 2 | off |
| sub-004 | 753 | 8 | 55 | 0 | off |
| sub-005 | 753 | 12 | 51 | 2 | off |
| sub-006 | 816 | 10 | 53 | 1 | off |
| sub-007 | 761 | 8 | 55 | 2 | on |
| sub-008 | 758 | 6 | 57 | 2 | off |
| sub-009 | 762 | 8 | 55 | 1 | on |
| sub-010 | 758 | 6 | 57 | 1 | on |
| sub-011 | 758 | **29** | 34 | 3 | on |
| sub-012 | **95** | 6 | 57 | 1 | on |
| sub-013 | 757 | 6 | 57 | 2 | on |

The rule removes three people `[excl]`: **sub-012**, whose run 1 is only 95 s long (the
file on OpenNeuro is 8 MB instead of 63 MB, and holds 90 stimuli, 9 of them answered oddballs), and
**sub-002** and **sub-011**, with 25 and 29 of 64 channels bad. Interpolating 40 to 45 %
of the scalp from the rest isn't cleaning any more; it's inventing data, and the rank
drops to 38 and 34. If you look at sub-011's raw data (1–40 Hz, average reference), you'll
see why: only 3 of the 64 channels correlate above 0.8 with *any* other channel (median of
each channel's best correlation 0.55), while in sub-001 37 of 64 do (median 0.81). Something about that recording, most likely the
electrode contact, was poor everywhere. Fp1 is flagged in all 13 people, which points to
that electrode rather than to the people. 10 people remain.

**8.** Not zero, which surprises most people. With ICLabel's Eye class at ≥ 0.6, 12 of the
13 recordings had one to three eye components (20 in all), with probabilities up to
0.98, and only sub-004 had none `[prep]`. Closed eyes still move: slow rolling movements,
small saccades and blinks still happen behind the lids, and the eyeball is a dipole
whether the lid is open or not. What is missing is the large, frequent blink of an
eyes-open task, so there are fewer eye components and the ones you find are mostly
horizontal or slow. No muscle component reached 0.6 in anyone. Note also that this
dataset has no channel typed EOG; the EXG channels are typed MISC, so ICLabel is all you
have, and that's a reason to look at the components yourself.

**9.** The 50 Hz peak was 6.1 dB above its neighbours with the air conditioning on
(n = 8) and 8.5 dB with it off (n = 5): Welch t(10.6) = −1.36, p = 0.20 `[ac]`. So there's
no evidence that the air conditioning added line noise; if anything, the off group was
noisier. What you can't conclude: that it makes no difference. With 8 against 5, a
difference of a few dB would be easy to miss (Course 6, power), the rooms or days may
differ in other ways, and line noise depends far more on electrode contact than on one
appliance. The honest wording is "no detectable difference in this small sample". Zapline
removed the 50 Hz component in everyone anyway.

**10.** ICA needs the slow drifts gone: they are large, non-stationary and not
independent sources, and they dominate the decomposition if you leave them in
(Winkler et al. 2015; Course 2). But a 1 Hz high-pass distorts slow ERP components. The
P3 has most of its power below 4 Hz, and a 1 Hz filter makes it smaller and can create an
artificial negative dip before and after it (Tanner, Morgan-Short & Luck 2015). So you
learn the unmixing on the 1 Hz copy and apply it to the 0.05 Hz data you analyse.

---

## Part 3 · Event-related potentials

![ERPs and topographies](../figures/ht_erp.png)

**11.** On average 414 standards, 80 oddballs and 87 noise epochs per person survived
`[beh]`. The fewest were in sub-007 (155 / 22 / 32), the person who also had the most
false alarms. Note that the rule is applied to −200 to 800 ms only: checking the full
−1 to 1.5 s epoch would throw away epochs for slow drift outside the window you measure,
and in a first version of this key it left sub-007 with 9 oddball epochs.

**12.** −1.19 µV (SD 1.66) at FCz, 80–130 ms `[erp]`. It is negative, but small; it is
small because each standard follows about a second after the last tone and the auditory
N1 is strongly reduced at short intervals (it recovers over several seconds). The N1 comes
mostly from auditory cortex on the upper surface of the temporal lobe, and those vertical
dipoles project to fronto-central sites as a negativity (and to the mastoids as a
positivity). With an average reference, the fronto-central maximum stays where it is,
while the mastoid side becomes part of the zero sum.

**13.** `[erp]`

| | condition | standard | t(9) | p | d<sub>z</sub> | 95 % CI of the difference |
|---|---|---|---|---|---|---|
| P3b: oddball, Pz, 300–500 ms | 3.24 µV | −2.71 µV | 6.17 | 0.00017 | 1.95 | 3.76 to 8.12 µV |
| P3a: noise, FCz, 250–350 ms | 2.49 µV | 0.55 µV | 2.21 | 0.054 | 0.70 | −0.05 to 3.93 µV |

The P3b is large and clear in every sense. The noise effect at FCz misses 0.05; with 10
people and d<sub>z</sub> = 0.70 that is what you'd expect about half of the time even if
the effect is real (power for d<sub>z</sub> = 0.7, n = 10, two-sided α = 0.05 is about
0.5). Look at question 14 before you decide FCz was the right place to look.

The standard is negative at Pz (−2.71 µV) because of the average reference: a large
positivity elsewhere has to be balanced. Always compare conditions; don't read a single
condition's sign as a component.

**14.** Oddball minus standard, 300–500 ms: largest at Pz, 5.94 µV; Fz −1.94, Cz 0.36
`[topo]`. A clean parietal maximum. Noise minus standard, 250–350 ms: largest at C1,
2.24 µV; Fz 1.04, Cz 1.66, Pz 1.48 `[topo]`. Broad, central, and shifted forward compared
with the P3b. The noise effect peaks between FCz and Pz, which is why FCz in question 13
caught only part of it. The grand average at FCz shows a second reason: the noise
response there peaks at about 220 ms, before the 250–350 ms window opens, and the
window sits partly in the dip that follows. A window taken from the literature is the
right choice for a confirmatory test, but it should make you look at the waveform before
you call a weak result absent.

**15.** FCz minus Pz of the difference: noise +0.46 µV, oddball −7.62 µV; paired
t(9) = 5.21, p = 0.00056 `[topo]`. The two effects have different scalp distributions:
the oddball effect is much more posterior. The classic reading is that P3a and P3b are
different components with different generators (P3a fronto-central, linked to orienting
to an unexpected event; P3b parietal, linked to updating after a task-relevant one;
Polich 2007). A caution belongs to any such comparison: a different scalp distribution
shows different *sources or source mixtures*, but amplitude differences can also change a
ratio like this, so the stronger test is to compare normalised maps (McCarthy & Wood
1985).

**16.** 50 % area latency, 250–700 ms: noise minus standard at FCz 357 ms (SD 47); oddball
minus standard at Pz 476 ms (SD 44); paired t(9) = −5.69, p = 0.0003 `[lat]`. The noise
effect comes about 120 ms earlier. That fits the textbook order, P3a before P3b. Notice
that the oddball latency (476 ms) is almost the same as the median reaction time
(484 ms), a reminder of question 6.

**17.** The same window and channel make the comparison about the conditions and nothing
else; a different window would add the time course of the ERP to the difference. Peak
amplitude is biased by the number of trials: the fewer the trials, the more noise, and
the maximum of a noisy curve is larger than the maximum of the true curve. So 80 oddballs
against 414 standards would make the oddball peak larger even with no real difference.
The mean amplitude over a window is not biased in this way, because the noise averages
towards zero rather than towards a maximum; it only gets more variable (Luck 2014,
Ch. 9). One more reason to prefer mean amplitudes, and windows chosen in advance.

---

## Part 4 · Spectra and time-frequency

![Spectra and time-frequency](../figures/ht_frequency.png)

**18.** Individual alpha frequency at Oz (centre of gravity, 7–13 Hz): 9.86 Hz on
average, SD 0.30, range 9.42 to 10.32 Hz; the highest peak gives 9.80 Hz `[iaf]`. Alpha
stands 8.1 dB above its neighbours on average (3–6 and 15–25 Hz), but the range is wide,
from −0.6 to 13.9 dB: sub-005 has essentially no alpha peak even with the eyes closed
(−0.6 dB), and sub-006 and sub-008 only a small one (1.9 dB).
That happens in a minority of healthy adults, and it is the reason the centre of gravity
needs a check by eye: in a flat spectrum it still returns a number, about the middle of
the band, which means nothing.

**19.** Theta (4–7 Hz, 150–400 ms), oddball vs standard `[tf]`:

| | theta ERSP (dB) | t(9), p | theta ITC | t(9), p |
|---|---|---|---|---|
| Fz | +2.57 vs +0.24 | 5.71, 0.00029 | 0.30 vs 0.18 | 4.36, 0.0018 |
| Cz | +2.91 vs +0.79 | 5.51, 0.00037 | 0.26 vs 0.21 | 1.17, 0.27 |
| Pz | +0.60 vs +0.22 | 0.78, 0.46 | 0.25 vs 0.10 | 6.06, 0.00019 |

The oddball raises fronto-central theta power by about 2 dB, and at Fz and Pz the phase
becomes more consistent across trials. ITC near 0.3 means the theta response is partly
phase-locked: some of the extra power is simply the ERP (the N1, the P3a/P3b slopes)
seen through a 4–7 Hz filter. How you'd know for sure: subtract each person's average ERP
from every trial and compute ERSP again. What survives is *induced* (non-phase-locked)
power; what disappears was evoked (Course 4). ERSP alone can't tell the two apart.

**20.** Yes. Alpha (8–12 Hz, 400–800 ms): Fz −2.35 vs −0.00 dB (t(9) = −3.43, p = 0.0075),
Cz −2.15 vs −0.09 (t(9) = −3.70, p = 0.0049), Pz −2.70 vs +0.07 (t(9) = −3.57, p = 0.0061)
`[tf]`. After standards alpha hardly moves; after oddballs it drops by 2 to 3 dB over the
whole midline. Part of that drop is the key press: movement itself desynchronises the
8–12 Hz mu rhythm and beta over central sites. The noise condition, without a response,
would tell you how much is left without it.

**21.** Three ways, all from the 1-second rhythm:

1. *The previous trial is in the baseline.* −300 to 0 ms is 700 ms after the previous
   tone, when its alpha decrease and its late slow waves are still going. And the previous
   trial differs between conditions: in sub-001, 111 of 113 oddballs and all 112 noise
   bursts follow a standard, while 223 of the 521 standards (43 %) follow a rare tone.
   So the baselines differ, and a baseline difference turns into a dB difference
   everywhere after it.
2. *The next trial is in the late window.* The next tone arrives at about 1000 ms. A
   wavelet centred at 800 ms is about 1.1 s long at 3 Hz and about 450 ms at 8 Hz
   (3.6 cycles), so its right half reaches to about 1350 ms and 1025 ms and picks up the
   start of the next response.
3. *Temporal smearing at low frequencies.* Even the baseline estimate at −300 ms is made
   from a window that reaches back to about −850 ms at 3 Hz, close to the previous tone.

The window most at risk is the alpha window, 400–800 ms, because its end is the closest
to the next stimulus, and the theta values at the lowest frequencies are the most smeared.
A safer design would use a longer, jittered interval, or a baseline from a pre-stimulus
period known to be quiet.

**22.** −441 ms `[tf]`. Each estimate comes from a wavelet window centred on that time
point, and the window has to fit inside the epoch. At the lowest frequency, 3 cycles of
3 Hz last 1 s, and EEGLAB uses about 1.1 s at this sampling rate, so the first centre that
fits is about half a window after −1000 ms. For the same reason the last time point is
941 ms, not 1500. With a −300 to 0 ms baseline that's fine; with a −500 ms baseline it
wouldn't be.

---

## Part 5 · Components and sources

![Components of sub-001](../figures/ht_components.png)

After cleaning, sub-001's ICA has 56 components learned from 57 channels; components 2
and 5 (eye) were removed, so 54 are kept `[dip]`.

**23.** 15 of the 54 kept components have a dipole with residual variance under 15 %, and
7 of those also have an ICLabel Brain probability of at least 0.5 `[dip]`. That's fewer
than in Course 5, and it's worth knowing why: positions here come from a template (no
digitised electrodes), 7 channels were bad and left out of the ICA, and many of this
dataset's channels are noisy, so fewer maps look like the projection of one patch of
cortex.

**24.** Ranked by resting alpha (8–12 Hz against 3–6 and 15–25 Hz) among those 7 `[dip]`:

| component | alpha | Brain | RV | dipole (MNI, mm) | nearest cortex |
|---|---|---|---|---|---|
| IC3 | +10.4 dB | 0.99 | 9.9 % | −25 −31 22 | deep, left; nearest vertex has no atlas label |
| IC6 | +10.0 dB | 0.60 | 8.2 % | 8 −103 −12 | lateral occipital, right |
| IC1 | +8.4 dB | 1.00 | 2.1 % | 9 −51 7 | lingual gyrus, right |
| IC4 | +8.1 dB | 0.99 | 2.2 % | 26 −54 32 | precuneus, right |

Three of the four sit where eyes-closed alpha is expected: occipital cortex, the lingual
gyrus and the precuneus. The strongest, IC3, has a broad posterior map and a dipole deep
in the left hemisphere, in the white matter. As in Course 5, a broad map is what an
extended or bilateral source looks like, and a single dipole fitted to it lands deep
between the real generators; don't read IC3 as a white-matter source. Its RV of 9.9 % is
also the highest of the four.

**25.** Percent variance of the oddball ERP (all channels, 300–500 ms) explained by each
kept component on its own `[pvaf]`:

| component | pvaf | Brain | RV | dipole |
|---|---|---|---|---|
| IC3 | 52.8 % | 0.99 | 9.9 % | deep, left (as above) |
| IC7 | 29.1 % | 0.94 | 5.6 % | precuneus, right |
| IC4 | 14.9 % | 0.99 | 2.2 % | precuneus, right |
| IC8 | 7.4 % | 0.22 | 12.3 % | pars opercularis, right |

The three components that matter are brain components with posterior, parietal dipoles,
which is where P3b models put its main generators (Polich 2007). The values add up to
more than 100 %: ICA components are independent, not orthogonal, so their projections
overlap and pvaf is not a partition. Two cautions: this is one person, and IC3 is both the
strongest alpha component and the biggest contributor to the P3b. That can mean that the
same posterior network does both, or that one component has absorbed two sources; one
dataset can't tell you which.

**26.** A component map is, by construction, the projection of one source pattern with a
fixed shape: if that source is a compact patch of cortex, one dipole explains it well
(low RV). The channel ERP is the sum of many components, each with its own time course,
so its map changes from moment to moment and at any time point mixes several generators.
No single fixed dipole can explain that. This is the main reason EEGLAB fits dipoles to
component maps and not to channel data (Delorme et al. 2012; Course 5).

---

## Part 6 · The group

**27.** Paired. Every person heard all three kinds of tone, so the comparison is within
person, and EEGLAB's STUDY design marks the variable `pairing on` `[study]`. For two
levels the test is a paired t-test on each person's difference; the permutation version
flips the sign of each person's difference at random. With 10 people there are only
2¹⁰ = 1024 possible sign patterns, which is why I used 1000 permutations (FieldTrip warns
when you ask for more than exist), and the smallest p you can get is about 0.001.

**28.** Over 64 channels × 0–800 ms, cluster-based permutation, 1000 permutations
`[clust]`:

| contrast | sign | p | time | channels | mean difference |
|---|---|---|---|---|---|
| oddball vs standard | oddball more positive | 0.003 | 74–797 ms | 30 | +3.13 µV |
| oddball vs standard | oddball more negative | 0.009 | 316–797 ms | 27 | −3.62 µV |
| noise vs standard | noise more positive | 0.001 | 109–785 ms | 28 | +1.71 µV |
| noise vs standard | noise more negative | 0.008 | 195–496 ms | 20 | −2.28 µV |

Both rare tones differ from the standard. As in Course 6, read each positive and negative
pair together: with an average reference the channels sum to zero, so a posterior
positivity has to come with a negativity somewhere else. Each pair is one topography, not
two effects. The oddball pair is the parietal P3b with its frontal counterpart; the noise
pair is shorter on the negative side and more central on the positive side.

**29.** No. The cluster test controls the error rate for one statement: "somewhere in
this cluster the conditions differ". It does not test each point, so the first time
point of a cluster isn't an onset estimate; noise at the edges and the threshold you
chose move the edges around (Sassenhagen & Draschkow 2019; Maris & Oostenveld 2007). Our
own result shows it: the oddball cluster starts at 74 ms, before any P3 could exist, and
the noise cluster at 109 ms. Those first points tell you the cluster grew from an early
difference, maybe an N1 change or noise, not that the P3b starts at 74 ms. For onset
you need a method built for it, such as jackknifed fractional-area latency (question 16
is a start).

**30.** One possible paragraph:

> Three participants were excluded before analysis according to the pre-set rule (one
> 95-s recording; two with more than 20 % bad channels), leaving n = 10. Rare targets
> elicited a larger positivity than standards at Pz between 300 and 500 ms (3.24 vs
> −2.71 µV, paired t(9) = 6.17, p = .0002, d<sub>z</sub> = 1.95, 95 % CI of the
> difference 3.76–8.12 µV). Task-irrelevant noise bursts elicited a positivity that was
> smaller and more anterior: FCz 250–350 ms, 2.49 vs 0.55 µV (t(9) = 2.21, p = .054,
> d<sub>z</sub> = 0.70), and the fronto-posterior distribution of the two effects differed
> (FCz − Pz, t(9) = 5.21, p = .0006). The noise effect peaked earlier than the target
> effect (50 % area latency 357 vs 476 ms, t(9) = −5.69, p = .0003). Cluster-based
> permutation tests over all channels and 0–800 ms (1000 permutations) confirmed
> differences from the standard for both rare stimuli (all cluster p ≤ .009); we make no
> claim about the onset or the exact extent of these effects.

What makes it good: the exclusions and the n come first, every test has its statistic,
its p, an effect size and (for the main one) a CI, the non-significant P3a test is
reported as it is rather than hidden, and the cluster result is described without the
claims it can't support.

---

## References

- Delorme, A. (2020). EEG data from an auditory oddball task. OpenNeuro ds003061.
  doi:10.18112/openneuro.ds003061.v1.1.2
- Delorme, A., Palmer, J., Onton, J., Oostenveld, R., & Makeig, S. (2012). Independent EEG
  sources are dipolar. *PLoS ONE*, 7(2), e30135.
- Luck, S. J. (2014). *An introduction to the event-related potential technique* (2nd
  ed.). MIT Press.
- Maris, E., & Oostenveld, R. (2007). Nonparametric statistical testing of EEG- and
  MEG-data. *Journal of Neuroscience Methods*, 164(1), 177–190.
- McCarthy, G., & Wood, C. C. (1985). Scalp distributions of event-related potentials: an
  ambiguity associated with analysis of variance models. *Electroencephalography and
  Clinical Neurophysiology*, 62(3), 203–208.
- Polich, J. (2007). Updating P300: an integrative theory of P3a and P3b. *Clinical
  Neurophysiology*, 118(10), 2128–2148.
- Sassenhagen, J., & Draschkow, D. (2019). Cluster-based permutation tests of MEG/EEG
  data do not establish significance of effect latency or location. *Psychophysiology*,
  56(6), e13335.
- Tanner, D., Morgan-Short, K., & Luck, S. J. (2015). How inappropriate high-pass filters
  can produce artifactual effects and incorrect conclusions in ERP studies of language
  and cognition. *Psychophysiology*, 52(8), 997–1009.
- Winkler, I., Debener, S., Müller, K.-R., & Tangermann, M. (2015). On the influence of
  high-pass filtering on ICA-based artifact reduction in EEG-ERP. *EMBC 2015*, 4101–4105.

[Back to the test](../README.md) · [Questions](../questions.md)
