# Lesson 4 · Creating a dataset from scratch

Sometimes there's no reader for your system, or the data come out of another program as a
plain matrix. Then you build the dataset yourself, one part at a time. Doing this once is
also the best way to understand what a dataset really is: a data matrix, a list of
events, and a description of the channels.

⏱ about 30 minutes · previous: [Lesson 3](03-import-other-formats.md) · next: [Lesson 5](05-look-at-continuous-data.md)

---

![Building a dataset from its parts](../figures/create-from-scratch.png)

## Make the three input files

To be able to check the result, I take the tutorial dataset apart into three ordinary
files, then build a new dataset from them as if they came from some other system.

```matlab
sd  = fullfile(fileparts(which('eeglab')), 'sample_data');
S   = pop_loadset('filename', 'eeglab_data.set', 'filepath', sd);
out = fullfile(pwd, 'data'); if ~isfolder(out), mkdir(out); end

% 1. the signal: a channels x samples matrix in microvolts
eegdata = double(S.data);
save(fullfile(out, 'my_recording.mat'), 'eegdata');

% 2. the events: one row per event, time in seconds, with a header line
fid = fopen(fullfile(out, 'my_events.txt'), 'w');
fprintf(fid, 'latency\ttype\tposition\n');
for k = 1:numel(S.event)
    fprintf(fid, '%.4f\t%s\t%d\n', (S.event(k).latency - 1) / S.srate, S.event(k).type, S.event(k).position);
end
fclose(fid);

% 3. the channel positions
copyfile(fullfile(sd, 'eeglab_chan32.locs'), fullfile(out, 'my_channels.locs'));
```

The first lines of `my_events.txt` look like this:

```
latency	type	position
1.0001	square	2
1.6954	square	2
2.0824	rt
4.7032	square	2
```

The `rt` rows have no position, because a button press has no square position. That's
fine: the field is simply left empty for those events.

## Step 1 · The data matrix

**File → Import data → Using EEGLAB functions and plugins → From ASCII/float file or
MATLAB array**

![Import data dialog](../images/c1_09_importdata_dialog.png)

1. **The file type.** Choose *Matlab .mat file*. The same dialog reads text files, binary
   float files, or a variable that's already in your workspace.
2. **The file name.** The `.mat` file must contain one variable, the matrix.
3. **Dataset name.**
4. **Sampling rate: 128.** This is the one number EEGLAB can't work out by itself. If it's
   wrong, every time value in every later step is wrong too.
5. **Number of channels: 0.** Zero means "take it from the size of the matrix". EEGLAB
   expects channels in rows and samples in columns. If your matrix is the other way round,
   transpose it before saving (`eegdata = eegdata';`).

![After importing the matrix](../images/c1_10_imported_panel.png)

1. **Events: none.** We only have the signal so far.
2. **Channel locations: No.** And the channels only have numbers for names.

## Step 2 · The events

**File → Import event info → From MATLAB array or ASCII file**

![Import event dialog](../images/c1_11_importevent_dialog.png)

1. **Event file.** Our `my_events.txt`.
2. **Input field (column) names: `latency type position`.** One name per column, in
   order. `latency` must be one of them, and `type` is what you'll epoch on later.
3. **Number of header lines: 1.** Our first line holds the column names, so skip it.
4. **Time unit: 1.** Our latencies are in seconds. Use `1E-3` if they're in milliseconds,
   or `NaN` if they're already in samples.
5. **Append events.** Unticked means "replace any events the dataset already has".

Open **Edit → Event values** to check one event:

![Event values](../images/c1_12_eventvalues.png)

1. **The first event** is a `square` at 1.0001 s with position 2, exactly what we wrote.
2. **Event number.** Step through a few with the arrows. Notice that this window shows
   latency in seconds even though `EEG.event.latency` stores samples.

## Step 3 · Channel locations and types

**Edit → Channel locations**, then **Read locations** and pick `my_channels.locs`
(file type: autodetect).

![Channel editor](../images/c1_13_chanedit_loaded.png)

1. **Channel label**, here `FPz`. Labels must use the standard 10-20 names if you want
   EEGLAB to look positions up for you.
2. **The X, Y, Z position.** EEGLAB's convention is **X towards the nose, Y towards the
   left ear, Z up**. FPz is at the front, on the midline, so it has a large X and Y = 0.
3. **Channel type.** A `.locs` file has no types, so this box is empty right after
   reading it. Here it already says `EEG` because I had set the types with 4.
4. **Set channel types** sets the type for many channels at once.
5. **Plot 2-D** draws the montage seen from above, to check it.
6. **Plot 3-D (xyz)** draws it in 3-D.
7. **Read locations** loads a file: `.locs`, `.elc`, `.sfp`, `.ced` and many more.
8. **Look up locs** fills positions from a template by matching the labels. Use this when
   your file has standard names but no coordinates (like the EDF file in Lesson 3).

Why the types matter: channels 2 and 6 (EOG1 and EOG2) are eye channels, not scalp
channels. Once they're marked `EOG`, you can pick channels by type instead of by number,
for example `pop_select(EEG, 'chantype', 'EEG')`, or when you choose which channels go into
the average reference and ICA in Course 2. In the dialog for **Set channel types** I typed
`2 6` with type `EOG`, then `1 3:5 7:32` with type `EEG`.

## Step 4 · Save

**File → Save current dataset as**, name it `my_recording.set`.

![The finished dataset](../images/c1_14_created_panel.png)

1. **154 events**
2. **Channel locations: Yes**

## The same four steps in code

```matlab
EEG = pop_importdata('dataformat', 'matlab', 'data', fullfile(out, 'my_recording.mat'), ...
                     'setname', 'my recording', 'srate', 128, 'nbchan', 0, 'xmin', 0);
EEG = pop_importevent(EEG, 'event', fullfile(out, 'my_events.txt'), ...
                      'fields', {'latency', 'type', 'position'}, 'skipline', 1, 'timeunit', 1);
EEG = pop_chanedit(EEG, 'load', {fullfile(out, 'my_channels.locs'), 'filetype', 'autodetect'});
EEG = pop_chanedit(EEG, 'settype', {'2 6', 'EOG'}, 'settype', {'1 3:5 7:32', 'EEG'});
EEG = pop_saveset(EEG, 'filename', 'my_recording.set', 'filepath', out);
```

## Check that it worked

Because we built it from the tutorial file, we can compare the two directly:

```matlab
isequal(single(EEG.data), single(S.data))                % 1: same signal
numel(EEG.event)                                          % 154
max(abs([EEG.event.latency] - [S.event.latency]))        % 0.0067 samples
unique({EEG.chanlocs.type})                               % 'EEG' 'EOG'
```

The latencies differ by less than a hundredth of a sample. That's only because I wrote
the times with 4 decimals; at 128 Hz one sample is 7.8 ms, so this is far below anything
that matters.
