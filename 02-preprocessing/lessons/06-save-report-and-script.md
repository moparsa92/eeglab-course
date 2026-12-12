# Lesson 6 · Step 17: save, write the report, run it all as one script

The last step is the one people skip, and then regret six months later: save the clean
data under a clear name, and write down what the pipeline did to each recording. Then we
put all 17 steps into one script that you can run on the next subject without clicking.

⏱ about 20 minutes · previous: [Lesson 5](05-rebuild-and-epoch.md) · next: [Course 3 · Time domain](../../03-time-domain/README.md)

---

## Step 17 · Save the clean epochs

**File → Save current dataset as**

I save the result in a separate folder called `derivatives`, never on top of the raw file.
The name says what it is: which subject, which task, and that these are clean epochs.

```
sub-sample_task-attention_clean-epo.set
```

This follows the naming style of BIDS (the standard from Course 1, Lesson 3). You don't
have to use BIDS, but a name that carries the subject and the processing stage saves a
lot of guessing later.

```matlab
out = fullfile(here, 'derivatives');
if ~isfolder(out), mkdir(out); end
pop_saveset(E, 'filename', 'sub-sample_task-attention_clean-epo.set', 'filepath', out);
```

## The processing report

For every recording I write one line with the numbers a reviewer will ask for, and that
you need to decide whether a subject stays in the study:

```matlab
report = table({'sample'}, {strjoin(bad, ' ')}, r, {mat2str(rej(:)')}, E.trials, n0, ...
    'VariableNames', {'subject', 'bad_channels', 'ica_rank', 'ics_removed', 'epochs_kept', 'epochs_total'});
writetable(report, fullfile(out, 'processing_report.csv'));
```

For this recording, `processing_report.csv` is:

```
subject,bad_channels,ica_rank,ics_removed,epochs_kept,epochs_total
sample,,31,[2 10],78,80
```

That line comes from the run where ICA flagged IC2 and IC10 and the threshold kept 78
epochs. In another run, as Lesson 4 explains, it was `[2 9]` and 79. This is exactly why
the report is written by the script and not copied by hand from the screen.

With many subjects, add one row per subject and look at the table before any statistics.
A subject with five bad channels or half the epochs rejected stands out at once.

## The whole pipeline in one script

[`code/course2_preprocessing.m`](../code/course2_preprocessing.m) runs steps 1 to 17 in
order. Every setting from this course sits at the top, in one place:

```matlab
P = struct();
P.hp_analysis = 0.1;          % Hz, high-pass for the data we analyse
P.hp_ica      = 1;            % Hz, high-pass for the copy ICA learns from
P.flat_s      = 5;            % s, a channel flat for longer than this is bad
P.hf_noise_sd = 4;            % high-frequency noise criterion (std)
P.min_corr    = 0.8;          % minimum correlation with neighbouring channels
P.ic_thresh   = 0.9;          % ICLabel probability to remove an Eye or Muscle IC
P.epoch_event = {'square'};
P.epoch_win   = [-1 2];       % s
P.baseline    = [-200 0];     % ms
P.reject_uv   = 100;          % µV, epochs beyond +/- this are removed
```

If you change a setting, change it here and nowhere else, and write the change in your
methods section. The script prints one line per step, so you can compare your run with
mine:

```
[2] event rt      74
[2] event square  80
[2] EOG channels: EOG1 EOG2
[2] channels without a position: 0
[3] sampling rate 128 Hz, kept
[4] filter orders: 4224 (33.0 s) and 424 (3.3 s)
[5] 60 Hz power, mean of EEG channels: 10.8 dB before, -15.1 dB after
[6] bad channels: (none)
[7] 32 channels, data rank 31
[8] 31 components
[9] IC2: eye 95.1%, muscle 1.1%
[9] IC9: eye 94.3%, muscle 0.3%
[11] removed ICs [2 9], data rank now 29
[13] 32 channels, same order as the raw data: 1
[16] 79 of 80 epochs kept
[check] Pz peak, raw                           31.1 uV at 430 ms
[check] Pz peak, raw + average reference only   9.6 uV at 430 ms
[check] Pz peak, clean                          9.1 uV at 430 ms
```

Lines [2] to [7] should match exactly. From [8] on, small differences are normal (see
Lesson 4). The script takes about two minutes on a laptop, most of it ICA.

The script still opens a few figures on the way: the raw scroll view, the raw spectrum and
the component grid. Don't skip them. The whole point of the menus in Lessons 1 to 5 was to
learn what to look for in those figures. The script makes the steps repeatable; it doesn't
replace looking at your data.

### Using it on your own data

1. Change the file in step 1 to your recording.
2. Set the channel types in step 2 to your EOG (and any other non-EEG) channels.
3. Change `P.epoch_event` to your event names, and `P.epoch_win` if you need other limits.
4. If your recording is above 250 Hz, uncomment the resampling line in step 3.
5. Run it section by section the first time and look at every figure. After that, it can
   run on its own for each subject, in a loop.

## The pipeline, once more

![The 17 steps](../figures/preprocessing-pipeline.png)

| Step | What | Menu | Function |
|---|---|---|---|
| 1 | Inspect the raw data | Plot → Channel data (scroll), Plot → Channel spectra and maps | `pop_eegplot`, `pop_spectopo` |
| 2 | Check events and channels | Edit → Event values, Edit → Channel locations | `pop_chanedit` |
| 3 | Resample if needed | Tools → Change sampling rate | `pop_resample` |
| 4 | High-pass, two copies (0.1 and 1 Hz) | Tools → Filter the data → Basic FIR filter (new, default) | `pop_eegfiltnew` |
| 5 | Remove line noise | Tools → Zapline-plus noise removal | `clean_data_with_zapline_plus_eeglab_wrapper` |
| 6 | Find bad channels | Tools → Reject data using Clean Rawdata and ASR | `pop_clean_rawdata` |
| 7 | Average reference | Tools → Re-reference the data | `pop_reref` |
| 8 | ICA on the 1 Hz copy | Tools → Decompose data by ICA | `pop_runica` |
| 9 | Label components | Tools → Classify components using ICLabel | `pop_iclabel`, `pop_icflag` |
| 10 | Copy ICA to the 0.1 Hz copy | (no menu, four lines of script) | |
| 11 | Remove artifact components | Tools → Remove components from data | `pop_subcomp` |
| 12 | Interpolate bad channels | Tools → Interpolate electrodes | `pop_interp` |
| 13 | Average reference again | Tools → Re-reference the data | `pop_reref` |
| 14 | Cut epochs | Tools → Extract epochs | `pop_epoch` |
| 15 | Remove the baseline | Tools → Remove epoch baseline | `pop_rmbase` |
| 16 | Reject bad epochs | Tools → Reject data epochs → Reject extreme values | `pop_eegthresh` |
| 17 | Save and report | File → Save current dataset as | `pop_saveset`, `writetable` |

## Check

- `derivatives/sub-sample_task-attention_clean-epo.set` exists and loads
- `derivatives/processing_report.csv` has one row for this recording
- Your script output matches lines [2] to [7] above, and [8] to [16] are close
- You can say, for every step, why it comes where it does in the order

That's the end of Course 2. Course 3 starts from the clean epochs saved here.
