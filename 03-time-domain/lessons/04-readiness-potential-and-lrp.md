# Lesson 4 · The readiness potential and the LRP

When you decide to move, the motor areas start getting ready well before the movement. In
the EEG this shows up as a slow negativity over the top of the head that builds for a
second or more before the movement: the **readiness potential** (RP, or
Bereitschaftspotential; Kornhuber & Deecke, 1965). Its last few hundred milliseconds are
stronger over the hemisphere opposite the moving hand, and a simple subtraction pulls that
part out: the **lateralized readiness potential** (LRP; Coles, 1989).

This lesson uses a second dataset, because the RP needs movements that nothing triggers.
It also comes with a limitation that I will show, not hide: the data were high-pass
filtered at 0.5 Hz before they were shared, and Lesson 3 already showed what that does to
slow waves.

⏱ about 45 minutes · previous: [Lesson 3](03-cue-and-cnv.md) · next: [Lesson 5](05-script-and-summary.md)

---

## The task and the data

![The finger-tapping task](../figures/task-finger-tapping.png)

Wairagkar (2017), University of Reading, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
14 healthy people (12 right-handed). In each trial a screen says "right", "left" or
"rest" for 10 s. In a tap trial, the person taps the index finger of that hand once, at a
moment they choose, and they were asked not to tap right away. A sensor in the tapping
device marks the tap.

| | |
|---|---|
| System | TruScan Deymed, 19 channels (10-20 system) |
| Sampling rate | 1024 Hz |
| Reference, ground | FCz, FPz |
| Trials | 6 s each, −3 to +3 s around the tap; rest: the last 6 s of a rest period |
| Already done by the authors | DC removal, **0.5 Hz high-pass**, 50 Hz notch, 60 Hz low-pass, ICA artifact removal |
| Format | MATLAB cell array, 21 channels × 3 conditions × 40 trials; channels 20 and 21 are the tap sensors |

The authors' README says participant 2 has 35 trials per condition. When I loaded the
files, participant 6 also had fewer: 37. Always count what you load.

### Get the data

1. Download `EEG_finger_tapping_data.zip` (721 MB) and `README.pdf` from the
   [University of Reading Research Data Archive](https://researchdata.reading.ac.uk/117/)
   (doi:10.17864/1947.117).
2. Unzip it, for example to `D:\eeg-courses-data\reading_finger_tapping\data`. You get
   `Participant1.mat` to `Participant14.mat`.

```matlab
d = 'D:\eeg-courses-data\reading_finger_tapping';  if ~isfolder(d), mkdir(d); end
websave(fullfile(d, 'README.pdf'), 'https://researchdata.reading.ac.uk/117/1/README.pdf');
websave(fullfile(d, 'EEG_finger_tapping_data.zip'), 'https://researchdata.reading.ac.uk/117/2/EEG_finger_tapping_data.zip');
unzip(fullfile(d, 'EEG_finger_tapping_data.zip'), fullfile(d, 'data'));
```

The zip is large and the server can be slow (about 100 KB/s when I downloaded it). If
`websave` times out, a download manager or `curl -C -` in a terminal can resume where it
stopped.

## Step 1 · Check where the tap is

The README says the tap is at sample 3072 of 6144, the middle of the trial. Before trusting
that, I looked at the tap sensor: it reads 1 while the finger is up and 0 when it touches.
In every trial of participant 1, the first 0 is at sample **3073**. MATLAB counts from 1,
so sample 3073 is exactly 3 s after the start, t = 0. The rest trials never show a 0.

```matlab
S = load(fullfile(d, 'data', 'EEG_finger_tapping_data', 'Participant1.mat'));
C = S.Participant1;                                  % {channel, condition, trial}
on = cellfun(@(x) find(x == 0, 1), C(20, 1, :));    % right-hand sensor, right taps
[min(on) max(on)]                                    % 3073 3073
```

## Step 2 · Turn the files into EEGLAB datasets

These files are not in any format EEGLAB reads directly, so I wrote a small converter,
[`c3_reading2eeglab.m`](../code/c3_reading2eeglab.m). For one participant it:

1. stacks all trials into one channels × time × trials array and imports it with
   `pop_importdata`, with the epoch starting at −3 s;
2. adds one event at t = 0 in every epoch: `tap_right`, `tap_left` or `rest`;
3. names the channels with today's names (the README uses the old T3, T4, T5, T6, which
   are T7, T8, P7, P8) and looks up their standard positions, as in Lesson 1;
4. **brings the reference back** and re-references to the average.

