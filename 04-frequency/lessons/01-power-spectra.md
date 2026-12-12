# Lesson 1 · Power spectra: what rhythms are in the recording

Course 3 looked at the voltage over time. This lesson asks a different question about the
same recording: how much of the signal sits at each frequency? The answer is the power
spectrum. It is the first thing I compute on any new dataset, because it shows in one plot
the brain's rhythms, the 1/f background under them, and channels that are doing something
odd.

⏱ about 40 minutes · next: [Lesson 2](02-time-frequency-ersp-itc.md)

---

## The data

We continue with the recording from Course 3: participant `sub-AB10` of OpenNeuro
[ds003690](https://openneuro.org/datasets/ds003690), both runs of the cued reaction time
task, cleaned in Course 3 Lesson 1 (61 EEG channels at 250 Hz, average reference, high-pass
at 0.05 Hz, line noise removed with Zapline-plus, eye and muscle components removed).
If you ran Course 3, the file is already in your derivatives folder:

```matlab
dv = 'D:\eeg-courses-data\derivatives';
A  = pop_loadset('filename', 'sub-AB10_task-simpleRT_clean.set', 'filepath', dv);
```

If you didn't, the first section of [`course4_frequency.m`](../code/course4_frequency.m)
downloads the two runs and runs the Course 3 cleaning for you (about 3 minutes).

The data are continuous: about 17 minutes of a person sitting, waiting for tones and pressing
a key. That is fine for a spectrum. It describes the recording as a whole, not a response
to an event.

## Step 1 · From time to frequency: the Fourier transform

Any signal of $N$ samples can be written exactly as a sum of $N$ sines and cosines at the
frequencies $f_k = k\,f_s/N$, where $f_s$ is the sampling rate. The discrete Fourier
transform (DFT) gives the weight of each one:

$$X(f_k) = \sum_{n=0}^{N-1} x(n)\, e^{-i 2\pi k n / N}, \qquad k = 0, 1, \dots, N-1$$

$X(f_k)$ is a complex number. Its magnitude $|X(f_k)|$ says how strong that frequency is;
its angle says where in its cycle it starts (the phase). A spectrum keeps only the
magnitude, squared. The **power spectral density** (PSD) of a segment is

$$\hat S(f_k) = \frac{2}{f_s \sum_n w(n)^2}\,\Big|\sum_{n=0}^{N-1} w(n)\,x(n)\,e^{-i2\pi kn/N}\Big|^2 \qquad \big[\mu V^2/\mathrm{Hz}\big]$$

where $w(n)$ is a window (next step) and the 2 folds the negative frequencies onto the
positive ones. The unit is µV² per Hz: power *density*, so that the value doesn't depend
on how finely you sample the frequency axis. Integrating the PSD over all frequencies gives
back the variance of the signal (Parseval's theorem). That is the sense in which a spectrum
"splits up" the signal's power.

Two numbers follow from the definition and are worth knowing by heart:

| | Formula | Here, 2 s segments at 250 Hz |
|---|---|---|
| frequency resolution (spacing of the bins) | $\Delta f = f_s / N = 1/T$ | 0.5 Hz |
| highest frequency (Nyquist) | $f_s / 2$ | 125 Hz |

Resolution depends only on the length $T$ of the segment, not on the sampling rate. A 1 s
segment can't tell 10 Hz from 10.5 Hz, however fast you sample.

## Step 2 · Windows and Welch's method

**Windows.** Cutting a segment out of a long recording is the same as multiplying it by a
rectangle. The sharp edges spread power from each frequency into its neighbours (spectral
leakage). A smooth taper that goes to zero at both ends, such as a Hann or Hamming window,
reduces the leakage at the cost of a slightly wider peak.

**Welch's method.** The PSD of one segment is very noisy: its standard deviation is about
as large as its mean, at every frequency, however long the segment is. Welch (1967) cut
the recording into $L$ overlapping segments, computed $\hat S_\ell(f)$ for each, and
averaged:

$$S(f) = \frac{1}{L}\sum_{\ell=1}^{L} \hat S_\ell(f)$$

Averaging $L$ independent estimates reduces the noise by about $\sqrt{L}$. So there is a
trade-off you choose with the segment length: long segments give fine resolution but few
segments to average; short segments give smooth spectra with coarse resolution. For EEG
rhythms 1 to 2 s segments are the usual choice. With 50 % overlap and a Hann window, the
overlapping halves are nearly independent, so you get almost twice as many segments for free.

![Welch spectra and the 1/f background](../figures/c4_spectra.png)

For the figures in this course I used 2 s Hann windows with 50 % overlap (0.5 Hz bins),
after removing 1 s on both sides of the boundary between the two runs. EEGLAB's own
spectrum (next step) uses 1 s Hamming windows without overlap by default, so its bins are
1 Hz wide. Both are Welch spectra; they differ only in these choices.

## Step 3 · Decibels and the 1/f background

The power at 2 Hz is about 100 times the power at 40 Hz. On a linear axis everything above
15 Hz would be a flat line at zero. So spectra are plotted in decibels:

$$S_{\mathrm{dB}}(f) = 10 \log_{10} \frac{S(f)}{1\ \mu V^2/\mathrm{Hz}}$$

+10 dB means 10 times the power, +3 dB about twice, −3 dB about half.

Panel B of the figure shows the same spectra on log-log axes. Outside the alpha peak they
fall on a nearly straight line, which means the background follows a power law,

$$S(f) \approx \frac{c}{f^{\,\chi}}, \qquad \log_{10} S = \log_{10} c - \chi \log_{10} f$$

The exponent $\chi$ is the negative slope of that line. At Pz, fitting 2 to 40 Hz without
7 to 14 Hz gives a slope of **−1.68**. This "aperiodic" part is not noise: it changes with
age and arousal, and it matters for interpretation. A change of power in a band can come
from the oscillation or from the background under it, and only separating the two tells
you which (Donoghue et al., 2020). Here, the alpha peak at Pz stands about 9 dB above the
background line at 10 Hz (at Oz about 12 dB). That height above the background is the
oscillation.

## Step 4 · The spectrum in EEGLAB

The dataset holds two EOG channels next to the 61 EEG channels. Remove them first so
they don't enter the plot: **Edit → Select data**, type `VEO HEO` in *Channel range*, tick
*on → remove these*, and save the result as a new dataset.

**Plot → Channel spectra and maps**

![Channel spectra dialog](../images/c4_01_spectopo_dialog.png)

1. The time range, in ms. EEGLAB fills in the whole recording. Leave it.
2. Frequencies to show as scalp maps: `6 10 20`.
3. The frequency range of the plot: `1 45`. Above 45 Hz there is little brain signal left
   after the cleaning, and line noise was at 50 Hz.

I also typed `'electrodes','off'` in the last field so the maps aren't covered in dots.

![Spectra of all channels with maps](../images/c4_10_spectopo.png)

Each coloured line is one channel. What I read from it:

1. **Alpha at 10 Hz.** A clear peak in every channel, highest over the back of the head,
   as the 10 Hz map shows. The strongest channels for 8 to 12 Hz are Oz, O1, CB1, PO8, PO6
   and CB2: the classic posterior alpha rhythm of someone awake and relaxed.
2. **One channel far above the rest from 20 Hz up: AF4.** Its power between 25 and 45 Hz is
   −2.5 dB, against a median of −15 dB over all channels: about 18 times more power. A broad,
   flat rise above 20 Hz on a frontal channel next to the eye is the signature of muscle
   activity (Muthukumaraswamy, 2013), probably from the forehead or the eye muscles. A
   brain rhythm would make a peak, not a plateau.

Two smaller things are worth noticing. The 20 Hz map is strongest at the front, which is
AF4 again, not brain. And at central channels there is a second, small peak near 22 Hz
(clearer in panel A of the figure above, at Cz). That is the sensorimotor beta rhythm. It
belongs to the mu rhythm of the motor cortex, which we look at in Lessons 2 and 4.

```matlab
eeg = find(strcmp({A.chanlocs.type}, 'EEG'));
AE  = pop_select(A, 'channel', eeg);                   % EEG channels only
figure; pop_spectopo(AE, 1, [0 AE.xmax*1000], 'EEG', 'freq', [6 10 20], ...
                     'freqrange', [1 45], 'electrodes', 'off');
```

### The same numbers from the command line

`spectopo` can return the spectra instead of only plotting them, but I prefer to compute
them myself with `pwelch` so that every choice is visible:

```matlab
X  = double(AE.data);  fs = AE.srate;
b  = round([AE.event(strcmp({AE.event.type}, 'boundary')).latency]);
keep = true(1, size(X, 2));
for k = b, keep(max(1, k - fs):min(end, k + fs)) = false; end   % 1 s around the run boundary
nw = 2 * fs;                                                     % 2 s windows -> 0.5 Hz bins
[Pxx, f] = pwelch(X(:, keep)', hann(nw), nw/2, nw, fs);          % Hann, 50 % overlap
Pxx = Pxx';                                                      % channels x frequencies, uV^2/Hz
lab = {AE.chanlocs.labels};
p   = Pxx(strcmp(lab, 'Oz'), :);  a = f >= 7 & f <= 13;  fa = f(a);
[pk, k] = max(p(a));
fprintf('Oz alpha peak %.1f Hz, %.2f uV^2/Hz (%.1f dB)\n', fa(k), pk, 10*log10(pk));
g  = f >= 2 & f <= 40 & ~(f >= 7 & f <= 14);                     % 1/f fit without alpha
pp = polyfit(log10(f(g)), log10(Pxx(strcmp(lab, 'Pz'), g))', 1);
fprintf('Pz slope %.2f\n', pp(1));
```

Removing the samples around the boundary matters: the two runs were joined end to end, and
the jump between them would otherwise add power at every frequency in the windows that
cross it.

## What these data show

| Channel | Alpha peak | Power at the peak | 25–45 Hz |
|---|---|---|---|
| Oz | 10.0 Hz | 5.24 µV²/Hz (7.2 dB) | −14.5 dB |
| O1 | 10.0 Hz | 3.77 µV²/Hz (5.8 dB) | −13.8 dB |
| Pz | 10.0 Hz | 0.77 µV²/Hz (−1.1 dB) | −19.2 dB |
| Cz | 10.5 Hz | 0.72 µV²/Hz (−1.4 dB) | −19.1 dB |
| C3 | 11.0 Hz | 0.96 µV²/Hz (−0.2 dB) | −15.8 dB |
| C4 | 11.0 Hz | 2.30 µV²/Hz (3.6 dB) | −13.7 dB |
| AF4 | 10.0 Hz | 1.97 µV²/Hz (2.9 dB) | **−2.5 dB** |

The central channels peak half a hertz to one hertz higher than the occipital ones. That
fits two different rhythms: occipital alpha near 10 Hz and the central mu rhythm, which
often runs a little faster (Pfurtscheller & Lopes da Silva, 1999). One person isn't enough to
claim it, but it is the first hint that the 10 Hz power at C3 and C4 is not just occipital
alpha spreading forward. Lesson 2 gives a better test: mu should drop when the person moves.

What to do about AF4? For this course nothing: none of the measures uses it, and the
average reference spreads only 1/61 of its muscle activity to the other channels. If a
study used frontal channels at high frequencies, I would interpolate it (Course 2,
Lesson 5, step 12) or remove the muscle components again with a stricter threshold.

## Check

- You can explain why a 2 s window gives 0.5 Hz bins, and why that doesn't depend on the
  sampling rate
- You know why Welch averages many short segments instead of using one long one
- You can read +10 dB as "10 times the power"
- You can tell a muscle plateau from a brain rhythm on a spectrum
- You can say what the slope of the log-log spectrum is, and why a change in band power
  is not always a change in the oscillation
