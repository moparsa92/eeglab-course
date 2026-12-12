# Lesson 3 · Steps 6 and 7: bad channels and the average reference

A single broken channel can ruin the next steps: it pulls the average reference towards
its noise and gives ICA a source that isn't in the brain. So we find bad channels first,
take them out for now, and only then compute the average reference.

⏱ about 30 minutes · previous: [Lesson 2](02-filter-and-line-noise.md) · next: [Lesson 4](04-ica.md)

---

## Step 6 · Find and remove bad channels

### Where to click

**Tools → Reject data using Clean Rawdata and ASR**, on the **1 Hz copy**.

![clean_rawdata dialog](../images/c2_08_badchan_dialog.png)

This one dialog does several different jobs. For this step we only want the channel part,
so set it up like this:

1. **Remove channel drift: off.** The data are already high-pass filtered.
2. **Ignore these channels: `EOG1 EOG2`.** Eye channels are supposed to be full of blinks.
   If they're tested, they look "bad" and get removed, and we need them for ICA.
3. **The three channel tests**, keep the defaults:
   - **flat for more than 5 s**: a disconnected electrode
   - **high-frequency noise above 4 standard deviations**: a channel with much more fast
     noise (muscle, bad contact, line noise) than the others
   - **correlation with nearby channels below 0.8**: neighbouring electrodes always see
     similar signals, so a channel that doesn't look like its neighbours is suspicious.
     clean_rawdata predicts each channel from the others (RANSAC) and checks the match.
4. **Artifact Subspace Reconstruction (ASR): untick.**
5. **Additional removal of bad data periods: untick.**
6. **Pop up scrolling window**: optional, shows what would be removed.

Why I untick 4 and 5 here: they change or remove pieces of the data in time. That can
be very useful for noisy recordings (for example during movement), but it's a separate
decision, and for a sitting, well-behaved participant like this one ICA handles blinks
better. If you do use ASR, use it on the 1 Hz copy before ICA, and report the settings.

Why the 1 Hz copy: the tests (the correlation test above all) are thrown off by slow
drift. Finding the bad channels on the 1 Hz copy and then removing the **same** channels
from the 0.1 Hz copy keeps the two copies matched, which step 10 needs.

### What it found

**No bad channels.** All 30 scalp channels passed all three tests.

That's a real result, not a failure. But it depends on the order of the steps. When I ran
the same test **before** removing the line noise (skipping step 5), clean_rawdata
removed **T8**: of all the channels it had the most power above 50 Hz relative to its
power below 50 Hz, which the noise test reads as a bad channel. After Zapline-plus, the
60 Hz power on T8 dropped from 11.7 to −16.2 dB and T8 passed. Look for bad channels
before removing line noise and you may throw away a good channel, as T8 shows.

```matlab
fulllocs = A.chanlocs;                 % the full montage, kept for step 12
rng(0);                                % the correlation test uses random subsets
tmp = pop_clean_rawdata(I, 'FlatlineCriterion', 5, 'ChannelCriterion', 0.8, ...
      'LineNoiseCriterion', 4, 'Highpass', 'off', 'BurstCriterion', 'off', ...
      'WindowCriterion', 'off', 'BurstRejection', 'off', 'Distance', 'Euclidian', ...
      'Channels_ignore', {'EOG1', 'EOG2'});
bad = setdiff({I.chanlocs.labels}, {tmp.chanlocs.labels}, 'stable')   % {} here
if ~isempty(bad)
    A = pop_select(A, 'rmchannel', bad);
    I = pop_select(I, 'rmchannel', bad);
end
```

Run the test once, then remove the channels it found from **both** copies yourself, as
above. That way you're sure both copies lose exactly the same channels.

Always look at a channel before you agree it's bad: scroll to it, and check its spectrum.
A channel that looks fine and was flagged by only one test may be worth keeping.

## Step 7 · Average reference

### What a reference is

EEG measures voltage, and voltage is always a difference between two points. Every
channel is recorded against a reference electrode, and the choice of reference changes
every waveform and every map. The **average reference** subtracts the mean of all scalp
channels at each moment, which makes the result independent of any single electrode. It
works well with a good number of channels spread over the head (30 here), and it's the
usual choice before ICA and source analysis.

### Where to click

**Tools → Re-reference the data**

![Re-reference dialog](../images/c2_10_reref_dialog.png)

1. **Compute average reference.**
2. **Huber average reference.** A robust version that gives less weight to very noisy
   channels. Useful if you suspect a bad channel was missed. I leave it off because none
   was found.
3. **Exclude channel indices: `2 6`.** EOG1 and EOG2 stay out of the average, so blinks
   don't leak into every channel through the reference. They keep their original
   reference.

Do it on both copies.

### The data rank

After an average reference the channels are no longer independent: they add up to zero,
so any one of them can be computed from the others. In linear algebra terms the data
lose one dimension. With 32 channels (30 averaged plus 2 EOG), the rank is now **31**.

This matters for ICA in the next lesson. ICA can only find as many components as the
data have dimensions. Asking it for 32 components from rank-31 data gives unstable or
duplicated components, so we tell it to use 31.

```matlab
eog = find(strcmp({A.chanlocs.type}, 'EOG'));
A = pop_reref(A, [], 'exclude', eog);
I = pop_reref(I, [], 'exclude', eog);
r = rank(double(I.data'))          % 31
```

If you removed a bad channel in step 6, the rank goes down by one more (for example 30
with T8 gone). `rank` gives you the right number in every case, so compute it rather
than guess.

## Check

- The bad-channel list (here empty) is written down for the report
- `EEG.ref` is `'average'` on both copies, and the panel says **Reference: average**
- You know the rank of the data: 31
