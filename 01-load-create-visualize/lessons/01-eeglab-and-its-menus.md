# Lesson 1 · Starting EEGLAB and finding your way around

Everything in this series happens inside one window, so it's worth spending five minutes
learning what that window is telling you before we load anything.

⏱ about 10 minutes · next: [Lesson 2](02-load-a-dataset.md)

---

## What you need

- MATLAB (I used R2023b; anything from R2019b on should work)
- EEGLAB 2026.1.0 from [sccn.ucsd.edu/eeglab](https://sccn.ucsd.edu/eeglab/download.php)
- The tutorial dataset `eeglab_data.set`, which ships with EEGLAB in the `sample_data` folder

Unzip EEGLAB somewhere without spaces in the path, then in MATLAB:

```matlab
cd('C:\path\to\eeglab2026.1.0')   % your own folder
eeglab
```

Only call `eeglab` from its own folder the first time. It adds its subfolders to the path
for this session. If you want it on the path permanently, use `savepath` after the first
start, but never add the EEGLAB subfolders by hand: that causes function name clashes.

## The main window

![EEGLAB with no dataset](../images/c1_01_eeglab_empty.png)

1. **The menus.** Each one groups a kind of work:
   - **File**: import, load and save data, plugins, history scripts
   - **Edit**: look at and change the parts of a dataset (its name, events, channels)
   - **Tools**: everything that changes the data itself (filtering, ICA, epoching and so on)
   - **Plot**: every way of looking at the data; none of these change it
   - **Study**: groups of datasets (Course 6)
   - **Datasets**: switch between datasets held in memory
2. **No current dataset.** The blue panel always describes the dataset you're working on.
   Right now it's empty and shows a short list of suggested first steps.

A habit that will save you a lot of confusion later: the panel is the quickest check you
have. After every step, glance at it and make sure the numbers are what you expected.

## Plugins used in this course

EEGLAB keeps file readers and some tools in plugins. Open **File → Manage EEGLAB
extensions** to see and install them. For Course 1 we need:

| Plugin | What it is for | In 2026.1.0 |
|---|---|---|
| EEG-BIDS | importing BIDS datasets | included |
| firfilt, clean_rawdata, ICLabel, dipfit | Course 2 onward | included |
| Biosig | EDF, EDF+, BDF and GDF files | install it |
| bva-io | BrainVision files | install it |

You can install the two missing ones from the extension manager, or from the command line:

```matlab
plugin_askinstall('Biosig', 'sopen', true);
plugin_askinstall('bva-io', 'pop_loadbv', true);
```

The second argument is a function from the plugin: if MATLAB can already find it, nothing
is installed. For Biosig I check for `sopen` (the Biosig file reader) rather than
`pop_biosig`, because a `pop_biosig.m` file comes with core EEGLAB even when the plugin
itself is missing, and then the install would be skipped.

## Check

Type `which pop_loadbv` and `which sopen` in MATLAB. Both should print a path inside
`eeglab2026.1.0/plugins`. If one prints "not found", restart EEGLAB and install it again.
