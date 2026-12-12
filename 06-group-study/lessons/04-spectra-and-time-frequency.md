# Lesson 4 · Spectra and time-frequency in groups

Course 4 measured frequencies in one person: the alpha peak, the drop in alpha and beta
power after the target. This lesson asks the same questions of two groups. Three
measures, three different kinds of answer: the individual alpha frequency (no
difference), the slope of the spectrum (a hint, in the expected direction), and the
power drop after the go tone (a clear and consistent difference, with a caveat about
what it means).

⏱ about 50 minutes · previous: [Lesson 3](03-group-erp-statistics.md) · next: [Lesson 5](05-script-and-summary.md)

---

## Step 1 · The group spectra

The spectra were precomputed in Lesson 2: FFT of each cue epoch (−1 to 1.5 s), power
averaged over epochs, in dB. I use the cue epochs because there are 120 per person and
they contain no button press. They do contain the response to the cue tone, so this is
not a resting spectrum; for the comparisons below that is the same for both groups.

```matlab
[STUDY, spec, f] = std_readdata(STUDY, ALLEEG, 'channels', {'Oz'}, 'datatype', 'spec');
size(spec{1, 1})      % [311 12]: 0.4 to 125 Hz in 0.4 Hz steps x 12 young people, cue epochs
```

![Oz spectra and individual alpha frequency](../figures/c6_spectra_iaf.png)

Two differences are visible in A. The young group has a clear alpha peak near 10–11 Hz;
in the older group the peak is lower and broader. And above about 14 Hz the older
group's spectrum lies higher, by about 1.5–2 dB.

## Step 2 · Individual alpha frequency

The frequency of the alpha peak differs between people and slows in old age (Klimesch,
1999). A group average hides that, so each person gets their own **individual alpha
frequency** (IAF).

The simplest estimate, the frequency of the largest value between 7 and 13 Hz, is
fragile. Five of our 24 people have no clear peak, and their maximum falls on the edge
of the band (7.2 Hz). A more stable estimate is the **centre of gravity** of the power
in the band (Klimesch, 1999; Corcoran et al., 2018), computed on power, not dB:

$$\mathrm{IAF}_{\mathrm{CoG}} = \frac{\sum_{f=7}^{13} f \cdot P(f)}{\sum_{f=7}^{13} P(f)}, \qquad P(f) = 10^{\,S(f)/10}$$

```matlab
a = f >= 7 & f <= 13;  fa = f(a);
Pw  = 10.^(spec{1, g}(a, :) / 10);           % dB back to power
cog = sum(Pw .* fa(:)) ./ sum(Pw);           % one IAF per person
```

Young: 10.13 Hz (sd 0.53), Older: 9.95 Hz (sd 0.34), t(18.9) = 1.00, p = 0.33, d = 0.41
(B). The older group's IAF is 0.18 Hz lower on average, in the expected direction, but
far from significant. Two remarks. A centre of gravity over a fixed band is pulled
towards the band centre (10 Hz) when the peak is weak, which shrinks differences. And
our "older" group is 52 to 70 years old; the slowing of alpha is stronger later in life.

## Step 3 · The slope of the spectrum

Below and above the alpha peak, the EEG spectrum falls roughly as a power law,
$P(f) \propto f^{\,\beta}$, a straight line on log-log axes with slope $\beta$:

$$\log_{10} P(f) = \beta \log_{10} f + c$$

This **aperiodic** part of the spectrum is thought to reflect the balance of excitation
and inhibition in cortex. It becomes flatter (a less negative $\beta$) with age (Voytek
et al., 2015), which is one way the older group's spectrum can lie higher at high
frequencies. I fitted a line from 2 to 40 Hz to each person's spectrum, leaving out 6 to
14 Hz so the alpha peak doesn't bend the fit:

```matlab
fs = f >= 2 & f <= 40 & ~(f >= 6 & f <= 14);
b  = polyfit(log10(f(fs)), spec{1, g}(fs, s)' / 10, 1);    % dB/10 = log10 power
slope = b(1);
```

![Aperiodic slope](../figures/c6_aperiodic.png)

Young: −1.38 (sd 0.37), Older: −1.26 (sd 0.26), t(19.8) = −0.88, p = 0.39. Flatter in
the older group, as expected, but not significant with 12 people per group. Panel A also
shows the limit of a single straight line: the older group's spectrum has a broad bump
at 15–25 Hz, which lifts its fit. Methods that fit the peaks and the aperiodic part
together, such as specparam (formerly FOOOF; Donoghue et al., 2020), handle this
better.

## Step 4 · Time-frequency power after the go tone

As explained in Lesson 2, the ERSP is computed for each person with `newtimef`, with the
Course 4 settings: Morlet wavelets from 3 cycles at 4 Hz rising to 6 cycles at 40 Hz
(`[3 0.8]`), 37 frequencies, 200 time points, and the baseline set to −700 to −200 ms
before the go tone. One detail: our epochs start at −1000 ms, and the 4 Hz wavelet needs
418 ms on each side, so the output starts at −580 ms. The baseline actually used is
therefore **−580 to −200 ms** (Course 4 used longer epochs and got the full window). It
lies in the late foreperiod, when the person is waiting for the tone; the ERSP is the
change in dB from that state:

