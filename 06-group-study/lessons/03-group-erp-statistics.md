# Lesson 3 · Group ERP statistics: from one window to cluster-based permutation

Here the group question gets an answer. I start with the classic test: one channel, one
time window, one number per person. Then I test every time point and show why that
produces false positives, and how EEGLAB's corrections (FDR, permutation) deal with them.
Last comes the method most EEG papers now use for "where and when do the groups
differ?", cluster-based permutation over channels and time, first by hand on one channel
and then with FieldTrip on all 61. The results change in an interesting way when the
four people with blinks left (Lesson 1) are set aside.

⏱ about 70 minutes · previous: [Lesson 2](02-study-and-design.md) · next: [Lesson 4](04-spectra-and-time-frequency.md)

---

## Step 1 · One window, one number per person

Course 3 measured the P3 at Pz. For each person I take the mean amplitude in a window
(cue: 300–600 ms; go: 250–450 ms, around the go-P3 peak) and compare the two groups.

The groups may differ in variance (the older group's values spread more in several
measures), so I use **Welch's t-test**, which doesn't assume equal variances:

$$t = \frac{\bar y_Y - \bar y_O}{\sqrt{s_Y^2/n_Y + s_O^2/n_O}}, \qquad
\nu = \frac{\left(s_Y^2/n_Y + s_O^2/n_O\right)^2}{\dfrac{(s_Y^2/n_Y)^2}{n_Y-1} + \dfrac{(s_O^2/n_O)^2}{n_O-1}}$$

A p-value alone says little, so I also report the size of the difference. **Cohen's d**
puts it in units of the spread between people, and the **95 % confidence interval**
gives it in µV:

$$d = \frac{\bar y_Y - \bar y_O}{s_p}, \quad s_p = \sqrt{\frac{(n_Y-1)s_Y^2 + (n_O-1)s_O^2}{n_Y+n_O-2}}, \qquad
\mathrm{CI}_{95} = (\bar y_Y - \bar y_O) \pm t_{0.975,\nu}\sqrt{s_Y^2/n_Y + s_O^2/n_O}$$

```matlab
[STUDY, erp, t] = std_readdata(STUDY, ALLEEG, 'channels', {'Pz'}, 'datatype', 'erp');
w = t >= 250 & t <= 450;
y = mean(erp{2, 1}(w, :), 1);  a = mean(erp{2, 2}(w, :), 1);     % go: Young, Older
[~, p, ci, st] = ttest2(y, a, 'vartype', 'unequal');              % Welch
d = (mean(y) - mean(a)) / sqrt((var(y) + var(a)) / 2);            % equal n: same as s_p
```

![Group ERPs at Pz](../figures/c6_group_erp.png)

| Pz | Young, mean (sd) | Older, mean (sd) | Welch t (df) | p | d | 95 % CI of Young − Older |
|---|---|---|---|---|---|---|
| cue, 300–600 ms | 1.58 (1.05) µV | 1.49 (1.28) µV | 0.20 (21.2) | 0.84 | 0.08 | −0.90 to 1.09 µV |
| go, 250–450 ms | 2.61 (2.02) µV | 1.71 (1.19) µV | 1.33 (17.8) | 0.20 | 0.54 | −0.52 to 2.32 µV |

The go-P3 looks larger in the young group (B1), but the test is not significant. Panel
B2 shows why: two young people have very large P3s (over 6 µV), and the rest of the
young values overlap the older ones. The confidence interval runs from a small
difference in the other direction to 2.3 µV. **"Not significant" here does not mean
"no difference"**: with 12 people per group a two-sample t-test has only about 24 %
power to detect d = 0.54. To reach 80 % power you would need about 55 people per group,
or an effect of d ≈ 1.2 with 12. Report the interval, not only the p-value.

The P3 **latency** doesn't differ either. I used the 50 % fractional area latency (Luck,
2014): the time by which half of the positive area in 250–700 ms has accumulated,

$$\hat t_{50} = \min\left\{ t : \int_{250}^{t} \max(x(\tau), 0)\, d\tau \ \ge\ \tfrac{1}{2} \int_{250}^{700} \max(x(\tau), 0)\, d\tau \right\}$$

