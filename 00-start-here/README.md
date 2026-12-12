# Start here · How this series is organised

These courses teach EEG analysis in EEGLAB, one step at a time, with open data. Each
course uses the result of the one before it, so take them in order.

![Series map](figures/series-map.png)

## The order, and why

1. **[Load, create and visualize](../01-load-create-visualize/README.md).** Before you
   can clean or analyse anything you need to get the data in and be able to see it. This
   course also shows you what raw data really look like, so the cleaning in Course 2
   makes sense.
2. **[Preprocessing](../02-preprocessing/README.md).** Seventeen steps in a fixed order,
   from the raw recording to clean, epoched data. The order matters: for example, ICA
   works much better on high-pass filtered data, and bad channels have to be removed
   before the average reference or they spread their noise into every other channel.
3. **The three analysis domains.** Clean data can be looked at in three ways. Each answers
   a different question, and you can take these three courses in any order.
4. **[Group statistics](../06-group-study/README.md).** Everything up to here is one
   participant. Course 6 combines many and asks whether an effect holds across people.
5. **[EEGLAB hands-on test](../07-handson-test/README.md).** No new lessons: a new open
   dataset, tasks for every course and 30 questions, with a separate answer key. Do it
   last, on your own, to find out what you can really do.

The preprocessing steps, in order:

![Preprocessing pipeline](figures/preprocessing-pipeline.png)

## The three analysis domains

The same recording can be described in three ways. None is "the right one": they answer
different questions, and a good study often uses more than one.

### Time domain: *when* does the brain respond? ([Course 3](../03-time-domain/README.md))

Here we work with the voltage itself, sample by sample, averaged over trials time-locked
to an event. The result is an event-related potential (ERP): a series of positive and
negative peaks such as the P300 or the N170. We measure how large a peak is (amplitude)
and when it happens (latency). Slow potentials that build up over a second or more, like
the contingent negative variation (CNV) before an expected stimulus, or the readiness
potential before a self-paced movement, are also time-domain measures.

Good for: precise timing, comparing conditions on well-known components.
Misses: activity that isn't phase-locked to the event, which cancels out in the average.

### Frequency and time-frequency domain: *which rhythms* change? ([Course 4](../04-frequency/README.md))

Here we split the signal into frequencies. A power spectrum shows how much of each
frequency there is over a period of time (for example alpha at rest). A time-frequency
analysis shows how power at each frequency changes over time after an event (ERSP), and
how consistent the phase is from trial to trial (ITC). We'll also separate the rhythmic
(periodic) part of the spectrum from the background 1/f (aperiodic) part, because
mixing the two up is a common source of wrong conclusions.

Good for: oscillations, and activity that's induced by an event but not phase-locked.
Misses: some timing precision, because every frequency estimate needs a window of time.

### Source space: *where* in the brain does it come from? ([Course 5](../05-source/README.md))

Every electrode picks up activity from many places in the brain. Source localization
uses a model of the head to estimate where the activity came from. In EEGLAB that means
fitting dipoles to ICA components with DIPFIT, and distributed source estimates such as
eLORETA. The answer is always an estimate with limited spatial precision, and the course
is clear about what it can and can't tell you.

Good for: separating mixed sources, linking EEG to anatomy.
Needs: good electrode positions and a head model.

## What each lesson looks like

1. **Why** we do the step, in plain words
2. **Where to click**, with an annotated screenshot: each numbered box is explained
   underneath
3. **The same step in code**, so you can script it
4. **A check**, so you know it worked

## What you need

- MATLAB R2019b or newer (I used R2023b)
- EEGLAB 2026.1.0 and the plugins named in each course
- No data of your own: everything uses open datasets

Brainstorm, a different toolbox with its own way of working, will get its own separate
course later.