$$\mathrm{ERSP}(f, t) = 10 \log_{10} \frac{\frac{1}{N}\sum_k |F_k(f, t)|^2}{\frac{1}{N}\sum_k \overline{|F_k(f, t')|^2}_{\,t' \in \text{baseline}}}$$

```matlab
x = double(squeeze(E.data(strcmp({E.chanlocs.labels}, 'C4'), :, isgo)));   % time x trials
[ersp, ~, ~, tms, frq] = newtimef(x, E.pnts, [E.xmin E.xmax]*1000, E.srate, [3 0.8], ...
    'freqs', [4 40], 'nfreqs', 37, 'timesout', 200, 'baseline', [-700 -200], ...
    'plotersp', 'off', 'plotitc', 'off');
alpha = mean(ersp(frq >= 8 & frq <= 12, tms >= 300 & tms <= 600), 'all');    % one number per person
```

I did this for five channels (C3, C4, Cz, Pz, Oz), and for each took the mean in two
boxes, alpha 8–12 Hz and beta 15–25 Hz, both at 300–600 ms, the time of the press and
just after it.

![ERSP by group](../figures/c6_ersp_groups.png)

Both groups show the drop in alpha and beta power after the go tone that Course 4 found
in one person (A1, A2). In the older group it is clearly deeper. The t-map (A3, B3) is
positive, Young less negative than Older, over most frequencies after the go tone, not
only in the two boxes.

| 300–600 ms | Young (dB) | Older (dB) | Welch t (df) | p |
|---|---|---|---|---|
| C3 alpha | −1.59 | −2.94 | 2.60 (20.1) | 0.017 |
| C3 beta | −1.21 | −2.70 | 2.68 (17.5) | 0.015 |
| C4 alpha | −2.28 | −3.78 | 2.73 (21.7) | 0.012 |
| C4 beta | −1.71 | −3.10 | 3.44 (22.0) | 0.0023 |
| Cz alpha | −1.52 | −2.82 | 2.65 (22.0) | 0.015 |
| Cz beta | −1.09 | −2.40 | 3.15 (21.6) | 0.0048 |
| Pz alpha | −1.24 | −3.47 | 4.04 (21.7) | 0.0006 |
| Pz beta | −1.06 | −2.20 | 2.82 (21.5) | 0.010 |
| Oz alpha | −0.68 | −2.15 | 2.92 (20.8) | 0.0082 |
| Oz beta | −0.44 | −1.13 | 2.46 (22.0) | 0.022 |

Ten tests, so ten chances of a false positive. With FDR (q = 0.05) all ten pass: the
largest p, 0.022, is below its threshold $\frac{10}{10} \times 0.05$. With Bonferroni
($p < 0.005$) three pass: Pz alpha, C4 beta and Cz beta. Without the four flagged people
(Lesson 1) the picture is the same: all ten pass FDR, two pass Bonferroni, and Pz alpha
is again the strongest (p = 0.0006).

## Step 5 · What the ERSP difference means

The difference is consistent, but an ERSP in dB is a **ratio**: power after the tone
divided by power in each person's own baseline. A group difference in the ratio can
come from either side:

- **a larger drop after the tone** in older adults. In motor cortex this agrees with
  earlier work: older adults show stronger movement-related beta desynchronization
  (Rossiter et al., 2014). Here the window 300–600 ms contains the button press
  (median RT 320–350 ms), so part of the beta drop at C3, C4 and Cz is movement-related;
- **more power in the baseline** in older adults, for example because the young group
  already lowers its alpha and beta while waiting for the tone, so less is left to drop.

The ERSP alone cannot tell these apart. To separate them, compare the baseline power
itself between groups (in dB, not relative), and check how the result depends on the
baseline window. The spectra in Step 1 give one hint: the older group has more power
above 14 Hz in general, which would make a larger beta ratio possible. That makes this a
good open question for the hands-on test at the end of the series, not a finished
conclusion.

Note also that the effect at Oz and Pz is as strong as at C3 and C4. That fits a broad
drop in posterior alpha after an attended tone at least as well as a purely motor
explanation.

## Check yourself

1. Why is the IAF computed from power ($10^{S/10}$) and not from the dB values?
2. Five people had their maximum at 7.2 Hz. Why is that a problem for a peak-based IAF,
   and why does the centre of gravity handle it better?
3. An aperiodic slope of −1.26 versus −1.38: which group has relatively more
   high-frequency power?
4. With ten tests and Bonferroni, what is the threshold? With FDR, what is the threshold
   for the smallest p-value and for the largest?
5. Give two reasons why an older group could show a larger ERSP drop in dB.

<details><summary>Answers</summary>

1. dB is a log scale. A weighted mean of dB values would give a strong peak too little
   weight; the centre of gravity is defined on power.
2. A maximum at the band edge means no peak inside the band: the "IAF" is then just the
   edge. The centre of gravity uses the whole band and changes smoothly with the shape
   of the spectrum.
3. The older group: a less negative slope means power falls more slowly with frequency.
4. Bonferroni: 0.05 / 10 = 0.005. FDR: the smallest p is compared with
   $\frac{1}{10} \times 0.05 = 0.005$, the largest with $\frac{10}{10} \times 0.05 = 0.05$.
5. A larger decrease of power after the tone (for example stronger movement-related
   desynchronization), or higher power in the baseline period (for example less
   anticipatory desynchronization while waiting).

</details>

---

previous: [Lesson 3 · Group ERP statistics](03-group-erp-statistics.md) · next: [Lesson 5 · The whole course as one script](05-script-and-summary.md)