It is much less sensitive to noise than the peak. Young: 408 ms (sd 44), Older: 405 ms
(sd 90), t(15.9) = 0.13, p = 0.90.

Panel C already shows the more interesting pattern: at 400–700 ms the young group's
positivity is centred over the parietal electrodes, the older group's sits further
forward, and the difference map (C3) is positive at the back and negative at the front.
One window at Pz cannot see this. Testing everywhere can, but it brings a new problem.

## Step 2 · One test per time point, and why that misleads

Instead of one window, test every time point at Pz, −200 to 1000 ms: 301 t-tests.

![Multiple comparisons at Pz](../figures/c6_multiple_comparisons.png)

**A.** Eight points pass p < 0.05, around 40 ms and 290–300 ms, and one at **−84 ms,
before the go tone**, where there can't be a real group effect of the tone. **B** shows
why that is expected: I simulated pure noise with the same smoothness as EEG, 12 against
12, 301 time points, 2000 times. On average 15 points (5 % of 301) pass p < 0.05, and in
**89 %** of the simulated experiments at least one point does. With $m$ independent tests
the chance of at least one false positive is $1-(1-\alpha)^m$, already 0.64 for
$m = 20$; neighbouring EEG samples are correlated, which lowers it somewhat, but not
nearly enough.

So a set of tests needs a rule that controls errors across the whole set:

![Correction methods](../figures/c6_correction_methods.png)

- **Bonferroni** tests each point at $\alpha/m$. It controls the family-wise error rate
  (FWER), the chance of any false positive, but with 301 correlated time points it asks
  for $p < 0.00017$ and misses real effects.
- **False discovery rate** (Benjamini & Hochberg, 1995). Sort the p-values,
  $p_{(1)} \le \dots \le p_{(m)}$, find the largest $k$ with
  $p_{(k)} \le \frac{k}{m}\,q$, and call the $k$ smallest significant. On average at most
  a fraction $q$ of the significant points are false. This is `'mcorrect', 'fdr'` in
  EEGLAB.
- **Permutation tests** build the null distribution from the data: shuffle the group
  labels many times and recompute the statistic. Taking the **maximum** statistic over
  all points in each shuffle gives FWER control without assuming normality or
  independence (Nichols & Holmes, 2002).
- **Cluster-based permutation** (Maris & Oostenveld, 2007) uses the fact that real EEG
  effects are spread over neighbouring times and channels. Step 4 explains it.

## Step 3 · EEGLAB statistics

**Study → Plot channel measures → STATS**

![Statistics settings](../images/c6_06_statparams.png)

1. **Which effects to test.** First variable: cue vs go. Second: Young vs Older. Here
   only the group effect.
2. **EEGLAB statistics** (`statcond`): t-tests and ANOVAs, parametric or by
   permutation.
3. **Method and correction**: permutation statistics with FDR correction.
4. The **threshold** (0.05) and the number of **permutations** (2000). With
   $n$ permutations the smallest possible p is about $1/n$.
5. **FieldTrip statistics**, including the cluster method of Step 5 (needs the
   Fieldtrip-lite extension).

```matlab
STUDY = pop_statparams(STUDY, 'groupstats', 'on', 'condstats', 'off', 'mode', 'eeglab', ...
                       'method', 'perm', 'mcorrect', 'fdr', 'alpha', 0.05, 'naccu', 2000);
std_erpplot(STUDY, ALLEEG, 'channels', {'Pz'}, 'design', 1);
% the p-values instead of a figure: 'alpha', NaN and 'noplot', 'on'
STUDY = pop_statparams(STUDY, 'alpha', NaN);
[STUDY, ~, times, pgroup] = std_erpplot(STUDY, ALLEEG, 'channels', {'Pz'}, 'noplot', 'on');
```

A detail that cost me an hour: with `'alpha', 0.05` the `pgroup` output holds a 0/1
mask of significant points, not p-values. Set `'alpha'` to `NaN` to get the p-values.

![EEGLAB group ERPs at Pz with statistics](../images/c6_20_erp_pz_groups.png)

| Pz, group effect | cue | go |
|---|---|---|
| parametric, no correction | 20 points, −108 to 312 ms | 8 points, −84 to 304 ms |
| parametric, FDR | none | none |
| permutation (2000), FDR | none | none |

