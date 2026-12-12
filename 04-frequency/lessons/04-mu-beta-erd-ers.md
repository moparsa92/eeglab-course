# Lesson 4 · Mu and beta rhythms before and after a movement: ERD and ERS

The motor cortex has its own rhythms: the **mu rhythm** near 10 Hz and a **beta rhythm**
near 20 Hz, both strongest over C3 and C4. They are large when the body is still and drop
when a movement is prepared and made: **event-related desynchronization (ERD)**. After the
movement, beta comes back stronger than before for a second or so: **event-related
synchronization (ERS)**, or the beta rebound (Pfurtscheller & Lopes da Silva, 1999). This
lesson measures both in the 14 people of the finger-tapping data, with the classic ERD %
measure, and tests the effects across people.

⏱ about 45 minutes · previous: [Lesson 3](03-evoked-and-induced.md) · next: [Lesson 5](05-script-and-summary.md)

---

## The data

The finger-tapping data of Course 3, Lesson 4 (Wairagkar, 2017, CC BY 4.0): 14 people, each
tapping the right or left index finger once per trial at a moment they chose, plus rest
trials. Trials run from −3 to +3 s around the tap, at 1024 Hz. Course 3, Lesson 4 explains
how to download the zip and how [`c3_reading2eeglab.m`](../code/c3_reading2eeglab.m) turns a
participant into an EEGLAB dataset with FCz restored and an average reference. It is in the
`code` folder of this course too.

The authors' 0.5 Hz high-pass, which removed the early readiness potential in Course 3,
does not matter here: mu and beta are far above it.

Two things are different from Lessons 2 and 3:

- **Self-paced movements.** Nothing tells the person when to tap, so there is no stimulus
  response mixed into the result. What we see before t = 0 is preparation.
- **Rest trials.** They have the same length but no movement, so they show what happens
  in the same analysis when nothing happens.

## Step 1 · The ERD % measure

Pfurtscheller & Aranibar (1977) defined ERD as the percentage change of band power $A$ in
a time window relative to a reference interval $R$ before the event:

$$\mathrm{ERD\%} = \frac{A - R}{R} \times 100$$

Negative values are a power decrease (ERD), positive values an increase (ERS). It is the
same information as the ERSP of Lesson 2 in another unit:

$$\mathrm{ERD\%} = 100\,\big(10^{\,\mathrm{ERSP}/10} - 1\big), \qquad -3\ \mathrm{dB} \approx -50\,\%, \quad -1\ \mathrm{dB} \approx -21\,\%$$

Percent is the custom in motor ERD work, so I use it here. The steps for one person, one
channel and one condition:

1. Wavelet power $|F_k(f,t)|^2$ of every trial (absolute power, no baseline yet).
2. Average over the trials: $P(f,t)$.
3. Average over the frequencies of the band: mu 8–12 Hz, beta 15–30 Hz.
4. $R$ = mean over the reference interval, here **−2.5 to −1.5 s**.
5. ERD % at every time point, or as the mean over a window.

The order matters. Averaging power over trials before dividing (steps 2 then 4) is the
standard; dividing each trial by its own reference first is a different estimator, and it
is more sensitive to noisy trials (Grandchamp & Delorme, 2011).

**The reference interval** has to be inside the time-frequency output, which with 3-cycle
wavelets at 4 Hz ends about 0.4 s before each edge of the 6 s trial (−2.58 to +2.58 s),
and before the ERD starts. For self-paced movements mu ERD can start about 2 s before the
movement (Pfurtscheller & Lopes da Silva, 1999). In a 6 s trial a reference that is both
inside the output and clearly earlier than that doesn't exist. −2.5 to −1.5 s is the
best available; Step 4 checks how much it costs.

## Step 2 · The computation

For each person I resample to 256 Hz (the bands of interest are far below 128 Hz, and the
transform runs much faster), then run `newtimef` on C3, Cz and C4 for each condition,
with `'scale','abs'` and `'baseline',NaN` so that it returns plain power averaged over
trials.

```matlab
dd = 'D:\eeg-courses-data\reading_finger_tapping\data\EEG_finger_tapping_data';
cn = {'tap_right', 'rest', 'tap_left'};  chs = {'C3', 'Cz', 'C4'};  nP = 14;
for p = 1:nP
    E = c3_reading2eeglab(fullfile(dd, sprintf('Participant%d.mat', p)));
    E = pop_resample(E, 256);
    for c = 1:3
        ix = find(strcmp({E.epoch.eventtype}, cn{c}));            % this condition's trials
        for h = 1:3
            x = double(squeeze(E.data(strcmp({E.chanlocs.labels}, chs{h}), :, ix)));
            [P, ~, ~, tms, frq] = newtimef(x, E.pnts, [E.xmin E.xmax]*1000, E.srate, [3 0.8], ...
                'freqs', [4 40], 'nfreqs', 37, 'timesout', 300, 'baseline', NaN, 'scale', 'abs', ...
                'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off');
            if p == 1 && c == 1 && h == 1, POW = nan(numel(frq), numel(tms), 3, 3, nP); end
            POW(:, :, h, c, p) = P;                                % frequency x time, uV^2
        end
    end
end
ref = tms >= -2500 & tms <= -1500;  mu = frq >= 8 & frq <= 12;  be = frq >= 15 & frq <= 30;
erd = @(band, h, c, w) squeeze(100 * (mean(POW(band, w, h, c, :), [1 2]) ./ ...
                                      mean(POW(band, ref, h, c, :), [1 2]) - 1));   % one value per person
w = tms >= -500 & tms <= 500;
e = erd(be, 1, 1, w);                                              % beta, C3, right taps
[~, pv, ~, st] = ttest(e);
fprintf('beta C3 right taps: %+.1f%% (SE %.1f), t(13) = %.2f, p = %.3f, %d of 14 negative\n', ...
        mean(e), std(e)/sqrt(nP), st.tstat, pv, sum(e < 0));
```

