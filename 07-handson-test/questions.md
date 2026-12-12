# EEGLAB hands-on test · Tasks and questions

Work through the six parts in order. Each part starts with **tasks** (things to do in
EEGLAB, by menu or by script, your choice) and then **questions**. Write your answers down
before you open the [answer key](answers/answer-key.md). Most questions have one number
or one short reason as the answer; the ones marked ✎ ask you to explain in two or three
sentences, and there the reasoning counts more than the exact wording.

The settings below are the ones the answer key uses. If you choose different ones on
purpose, that's fine, but write down why, and expect your numbers to differ a little.

| Setting | Value | From |
|---|---|---|
| channels kept | the 64 with type EEG | Course 1 |
| cleaning | the Course 2 pipeline (`c3_preprocess`): high-pass 0.05 Hz (ICA copy 1 Hz, 128 Hz), Zapline-plus, bad channels with clean_rawdata, average reference, Picard ICA, ICLabel Eye or Muscle ≥ 0.6 removed, interpolation, average reference | Course 2 |
| exclusion | leave a person out if run 1 is shorter than 10 minutes or more than 13 of the 64 channels (20 %) are bad; this rule is fixed before any ERP is looked at | Course 6 |
| epochs | −1 to 1.5 s around `standard`, `oddball_with_reponse`, `noise` (the spelling is the dataset's); baseline −200 to 0 ms; reject any epoch with a channel beyond ±150 µV between −200 and 800 ms | Courses 2 and 3 |
| ERP windows | N1 80–130 ms at FCz; P3a 250–350 ms at FCz; P3b 300–500 ms at Pz; 50 % area latency in 250–700 ms | Course 3 |
| statistics | paired t-test and d<sub>z</sub> per measure; cluster-based permutation over 64 channels × 0–800 ms, 1000 permutations (10 people allow only 2¹⁰ = 1024 sign flips) | Course 6 |
| spectra | Welch, 4 s Hamming windows, 50 % overlap, Oz, centre of gravity in 7–13 Hz | Course 4 |
| time-frequency | `newtimef`, 3 cycles at 3 Hz rising by a factor 0.8, 3–30 Hz, baseline −300 to 0 ms; theta 4–7 Hz at 150–400 ms, alpha 8–12 Hz at 400–800 ms | Course 4 |
| sources | DIPFIT standard BEM, one dipole per component, sub-001 only | Course 5 |

---

## Part 1 · The data and the behaviour (Course 1)

**Tasks.** Download run 1 of sub-001 and load it. Look at the channel list, the events
and two minutes of the raw data in the scroll plot. Then count, for every participant, the
hits, misses and false alarms, and the median reaction time to oddballs.

1. How many channels does the file have, of which types, and at what sampling rate? How
   long is the run?
2. Open the scroll plot without filtering. Why do all channels sit tens or hundreds of
   millivolts away from zero, and why is that not a fault? What two steps of the pipeline
   take care of it? ✎
3. List the event types of sub-001 and their counts. Which event types are stimuli, and
   which one is not a real event?
4. The stimuli come about once per second. What is the median stimulus onset asynchrony,
   and what does that mean for an epoch that runs to 1.5 s? ✎
5. Across the participants you keep (see Part 2), what is the mean hit rate, how many false alarms are there
   in total, and what is the mean of the median reaction times?
6. The task asks for a button press to oddballs only. Why does that matter when you
   compare the oddball ERP with the standard and the noise ERPs? ✎

## Part 2 · Cleaning (Course 2)

**Tasks.** Clean all 13 participants with the same pipeline, then apply the exclusion rule. For each, write down the bad
channels, the rank of the ICA input, the number of components removed and the 50 Hz line
noise before cleaning.

7. Which channels were removed as bad in sub-001, and what is the rank of its ICA input?
   Why is the rank one less than the number of channels that were left? Then make the
   quality table for all 13: who does the exclusion rule remove, and for what reason?
   Look at the raw data of the worst person before you agree with the rule. ✎
8. These participants had their **eyes closed**. How many components did ICLabel flag as
   Eye (≥ 0.6) across participants, and how does that compare with an eyes-open task?
   What kind of eye activity is still there with the eyes closed? ✎
9. The 50 Hz line noise was measured before cleaning. The `participants.tsv` file says
   whether the air conditioning was on. Compare line noise between the two groups. What
   do you conclude, and what can't you conclude from 8 against 5 people? ✎
10. Why is the ICA trained on a 1 Hz high-pass copy, while the data you keep are high-passed
    at 0.05 Hz? Name one thing that would go wrong if you kept the 1 Hz data for the P3. ✎

## Part 3 · Event-related potentials (Course 3)

**Tasks.** Epoch, baseline and reject as in the table. Average each condition per person,
then plot the grand averages at FCz, Cz and Pz, and the topographies of the oddball minus
standard and noise minus standard differences.

11. How many epochs of each type survive on average?
12. What is the mean N1 to standards at FCz? Is it negative, and why would you expect it to
    be largest at fronto-central sites with an average reference? ✎
13. Measure the P3b (oddball, Pz, 300–500 ms) and the P3a (noise, FCz, 250–350 ms) against
    the standard in the same window. Give the mean difference, t, p and d<sub>z</sub> for each.
14. Where on the scalp is each difference largest? Use the topographies.
15. Test whether the two differences have different scalp distributions: compute, per
    person, the FCz minus Pz value of each difference, and compare them. What does the
    result say about P3a and P3b? ✎
16. What is the 50 % area latency of each difference wave, and which comes first?
17. Why must the two conditions in question 13 be measured in the same window and at the
    same channel? And why do the fewer oddball trials (about 1 in 7) matter
    for peak measures but much less for mean amplitudes? ✎

## Part 4 · Spectra and time-frequency (Course 4)

**Tasks.** Compute the Welch spectrum at Oz from the continuous clean data of each person.
Then compute ERSP and ITC for oddball and standard trials at Fz, Cz and Pz.

18. What is the mean individual alpha frequency (centre of gravity, 7–13 Hz) at Oz, and its
    range? How strong is alpha relative to its neighbours, in dB?
19. Compare theta ITC (4–7 Hz, 150–400 ms) for oddball and standard. Is the theta
    response mostly phase-locked? How do you know? ✎
20. Compare alpha ERSP (8–12 Hz, 400–800 ms). Does alpha decrease more after oddballs?
21. The next stimulus arrives about 1 s after this one, and the baseline is −300 to 0 ms.
    Name two ways this short interval can bias ERSP here, and say which window of your
    analysis is most at risk. ✎
22. With `[3 0.8]` cycles and epochs from −1 s, what is the earliest time `newtimef` can
    return, and why? ✎

## Part 5 · Components and sources (Course 5)

**Tasks.** For sub-001, put the ICA back on the channels it was learned from (see the
README), fit one dipole per component with DIPFIT, and look at the brain components with
residual variance below 15 %.

23. How many kept components have a dipole with RV < 15 % and an ICLabel Brain probability
    of at least 0.5?
24. Find the component with the strongest alpha at rest. Where is its dipole, and does that
    fit eyes-closed alpha? ✎
25. Which components account for the most of the oddball ERP between 300 and 500 ms
    (percent variance accounted for, pvaf)? Are they brain components? ✎
26. Why does a single dipole fit a component map well but not the channel ERP? ✎

## Part 6 · The group (Course 6)

**Tasks.** Build a STUDY from the 13 epoched datasets with one within-subject variable,
stimulus type, with three levels. Run cluster-based permutation tests for oddball vs
standard and noise vs standard over all channels, 0–800 ms.

27. Is the design paired or unpaired, and why? What test does that imply for two levels?
28. Report the clusters for oddball vs standard and for noise vs standard: sign, p, time
    span, number of channels.
29. A cluster runs from 200 to 700 ms with p = 0.001. Can you say the effect *starts* at
    200 ms? ✎ (Sassenhagen & Draschkow 2019)
30. Write the result of Part 3 and Part 6 as you would in a paper's results section, in
    four or five sentences, with every number a reader needs to judge it. ✎

---

When you're done, open the [answer key](answers/answer-key.md) and compare. The
[solution script](code/ht_solution.m) prints every number in it.
