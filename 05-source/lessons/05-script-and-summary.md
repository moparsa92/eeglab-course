# Lesson 5 · The whole course as one script, and what to take away

Everything in Lessons 1 to 4 runs from one script,
[`course5_source.m`](../code/course5_source.m). This lesson explains how it is organised,
lists every number it should print, and ends with what I'd want to remember from this
course.

⏱ about 20 minutes · previous: [Lesson 4](04-distributed-sources-eloreta.md)

---

## The files

| File | What it does |
|---|---|
| [`course5_source.m`](../code/course5_source.m) | the whole course, sections A1 to C2 |
| [`c5_decompose.m`](../code/c5_decompose.m) | the Course 3 cleaning up to ICA and ICLabel, keeping every component and not interpolating |
| [`c5_dipole_area.m`](../code/c5_dipole_area.m) | the atlas area of the cortex point nearest to each dipole (instead of `eeg_compatlas`, Lesson 2, step 6) |
| [`c5_eloreta.m`](../code/c5_eloreta.m) | the eLORETA inverse operator (Lesson 4, step 3) |

Set `dataroot` at the top to your data folder. If the two ds003690 runs are not there,
the script downloads them. The first run makes and saves the ICA decomposition, which
takes most of the time; later runs load it. The script installs the Picard, Zapline-plus
and Fieldtrip-lite extensions if they're missing. All settings sit in the struct `P` at
the top, including the component numbers.

## How it is organised

| Section | Lesson | What it does |
|---|---|---|
| A1 | 2 | load both runs, clean, ICA and ICLabel with every component kept; save `..._ica.set` |
| A2 | 1, 2 | DIPFIT settings (template BEM, rotation, 58 channels), one dipole per component, atlas areas, RV by class |
| A3 | 2 | two symmetric dipoles for ICs 3, 5 and 13; save `..._dipfit.set` |
| A4 | 2 | `dipplot` of the nine brain components, maps with dipoles |
| B1 | 3 | component spectra, the alpha and mu components |
| B2 | 3 | ERSP of the brain components after the target; the EEGLAB plot of IC13 |
| B3 | 3 | the target ERP: back-projections at Pz and `envtopo` sorted by pvaf |
| C1 | 4 | lead field on the Colin27 cortex (10 s copy), eLORETA of IC13 in EEGLAB |
| C2 | 1, 4 | singular values; minimum norm and eLORETA by hand: simulated sources and component maps for four values of $\lambda$ |

On my laptop the whole script ran in about 8 minutes from scratch, ICA included.

## The component numbers

ICA has no natural order, and EEGLAB sorts components by the variance they explain. If
your decomposition differs from mine even slightly, the numbers can change: the left mu
component may be IC6 instead of IC5. That's why the component numbers are in `P` and not
in the code: **look at the maps and spectra first, then set them.** `c5_decompose` fixes
the random seed, and two runs on my laptop gave identical components; another MATLAB
version or computer may not.

## What it should print

These are the numbers from my verification run: a fresh MATLAB session, the ICA and
DIPFIT files moved away, the script run from start to end. Every number in Lessons 1 to 4
comes from this run.

| Tag | Value |
|---|---|
| `[ica]` | bad channel FT8; rank 59; 59 components from 60 EEG channels |
| `[set]` | no template position: CB1 CB2; 58 channels used for fitting |
| `[fit]` | 59 components in 68 s; RV < 15 %: 20; of these with brain > 0.5: 3 4 5 8 10 13 16 19 35 |
| `[fit]` | median RV by top class: Brain 5.1 % (n = 11), Eye/Muscle 11.2 % (n = 3), Other 26.6 % (n = 45) |
| `[ic]` | one line per component; for example IC13 Brain 0.66, RV 5.1 %, [36 −13 51], precentral R, 5.4 mm |
| `[fit2]` | two symmetric dipoles: IC3 1.6 % (one: 2.4 %), IC5 4.4 % (4.6 %), IC13 4.4 % (5.1 %) |
| `[spec]` | IC5 11.0 Hz (11.3 ×), IC3 10.0 Hz (7.1 ×), IC4 10.0 Hz (5.5 ×), IC10 10.0 Hz (5.4 ×), IC13 10.5 Hz (5.2 ×); IC5 beta peak 22 Hz |
| `[icersp]` | 100 epochs; IC5 alpha −5.07 / −5.17 dB, IC13 −3.23 / −5.27 dB (300–600 / 600–1000 ms) |
| `[erp]` | 95 epochs; Pz 250–500 ms 2.24 µV, 2.34 µV without ICs 1, 2, 7; IC6 adds +0.80 µV |
| `envtopo` | pvaf IC6 22.58 %, IC4 18.36 %, IC5 16.89 %, IC9 15.91 %, IC16 14.37 %; five together 68.39 % |
| `[lf]` | 5003 source points, 58 channels, 8 s; eLORETA of IC13 in 65 s |
| `[inv]` | singular values: first / 57th 128; last / first 9.4 × 10⁻¹⁷ |
| `[inv]` | hand area: minimum norm 23 mm, eLORETA 0 mm, with 5 % noise 14 mm; deep: 44, 0, 37 mm |
| `[inv]` | $\lambda$ 5 %: IC3 20, IC13 39, IC5 47, IC16 37 mm; $\lambda$ 100 %: 14, 9, 26, 35 mm |

The warnings FieldTrip prints (`use cfg.headmodel instead of cfg.hdmfile`, `the EEG data
is not average referenced, correcting this`) are expected and harmless.

## What to take away

1. **A scalp map is not a source map.** Volume conduction spreads every source over the
   whole head, and a tangential source has its largest voltage beside it, not above it.
2. **The forward problem is linear and unique:** $\mathbf{v} = \mathbf{L}\mathbf{j} +
   \mathbf{n}$. The lead field depends on the head model and the electrode positions,
   and it must be referenced like the data.
3. **The inverse problem is not unique.** Every method adds an assumption. Choose the
   method whose assumption suits the data.
4. **ICA and dipoles belong together.** A component's map is one source's projection, so
   one dipole often explains it to within a few percent. Brain components here: median
   RV 5 %.
5. **RV says the map *can* be a dipole, not that it *is* a brain source.** Eye
   components fit well too. Use RV and ICLabel together.
6. **Don't trust automatic labels without looking.** In EEGLAB 2026.1.0,
   `eeg_compatlas` gives wrong areas for coregistered data; and even a right label is
   only the nearest cortex point, sometimes 2 cm away.
7. **Components can change a channel-level conclusion.** The alpha drop that looked
   one-sided at C3 and C4 is bilateral in the two mu components.
8. **The ERP is a sum of several sources.** pvaf and the size at one channel answer
   different questions; neither value adds up to 100 %.
9. **eLORETA's zero error holds without noise, for one source, with the right head
   model.** On real component maps the peak can move by centimetres with $\lambda$.
   Report regions, try more than one $\lambda$, and for single components prefer a dipole.

Next, Course 6 takes all of this from one person to a group: EEGLAB's STUDY, and
statistics across participants.
