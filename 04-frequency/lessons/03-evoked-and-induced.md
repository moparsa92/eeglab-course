# Lesson 3 · Evoked and induced activity

Lesson 2 found a theta increase at Cz right after the target. Is that the ERP, seen through
a wavelet, or a rhythm that the target switches on at a different phase in every trial?
The two are different things in the brain, and a time-frequency plot of total power can't
tell them apart. This lesson splits total power into an evoked and an induced part and
shows when the split can be trusted.

⏱ about 30 minutes · previous: [Lesson 2](02-time-frequency-ersp-itc.md) · next: [Lesson 4](04-mu-beta-erd-ers.md)

---

## Step 1 · Two kinds of event-related activity

- **Evoked** activity has the same time course, and so the same phase, in every trial.
  It survives averaging. The ERP is evoked activity.
- **Induced** activity is also caused by the event, but its phase varies from trial to
  trial. It cancels in the average and is invisible in the ERP, but its power is still
  there in each trial (Tallon-Baudry & Bertrand, 1999).

A simulation makes the difference concrete. Each of 60 trials has a 6 Hz burst at the same
phase (evoked), a 20 Hz burst at a random phase (induced), and noise:

![Evoked and induced activity, simulated](../figures/c4_evoked_induced.png)

Panel B is the average: only the 6 Hz burst is left. Panel C is total power: both bursts.
Panel D is the ITC: only the 6 Hz burst, because only its phase is consistent. Panels E
and F come next.

## Step 2 · Splitting total power

Write $\bar x(t) = \frac{1}{N}\sum_k x_k(t)$ for the ERP and $r_k(t) = x_k(t) - \bar x(t)$ for
what is left of trial $k$ after the ERP is removed. Three powers:

$$\underbrace{\frac{1}{N}\sum_{k} |F[x_k]|^2}_{\text{total}} \qquad \underbrace{\big|F[\bar x]\big|^2}_{\text{evoked}} \qquad \underbrace{\frac{1}{N}\sum_{k} |F[r_k]|^2}_{\text{induced}}$$

where $F[\cdot]$ is the wavelet transform at one frequency and time. Because the transform
is linear, $F[x_k] = F[\bar x] + F[r_k]$, and expanding the square gives

$$\frac{1}{N}\sum_k |F[x_k]|^2 = |F[\bar x]|^2 + \frac{1}{N}\sum_k |F[r_k]|^2 + 2\,\mathrm{Re}\Big(F[\bar x]^{*}\,\frac{1}{N}\sum_k F[r_k]\Big)$$

The residuals average to zero by construction, so the last term vanishes and

$$\text{total} = \text{evoked} + \text{induced}$$

exactly, at every frequency and time. Computing the induced part is one line: subtract the
ERP from every trial, then run the same time-frequency transform.

In the simulation (panel E) subtracting the ERP removes the 6 Hz burst and leaves the 20 Hz
burst untouched. Panel F shows it as spectra: at 150 to 350 ms the total power is up by
about 14 dB at 6 Hz, the induced power by almost nothing; at 400 to 700 ms total and
induced are the same.

## Step 3 · The real data

```matlab
cz = find(strcmp({T.chanlocs.labels}, 'Cz'));
x  = double(squeeze(T.data(cz, :, :)));                   % time x trials
xi = x - mean(x, 2);                                      % remove the ERP from every trial
opt = {'freqs', [4 40], 'nfreqs', 37, 'timesout', 200, 'baseline', [-700 -200], ...
       'plotersp', 'off', 'plotitc', 'off', 'verbose', 'off'};
[ersp, ~, ~, tms, frq] = newtimef(x,  T.pnts, [T.xmin T.xmax]*1000, T.srate, [3 0.8], opt{:});
erspi                  = newtimef(xi, T.pnts, [T.xmin T.xmax]*1000, T.srate, [3 0.8], opt{:});
th = frq >= 4 & frq <= 7;  w = tms >= 100 & tms <= 300;
fprintf('theta: total %+.2f dB, induced %+.2f dB\n', mean(ersp(th, w), 'all'), mean(erspi(th, w), 'all'));
```

The EEGLAB menus have no button for this; it is the one step of this course that needs
code. Look again at the middle column of the Lesson 2 figure:

![ERSP, induced ERSP and ITC at Cz and C4](../figures/c4_ersp_itc.png)

The total (left) and induced (middle) ERSPs look almost the same. The numbers:

| Channel | Band, window | Total | Induced | ITC in the same cells |
|---|---|---|---|---|
| Cz | theta 4–7 Hz, 100–300 ms | +1.45 dB | +1.42 dB | 0.09 |
| FCz | theta 4–7 Hz, 100–300 ms | +1.45 dB | +1.48 dB | 0.08 |
| Pz | theta 4–7 Hz, 100–300 ms | +1.51 dB | +1.34 dB | 0.19 |
| C4 | theta 4–7 Hz, 100–300 ms | +1.20 dB | +1.01 dB | 0.22 |
| C4 | alpha 8–12 Hz, 300–600 ms | −4.06 dB | −4.11 dB | |
| Cz | alpha 8–12 Hz, 300–600 ms | −0.72 dB | −0.78 dB | |

At Cz and FCz the early theta increase is induced: removing the ERP doesn't change it, and
the ITC in the same cells is at its chance level (0.09 for 100 trials, Lesson 2). At Pz and
C4, where the ITC is higher, part of the theta increase goes away with the ERP: that part
was evoked. The alpha decrease is induced too, as expected: since total = evoked + induced
and neither part can be negative, a drop of total power below the baseline has to come
from the induced part.

Why is the evoked part so small here? Because the ERP of this participant is small (the N1
was about −1 µV in Course 3) compared with ongoing theta in single trials. Evoked power is
the squared amplitude of the ERP at that frequency; induced power is the average squared
amplitude of everything else. A 1 µV ERP contributes little next to several µV of ongoing
rhythm.

## Step 4 · When the split misleads

Subtracting the ERP removes evoked activity only if it is *identical* in every trial. If a
component varies in latency or amplitude from trial to trial, the average is a smeared
version of it, and what doesn't match the average stays in the residuals and is counted as
"induced" (Truccolo et al., 2002). Course 3 showed exactly this for the P3: in the ERP image,
it follows the reaction time, which varied from 196 to 702 ms. Part of the "induced" power
in the P3 window is therefore a P3 that moves with the response.

Two consequences:

- **Induced is an upper bound** on non-phase-locked activity, not a pure measure of it.
- **Use ITC as a second check.** A region with high ITC is phase locked, whatever the
  induced ERSP says. A region with ITC at chance and an unchanged induced ERSP, such as the
  early theta at Cz, is the clear case.

A cleaner alternative, when trial latencies are known, is to align the trials on the
response (Course 3, Lesson 3) or to model the variable latency, but that is beyond this
course.

## Check

- You can say in one sentence what makes activity evoked or induced
- You can show why total = evoked + induced holds exactly
- You know why an ERSP decrease can never be evoked
- You can explain how latency jitter makes evoked activity look induced
- You can use ITC to decide whether a power change is phase locked
