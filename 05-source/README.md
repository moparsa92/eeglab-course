# Course 5 · Source localization: dipoles, lead fields and eLORETA

Courses 3 and 4 measured the EEG on the scalp: an ERP over Pz, an alpha drop at C4. But
every electrode records a mixture of sources, spread out by the skull. This course goes
from the scalp to the brain. First the physics: how a source in the cortex makes a scalp
map, and why the way back has no unique answer. Then the tool that works best with
EEGLAB: one dipole fitted to each independent component. Then what those components do
in the task, which corrects one conclusion of Course 4. And finally distributed
solutions, minimum norm and eLORETA, tested where the answer is known and applied where
it isn't.

![Forward and inverse problem](figures/c5_forward_inverse.png)

## Lessons

| # | Lesson | What you'll do | Time |
|---|---|---|---|
| 1 | [From brain to scalp: the forward problem and the lead field](lessons/01-forward-problem.md) | dipoles, volume conduction, $\mathbf{v} = \mathbf{L}\mathbf{j} + \mathbf{n}$, head models, coregistration, why the inverse is not unique | 40 min |
| 2 | [Dipole fitting of independent components](lessons/02-dipole-fitting-of-components.md) | ICA with every component kept, residual variance, where the components are, an atlas-label bug, symmetric dipoles | 50 min |
| 3 | [From components back to function](lessons/03-components-and-function.md) | alpha and mu components, their power changes after the target, which components make the ERP (pvaf) | 45 min |
| 4 | [Distributed sources: minimum norm and eLORETA](lessons/04-distributed-sources-eloreta.md) | derive both, test them on simulated sources, eLORETA in EEGLAB, and how much the answer depends on $\lambda$ | 55 min |
| 5 | [The whole course as one script](lessons/05-script-and-summary.md) | run everything, check every number, what to take away | 20 min |

Every lesson follows the same pattern as the earlier courses: why, where to click
(numbered screenshot), the same step in code, the formula where there is one, and a short
check.

## What these data show

| Measure | Result |
|---|---|
| decomposition | 59 components from 60 EEG channels (FT8 bad); 58 channels have template positions |
| dipole fits | brain components: median RV 5.1 %, 9 of 11 below 15 %; "Other": median 26.6 % |
| occipital alpha | ICs 3, 4, 10, peaks at 10 Hz, dipoles in lingual and pericalcarine cortex, RV 2.4–3.6 % |
| sensorimotor mu | IC5 (left, 11 Hz, beta harmonic near 22 Hz) and IC13 (right, 10.5 Hz) |
| after the target | **both** mu components lose about 5 dB of alpha power by 600–1000 ms (C3/C4 in Course 4 suggested one side) |
| target ERP, 250–500 ms | no single generator; IC6 (broad central map) adds +0.80 of 2.34 µV at Pz; five components explain 68 % of the variance |
| simulated sources | minimum norm: 23 mm (cortex) and 44 mm (deep) peak errors; eLORETA 0 mm without noise, 14 and 37 mm with 5 % noise |
| eLORETA of component maps | the peak moves by up to 30 mm with the regularization; dipoles are the better tool for single components |

## Data

The same open dataset as Courses 3 and 4: Ribeiro & Castelo-Branco, OpenNeuro
[ds003690](https://openneuro.org/datasets/ds003690), participant sub-AB10, simple reaction
time task, licence CC0, 2 × 68 MB. Course 3, [Lesson 1](../03-time-domain/lessons/01-task-data-and-averaging.md)
says step by step where to get it; the course script also downloads it if it's missing.

## Software

MATLAB (tested with R2023b; `pagemtimes` and `pageinv` need R2022a or later) and
EEGLAB 2026.1.0 with the DIPFIT plugin (included), plus the Picard, Zapline-plus,
ICLabel and **Fieldtrip-lite** extensions (**File → Manage EEGLAB extensions**; the script
installs what is missing). `pwelch` needs the Signal Processing Toolbox. Templates (BEM,
MRI, electrodes, Colin27 cortex) ship with EEGLAB; no MRI of the participant is needed.

## Code

| File | |
|---|---|
| [`code/course5_source.m`](code/course5_source.m) | the whole course as one script |
| [`code/c5_decompose.m`](code/c5_decompose.m) | cleaning up to ICA and ICLabel, every component kept |
| [`code/c5_dipole_area.m`](code/c5_dipole_area.m) | correct atlas labels for dipoles |
| [`code/c5_eloreta.m`](code/c5_eloreta.m) | eLORETA inverse operator |

## Folders

```
05-source/
├── README.md          this page
├── lessons/           the five lessons
├── figures/           diagrams and data figures
├── images/            EEGLAB screenshots, numbered
├── code/              the script and its three functions
└── references.md      papers and datasets cited
```

[References](references.md) · previous: [Course 4 · Frequency and time-frequency](../04-frequency/README.md) · next: [Course 6 · Group statistics with STUDY](../06-group-study/README.md)