The uncorrected test finds points in the baseline in both conditions. After correction
nothing is left at Pz, and the bottom panel of EEGLAB's figure, where significant time
points would be marked, stays empty. That agrees with the window test.

## Step 4 · Cluster-based permutation, by hand on one channel

The idea (Maris & Oostenveld, 2007), shown at Fz, go trials, all 24 people:

1. Compute a t-value at every time point, 0 to 800 ms.
2. Keep the points where $|t|$ exceeds a threshold, here the two-sided 5 % value for
   22 df, $t_{0.975,22} = 2.074$. Neighbouring points over the threshold with the same
   sign form a **cluster**.
3. Give each cluster a **mass**, the sum of its t-values: $M_c = \sum_{t \in c} t$.
4. Shuffle the group labels (which 12 of the 24 are "Young") and repeat steps 1–3. Keep
   the **largest** $|M|$ of each shuffle. 2000 shuffles give the null distribution of the
   largest cluster you'd find by chance.
5. The p-value of an observed cluster is the share of shuffles whose largest $|M|$ is at
   least as big: $p = \dfrac{1 + \#\{\,|M^{\ast}_{\max}| \ge |M_c|\,\}}{1 + N_{\text{perm}}}$.

The threshold in step 2 is only used to form clusters, not to test them; the test is in
step 5. Because step 4 keeps only the largest cluster of each shuffle, the error is
controlled over all time points at once.

![Cluster-based permutation by hand](../figures/c6_cluster_by_hand.png)

At Fz the young group is more negative than the older group from about 280 to 600 ms
(A). That forms one big cluster with mass −263 (B). In 2000 shuffles the largest cluster
was usually much smaller; its 95th percentile is about 82 (C). The observed cluster is
far beyond it: p = 0.0035.

```matlab
thr = tinv(0.975, 22);
[mass0, run0] = c6_clustermass(tmap(yg), thr);       % observed clusters
for i = 1:2000
    lab = false(1, 24); lab(randperm(24, 12)) = true;    % random "Young" labels
    mp = c6_clustermass(tmap(lab), thr);
    if ~isempty(mp), null(i) = max(abs(mp)); end
end
p = (sum(null >= max(abs(mass0))) + 1) / 2001;
```

The course script gives p = 0.0040 and a 95th percentile of 84 instead of 0.0035 and
82: its 2000 random shuffles are not the same as the figure's (which I made in Python).
That is Monte Carlo error. With 2000 shuffles the standard error of a p near 0.004 is
$\sqrt{p(1-p)/2000} \approx 0.0014$, so the two runs agree.

## Step 5 · All channels and times with FieldTrip

On a scalp, clusters grow over neighbouring **channels** as well as neighbouring time
points. EEGLAB defines neighbours by triangulating the 2-D electrode layout; here each
channel has 6.6 neighbours on average. (CB2 has no neighbour in the triangulation, which
FieldTrip reports with a warning; it can only join a cluster through time.) The test
runs on the 61 × 201 matrix of channels by time points, 0 to 800 ms, for each person.

```matlab
STUDY = pop_statparams(STUDY, 'default');        % std_prepare_neighbors needs these settings
[STUDY, nb] = std_prepare_neighbors(STUDY, ALLEEG, 'force', 'on', 'channels', chans);
D = {cat(3, G{2, yg}), cat(3, G{2, ~yg})};       % go: channels x time x people, per group
D = cellfun(@(x) x(:, keep, :), D, 'uni', 0);   % 0 to 800 ms
F = statcondfieldtrip(D, 'paired', 'off', 'method', 'permutation', 'naccu', 2000, ...
    'mcorrect', 'cluster', 'neighbours', nb, 'alpha', 0.05, 'structoutput', 'on', 'chandim', 1);
% F.mask: significant channel x time points; F.pval: the p-value of the cluster each point is in
```

`G{c, s}` is person $s$'s average ERP for condition $c$, computed from the epochs; it is
identical to what `std_readdata` returns, and it makes it easy to leave people out.
`F.mask` combines all significant clusters; I split it by sign and by cluster p-value to
describe each cluster.

![Clusters](../figures/c6_clusters.png)

| Analysis | Cluster | Time | Channels | Mean difference | p |
|---|---|---|---|---|---|
| cue, all 24 | none | | | | |
| go, all 24 | Older > Young, front and centre | 176–800 ms | 23 frontal, central and centro-parietal | −2.01 µV | 0.011 |
| go, without the 4 flagged | Older > Young, front and centre | 240–800 ms | 24 | −2.24 µV | 0.0035 |
| go, without the 4 flagged | Young > Older, back of the head | 360–800 ms | 18 parietal, parieto-occipital and occipital | +1.98 µV | 0.012 |

With all 24 people one cluster is significant: the older group is more positive over
frontal and central channels after the go tone (A). With the four flagged people left
out, that cluster stays (and becomes stronger), and a second appears: the young group is
more positive over parietal and occipital channels from 360 ms (B). D and E show the two
sides at Fz and POz.

## Step 6 · What this means, and what it doesn't

**The two clusters are one topographic difference, not two effects.** With an average
reference the 61 channels sum to zero at every moment:
$\sum_c x_c(t) = 0$, and so does any group difference of average-referenced data. A
larger positivity at the back in one group therefore *must* appear as a relative
negativity somewhere else. The difference map (Figure in Step 1, C3; here C) has
exactly this shape: positive at the back, negative at the front. What the data say is
that **the late positivity after the go tone has a more anterior distribution in the
older group**. That is a well-known finding in ageing research: the P3 of older adults
is smaller over parietal sites and relatively larger over frontal sites (Friedman,
Kazmerski & Fabiani, 1997). It also explains why the Pz window in Step 1 found
little: Pz lies close to the zero line of the difference map.

**Why did leaving out four people change the result?** Not because blinks created the
frontal effect: it got stronger without them. The four people added large, partly
artefactual variance in both groups (two young, two older), and with 12 people per
group that was enough to push the posterior difference below the threshold. Without
them the same difference stands out. That is a reason to clean data well, and to decide
on exclusions before looking at group results (Lesson 1, Step 6). Because I decided to
keep all 24 as the main analysis, the honest summary is: *with all 24 people, the older
group showed more frontal positivity (cluster p = 0.011); without the four people with
residual blinks, a complementary posterior cluster (Young > Older, p = 0.012) also
reached significance*.

**What a cluster p-value tells you.** It says the data are unlikely if the two groups
don't differ anywhere in the tested window. It does **not** say the effect starts at
176 ms or that each channel in the cluster is significant on its own (Sassenhagen &
Draschkow, 2019). If onset or location is your question, you need a test built for it.

## Check yourself

1. The go P3 at Pz was 0.9 µV larger in the young group, p = 0.20. Write one sentence
   that reports this correctly.
2. With 301 independent tests at α = 0.05, how many false positives do you expect, and
   what is the chance of at least one?
3. In cluster-based permutation, what does the 2.074 threshold control, and what does it
   not?
4. Why can the average reference turn a posterior group difference into a frontal one?
5. Why does each permutation keep only the largest cluster?

<details><summary>Answers</summary>

1. "The go P3 (250–450 ms, Pz) was 0.90 µV larger in the young group, but the difference
   was not significant (Welch t(17.8) = 1.33, p = 0.20, d = 0.54, 95 % CI −0.52 to
   2.32 µV); with 12 people per group the test had low power for an effect of this
   size."
2. 0.05 × 301 ≈ 15; $1 - 0.95^{301} \approx 1.0$ (practically certain).
3. It only decides which points can form clusters. It doesn't control the error rate;
   the permutation distribution of the largest cluster does. A different threshold
   gives different clusters, but the test stays valid.
4. Average-referenced channels sum to zero at each time point, so any difference that is
   positive at some channels is balanced by negative differences at others. A broad
   parietal increase shows up as a frontal decrease relative to the other group.
5. Keeping the maximum controls the chance that **any** cluster in the real data is as
   big as the biggest one chance can produce, over all times and channels at once
   (family-wise error).

</details>

---

previous: [Lesson 2 · The STUDY and its design](02-study-and-design.md) · next: [Lesson 4 · Spectra and time-frequency in groups](04-spectra-and-time-frequency.md)
