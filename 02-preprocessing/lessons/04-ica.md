# Lesson 4 · Steps 8 to 11: removing artifacts with ICA

Blinks and eye movements are far bigger than brain signals, and they spread over the
front half of the head. We can't just delete every blink: that would throw away a large
part of the recording. Independent component analysis (ICA) lets us keep the data and
remove only the eye activity inside it.

⏱ about 45 minutes · previous: [Lesson 3](03-bad-channels-and-reference.md) · next: [Lesson 5](05-rebuild-and-epoch.md)

---

## The idea in one paragraph

Each electrode records a mixture of many sources: brain areas, the eyes, muscles, the
heart, line noise. ICA assumes the recording is a weighted sum of sources that are
statistically independent of each other, and it finds the weights that "unmix" them. The
result is a set of **components**. Each one has a **time course** (what it did over the
recording) and a **scalp map** (how strongly it shows up at each electrode). If a
component is clearly the eyes, we can remove it and rebuild the channel data from all the
other components. The blink disappears; the brain activity that happened at the same
moment stays.

## Step 8 · Run ICA on the 1 Hz copy

**Tools → Decompose data by ICA**, on the 1 Hz copy.

![ICA dialog](../images/c2_11_ica_dialog.png)

1. **Algorithm: Extended Infomax** (`runica`), EEGLAB's default. "Extended" lets it find
   sources with both peaky and flat distributions; line noise and some artifacts need that.
2. **Options: `'extended', 1, 'pca', 31`.** `pca` sets the number of components to the
   data rank from step 7. Without it, ICA would try to find 32 components in 31 dimensions.

This took 20 seconds here. With 64 or more channels and an hour of data it can take much
longer, which is one more reason to resample in step 3.

ICA starts from random weights and learns in small random batches, so don't expect to get
exactly my numbers. `runica` fixes its own random seed, and I still got slightly different
results each time I ran the same script on the same laptop: the second eye component came
out as IC10 in one run and IC9 in another, and ICLabel gave IC2 between 94.5% and 95.3%.
Tiny differences in floating-point arithmetic grow over the hundreds of training steps,
which is the most likely reason. The maps of the eye components look the same every time.
That's why the script below picks components by their labels and never by fixed numbers
like `[2 10]`.

```matlab
I = pop_runica(I, 'icatype', 'runica', 'extended', 1, 'pca', r);    % r = 31
```

## Step 9 · Label the components

ICLabel (Pion-Tonachini et al., 2019) is a classifier trained on thousands of
hand-labelled components. For each component it gives a probability for seven classes:
Brain, Muscle, Eye, Heart, Line Noise, Channel Noise and Other.

**Tools → Classify components using ICLabel → Label components**, then
**Tools → Reject data using ICA → Reject components by map** to see them:

![Components with ICLabel labels](../images/c2_12_iclabel_grid.png)

The two components outlined in red are the ones ICLabel calls **Eye**: **IC2 (95.3%)**
and **IC10 (91.7%)**. Look at their maps: IC2 is strongest right at the front of the head,
over both eyes, which is what blinks look like. IC10 is also largest at the front and
fades smoothly towards the back. ICA often splits eye activity into more than one
component (blinks and eye movements, for example), so two eye components is normal. Most of the other components are labelled
Brain with high confidence and have the smooth maps you'd expect from brain sources.

### Check a component by eye

Never trust the labels without looking. Click a component's number to open its
properties:

![Properties of IC2](../images/c2_13_eye_ic_properties.png)

1. **Scalp map**: strongest over the eyes, with a steep drop towards the back.
2. **ICLabel**: Eye 95.3%.
3. **Time course**: flat most of the time, with large single deflections. These are the
   blinks.
4. **Spectrum**: falls steeply with frequency and has **no alpha peak**. Brain components
   usually show a bump at 10 Hz; eye components don't.

IC2 alone accounts for 13.8% of the variance of the scalp data, which tells you how big
the blinks are compared to everything else.

### Mark them for removal

**Tools → Classify components using ICLabel → Flag components as artifacts**

![Flag components dialog](../images/c2_14_icflag_dialog.png)

1. **Muscle: 0.9 to 1**
2. **Eye: 0.9 to 1**

Every component with at least 90% probability of Muscle or Eye is flagged. Here that
gives IC2 and IC10. A threshold of 0.9 is strict: it only removes components ICLabel is
very sure about. Some labs use 0.8 or 0.7. Lower thresholds remove more artifact, but also
more brain activity mixed into those components, so whatever you choose, look at what it
flags, and report the threshold.

## Step 10 · Copy ICA to the 0.1 Hz data

Now the trick from Lesson 2. The 0.1 Hz copy has exactly the same channels and
reference as the 1 Hz copy, so the unmixing weights found on one are valid on the other.
There is no menu item for this; it's four lines. In the script, ICLabel and the flagging
run after the copy, on the 0.1 Hz data, because that's the data the components will be
removed from. If you work in the menus, label the components again after copying.

```matlab
A.icaweights  = I.icaweights;
A.icasphere   = I.icasphere;
A.icawinv     = I.icawinv;
A.icachansind = I.icachansind;
A.icaact = [];  A = eeg_checkset(A, 'ica');      % recompute the component time courses
A = pop_iclabel(A, 'default');                    % label them on the data we keep
A = pop_icflag(A, [NaN NaN; 0.9 1; 0.9 1; NaN NaN; NaN NaN; NaN NaN; NaN NaN]);
rej = find(A.reject.gcompreject)                  % [2 10] in my run
```

![0.1 Hz data with the ICA weights](../images/c2_15_ica_copied_panel.png)

1. **Reference: average**, the same as the 1 Hz copy.
2. **ICA weights: Yes**, copied from the 1 Hz copy.

This only works if both copies went through the same steps 5 to 7 with the same
channels. If you removed a channel from one copy and not the other, the weights no longer
fit.

## Step 11 · Remove the artifact components

**Tools → Remove components from data**, with components `2 10`.

EEGLAB rebuilds the channel data from the remaining 29 components. Here is the same
10 seconds before (red) and after (blue):

![Before and after removing the eye components](../images/c2_16_ica_before_after.png)

1. **The blink at about 3.7 s is gone** from the frontal channels.
2. **At the back of the head the two traces lie on top of each other.** The eyes barely
   reach those electrodes, so removing the eye components leaves them almost unchanged.
   That's what a clean removal looks like.

```matlab
A = pop_subcomp(A, rej, 0);
rank(double(A.data'))     % 29: 31 dimensions minus the 2 removed components
```

The rank drops again, by one for each removed component. Keep that in mind if you ever run
ICA a second time on cleaned data.

## Check

- ICA found 31 components (the rank), not 32
- Every removed component has an eye-like map, time course and spectrum when you look at it
- The blinks are gone in the scroll view, and the posterior channels are unchanged