The last point matters for the RP. The data were recorded against FCz, right next to Cz,
C3 and C4, where the RP is largest. A channel next to the reference records only the small
difference between itself and FCz, so the RP is strongly reduced at exactly those sites.
FCz itself is not in the file, because a reference channel is zero by definition. So I add
it back as a channel of zeros (its correct value with respect to itself), then compute the
average reference over all 20 channels. After that FCz has a real signal too.

$$v_c^{\text{avg}}(t) = v_c(t) - \frac{1}{20}\sum_{j=1}^{20} v_j(t), \qquad v_{\text{FCz}}(t) \equiv 0 \text{ before re-referencing}$$

The re-reference dialog has an option for this (box 2), but it needs the old reference
channel and its position stored in the dataset first, and this file has neither, so I do
it in code.

![Re-reference dialog](../images/c3_07_reref_dialog.png)

1. Average reference.
2. "Add old ref. channel back to the data": the GUI route for what the converter does.

```matlab
EEG = c3_reading2eeglab(fullfile(d, 'data', 'EEG_finger_tapping_data', 'Participant1.mat'));
EEG = pop_rmbase(EEG, [-3000 -2500]);
```

![Participant 1 in EEGLAB](../images/c3_30_reading_panel.png)

20 channels (19 plus FCz), 120 epochs of 6144 samples, average reference, positions present.

**Baseline.** I use −3 to −2.5 s, the earliest half-second in the trial. The RP is usually
said to start 1 to 2 s before a self-paced movement (Shibasaki & Hallett, 2006), so this
window should come before it. It's still a compromise: a 6 s trial gives no truly
"neutral" time far from the movement.

## Step 3 · Average per person, then across people

One person's 40 trials are not enough for a slow, small signal: the single-trial SD at Cz in
participant 1 is about 9 µV, against an RP of a few µV. So I average each person's trials
per condition, then average the 14 person-averages. The shaded bands below are ±1 standard
error **across the 14 people**, which is the right measure of uncertainty for a claim about
people in general.

```matlab
for p = 1:14
    E = c3_reading2eeglab(fullfile(d, 'data', 'EEG_finger_tapping_data', sprintf('Participant%d.mat', p)));
    E = pop_rmbase(E, [-3000 -2500]);
    cn = {'tap_right', 'rest', 'tap_left'};
    for c = 1:3
        ix = find(strcmp({E.epoch.eventtype}, cn{c}));
        G(:, :, c, p) = mean(E.data(:, :, ix), 3);            % channels x time x condition x person
    end
end
```

![Grand averages: RP, C3 and C4 by hand, LRP](../figures/c3_rp_lrp_grand.png)

The curves are low-passed at 10 Hz for display only; all numbers below come from unfiltered
averages. The yellow band is the −200 to 0 ms measurement window, chosen in advance as the
last part of the RP before the movement.

### A · The RP at Cz

Taps (right and left together) against rest, mean of −200 to 0 ms:

| | Tap − rest at Cz | SE | t(13) | People with a negative difference |
|---|---|---|---|---|
| −200 to 0 ms | **−1.88 µV** | 0.50 | −3.75 (p ≈ 0.002) | 12 of 14 |
| −1500 to −500 ms | **+1.60 µV** | 0.41 | | 3 of 14 |

The last 200 ms before the tap are clearly negative in almost everyone, and the negativity
keeps growing after the tap and peaks at about 100 ms. That late part is the motor
potential, when the movement command goes out (Shibasaki & Hallett, 2006). But the early
part of the RP, the slow ramp from 1 to 2 s before the tap, isn't there. Instead the tap
trials are *positive* from about −2 to −0.5 s. This is the wrong sign for an RP. Step 4
shows why.

### B · Contralateral against ipsilateral

| Mean −200 to 0 ms | C3 | C4 |
|---|---|---|
| Right-hand taps | **−1.58 µV** | −1.12 µV |
| Left-hand taps | −0.81 µV | **−2.79 µV** |

For each hand, the electrode over the opposite hemisphere is more negative. The left-hand
taps show it more clearly than the right.

### C · The LRP

$$\mathrm{LRP}(t) = \tfrac{1}{2}\Big[\big(C3 - C4\big)_{\text{right hand}} + \big(C4 - C3\big)_{\text{left hand}}\Big]$$

Each bracket is "opposite minus same side" for one hand. Anything that is the same for both
hands cancels: the symmetric part of the RP, the reference, eye movements, a general drift.
What is left is the preparation of one hand over the other. A negative LRP means the
correct hand is being prepared. Averaging the two hands also cancels any constant
difference between C3 and C4, such as a better electrode contact on one side (Coles, 1989;
Smulders & Miller, 2012).