EEGLAB warns that resampling epoched data is not recommended. The reason is the
anti-aliasing filter: run on each epoch separately, it distorts a few samples at both
ends. Those ends are 0.4 s outside the part of the epoch the transform returns, so here
the warning doesn't matter.

You can see the same thing for one person in the GUI. Load the converted dataset, open
**Plot → Time-frequency transforms → Channel time-frequency** as in Lesson 2, choose C3,
and type `-2500 -1500` as the baseline. The plot is in dB, and it mixes all three
conditions unless you first select one with **Edit → Select epochs or events**. The group
analysis needs the code.

## Step 3 · Results across 14 people

![Mu and beta ERD/ERS around the tap](../figures/c4_erd_reading.png)

Lines are the mean over 14 people, shaded bands ±1 standard error. The grey band is the
reference interval. The dashed line is C3 in the rest trials, computed the same way.

Mean ± SE over the 14 people, with a one-sample t-test against 0 (df = 13):

| Band | Window | Right taps, C3 | Right taps, C4 | Left taps, C3 | Left taps, C4 | Rest, C3 |
|---|---|---|---|---|---|---|
| mu | −1.5 to −0.5 s | **−15 ± 4 %**, t = −3.9, 11/14 < 0 | **−8 ± 3 %**, t = −2.5 | **−14 ± 4 %**, t = −3.4, 13/14 < 0 | **−14 ± 4 %**, t = −3.4 | −3 ± 4 % |
| mu | −0.5 to +0.5 s | −15 ± 9 % | −16 ± 8 % | −15 ± 11 % | −15 ± 10 % | +3 ± 6 % |
| beta | −0.5 to +0.5 s | **−23 ± 6 %**, t = −3.9, 12/14 < 0 | **−21 ± 4 %**, t = −5.5 | **−20 ± 7 %**, t = −3.0 | **−25 ± 6 %**, t = −4.3, 13/14 < 0 | +1 ± 3 % |
| beta | +1.0 to +2.5 s | **+20 ± 8 %**, t = +2.3, 11/14 > 0 | +10 ± 9 % | +10 ± 8 % | +13 ± 9 % | +1 ± 3 % |

Bold: p < 0.05, uncorrected. What I read from this:

1. **Beta ERD around the movement is clear and consistent.** Power drops by about a
   fifth to a quarter on both sides, for both hands, in 12 or 13 of 14 people. It starts
   about a second before the tap and is deepest just after it.
2. **Mu ERD starts earlier.** Already 1.5 to 0.5 s before the tap, mu is about 15 % down at
   C3, while beta is only about 6 to 12 % down in the same window. Around the tap itself, mu
   is still about 15 % down but varies much more between people, so it is no longer
   significant.
3. **The beta rebound.** After the tap beta rises above the reference (post-movement
   beta synchronization; Pfurtscheller et al., 1996), to +20 % at C3 after
   right-hand taps (p = 0.04, uncorrected). It is the most variable effect in the table, and
   only the C3 right-hand case reaches p < 0.05.
4. **Rest trials stay near zero.** The same analysis with no movement gives nothing. That
   rules out the analysis itself (edges, the reference choice) as the source of the effects.

## Step 4 · Two things the data don't show, and why

**No clear lateralization.** The textbook pattern is that ERD before a movement starts
over the opposite hemisphere and becomes bilateral at movement onset (Pfurtscheller &
Lopes da Silva, 1999). Here the contralateral-minus-ipsilateral ERD, averaged over both
hands, is +0.5 ± 3.3 % for mu and −3.1 ± 1.9 % for beta in the −0.5 to +0.5 s window,
neither different from 0 (t(13) = 0.14 and −1.61). The clearest asymmetry in the table is mu before right-hand taps, −15 % at C3 against −8 % at C4. Possible
reasons: a single finger tap is a small movement with a bilateral ERD; the average
reference over only 20 channels mixes C3 and C4 more than a dense montage does; and 40
trials per person is few for band power. I wouldn't conclude that there is no lateralization,
only that these data don't show it reliably.

**The reference interval is not quiet.** I can check this with the rest trials. If I use
the mean power of the *rest* trials as the reference instead, the tap trials' own reference
interval (−2.5 to −1.5 s) is already below it in mu: by 5 % (C3, right taps) to 14 % (C4,
left taps). The ERD has started, or the person is already attending to the coming tap,
within the interval I called the reference. Against the rest trials, mu ERD from −0.5 to
+0.5 s is −17 to −31 % instead of about −15 %. So the numbers in the table are
**underestimates**: they show the change from an already reduced state.

Using rest trials as the reference has its own assumption, that the overall state is the
same in rest and tap trials. Neither choice is perfect; what matters is to say which one
you used, and why. The same holds for the target-locked analysis in Lesson 2, whose
baseline sat in the waiting period after the cue.

## Check

- You can compute ERD % from power, and convert between ERD % and dB
- You know why power is averaged over trials before dividing by the reference
- You can explain why rest trials are a useful control here
- You can describe the time course: mu ERD early, beta ERD around the tap, beta rebound
  after it
- You can say why the expected lateralization may not appear, and why the ERD values are
  underestimates