| LRP, mean | Value | SE | t(13) | People negative |
|---|---|---|---|---|
| −200 to 0 ms | −1.22 µV | 0.46 | −2.67 (p ≈ 0.02) | 9 of 14 |

The LRP turns negative at about −200 ms and stays mostly negative until about +700 ms. In
self-paced movements the lateralized part usually begins several hundred milliseconds
before the movement (Shibasaki & Hallett, 2006); here it is visible only in the last few hundred milliseconds, and in 9 of 14
people, so it is weaker than the RP at Cz.

```matlab
c3 = find(strcmp(lab, 'C3'));  c4 = find(strcmp(lab, 'C4'));   % lab = {E.chanlocs.labels}
L  = 0.5 * ((G(c3, :, 1, :) - G(c4, :, 1, :)) + (G(c4, :, 3, :) - G(c3, :, 3, :)));
L  = squeeze(L);                                    % time x person
w  = t >= -200 & t <= 0;
lw = mean(L(w, :), 1);                              % one value per person
[~, p, ~, st] = ttest(lw);                          % one-sample t-test against 0
fprintf('LRP %.2f uV, t(%d) = %.2f, p = %.3f\n', mean(lw), st.df, st.tstat, p);
```

`ttest` comes with the Statistics and Machine Learning Toolbox. Course 6 does group
statistics properly; here the t-test is only a first check.

## Step 4 · What the 0.5 Hz high-pass did to the RP

I can't undo the authors' filter, but I can show what it does to a signal of known shape.
I built a simulated RP, a ramp that starts 1.5 s before the "tap", reaches −5 µV at the tap
and returns to zero over 0.5 s after it. I repeated it 30 times, 12 s apart, filtered the whole signal with EEGLAB's high-pass
filter at several settings, averaged trials 10 to 20 (far from both ends of the signal,
where a filter has no data on one side) and baseline-corrected exactly as above.

![Simulated RP after different high-pass filters](../figures/c3_highpass_simulation.png)

| High-pass (passband edge, −6 dB cutoff) | At the tap (true −5 µV) | At −1 s (true −0.56 µV) | Highest point before the tap |
|---|---|---|---|
| 0.1 Hz, 0.05 Hz | −4.97 µV | −0.53 µV | +0.02 µV |
| 0.5 Hz, 0.25 Hz | −3.24 µV | **+0.67 µV** | +0.79 µV |
| 1 Hz, 0.5 Hz | −2.18 µV | **+0.30 µV** | +0.34 µV |

With a cutoff of 0.25 to 0.5 Hz, the filter takes 35 to 56 % off the peak and, more
important, makes the early part of the ramp **positive**. The real data show the same
pattern: a positivity from −2 to −0.5 s, then a late negativity close to the tap. The
reason is the one from Lesson 3, $y = x - g * x$: the smoothed copy of the slow ramp that
the filter subtracts reaches back in time, before the ramp starts.

The README says "cut-off frequency 0.5 Hz" without the filter type or what "cut-off" means
(−3 dB or −6 dB), so the exact shape of the distortion can't be known. What is clear: with
this dataset you can study the **late** RP, the motor potential and the LRP, but not the
onset or the early slope of the RP. If those are your question, you need data recorded with
a high-pass of 0.1 Hz or lower, or with DC coupling.

```matlab
fs = 1024;  tr = zeros(1, 12 * fs);  on = 6 * fs;
tr(on - 1.5*fs + 1 : on) = -5 * ((1:1.5*fs) / (1.5*fs)).^2;     % ramp to -5 uV
tr(on + 1 : on + 0.5*fs) = linspace(-5, 0, 0.5*fs);              % return after the tap
X = eeg_emptyset;  X.data = repmat(tr, 1, 30);  X.srate = fs;  X.nbchan = 1;
X.pnts = numel(X.data);  X.trials = 1;  X.xmin = 0;  X = eeg_checkset(X);
Y = pop_eegfiltnew(X, 'locutoff', 0.5);                          % passband edge 0.5 Hz
y = reshape(Y.data, numel(tr), []);  y = mean(y(:, 10:20), 2)';  % trials away from the edges
y = y - mean(y(on - 3*fs + 1 : on - 2.5*fs));                     % same baseline as the data
```

## Check

- The tap is at sample 3073 (t = 0) in every trial, and FCz is restored before the average reference
- Cz, tap minus rest, −200 to 0 ms: about −1.9 µV, negative in 12 of 14 people
- For each hand, the opposite central electrode is more negative; LRP −200 to 0 ms about −1.2 µV
- You can explain why the early RP is missing here, and what the simulation shows
