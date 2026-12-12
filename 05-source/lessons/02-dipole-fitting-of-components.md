# Lesson 2 · Dipole fitting of independent components

A scalp map at one moment of an ERP is a sum of many sources, and one dipole can't
explain a sum. An independent component is different: its map is the projection of a
single source, fixed over the whole recording. If that source is a compact patch of
cortex, one dipole should explain its map almost perfectly. This lesson fits one dipole
to each of the 59 components of our participant, shows how to judge the fits, where the
brain components land, and one thing in EEGLAB's atlas lookup that you should not trust.

⏱ about 50 minutes · previous: [Lesson 1](01-forward-problem.md) · next: [Lesson 3](03-components-and-function.md)

---

## Step 1 · A decomposition that keeps every component

Course 3 removed eye and muscle components and interpolated the bad channel. For source
localization we need the decomposition itself, so
[`c5_decompose.m`](../code/c5_decompose.m) runs the Course 3 cleaning up to ICA and
ICLabel and stops there:

- **all components are kept**, so we can also see where the artifacts end up;
- **the bad channel is removed, not interpolated.** An interpolated channel is a weighted
  sum of its neighbours: it adds no information, and its "position" would be a fake
  measurement in the fit.

Everything else is as in Course 2: 250 Hz, a 1 Hz high-pass copy for ICA, Zapline-plus,
bad-channel detection on an average-referenced copy, average reference, Picard ICA on the
EEG channels at 125 Hz, ICLabel. Here one channel was bad (**FT8**), the data had rank
59, so ICA returned **59 components** for 60 EEG channels. ICA took about 2.5 minutes.

```matlab
P = struct('srate', 250, 'hp_analysis', 0.05, 'hp_ica', 1, 'srate_ica', 125);
[EEG, info] = c5_decompose(raw, P);       % raw: both runs merged, as in Course 3
info.bad, info.rank                        % {'FT8'}, 59
```

## Step 2 · Why components and dipoles fit together

ICA writes the data as $\mathbf{X} = \mathbf{A}\mathbf{S}$: each column $\mathbf{a}_k$ of
the mixing matrix $\mathbf{A}$ (`EEG.icawinv`) is the scalp map of component $k$, and row
$k$ of $\mathbf{S}$ its time course. If the component is one patch of cortex, then by
Lesson 1

$$\mathbf{a}_k \approx \mathbf{L}(\mathbf{r})\,\mathbf{q}$$

for one position $\mathbf{r}$ and one moment $\mathbf{q}$. Delorme et al. (2012) showed
that the more independent the components of a decomposition are, the more of them are
fitted well by a single dipole: independence and "dipolarity" go together, which is a
good sign that the components are physiological sources.

## Step 3 · The fit and residual variance

For a fixed position $\mathbf{r}$, the best moment is a linear least-squares problem:

$$\hat{\mathbf{q}}(\mathbf{r}) = \mathbf{L}(\mathbf{r})^{+}\,\mathbf{a}, \qquad \mathbf{L}(\mathbf{r})^{+} = (\mathbf{L}^\top\mathbf{L})^{-1}\mathbf{L}^\top$$

The position enters non-linearly, so DIPFIT searches it in two stages: a coarse grid
over the brain, keeping the grid point with the smallest error, then a non-linear
optimization from there (FieldTrip's `ft_dipolefitting`). The error is the **residual
variance**:

$$\mathrm{RV} = \frac{\lVert \mathbf{a} - \mathbf{L}(\hat{\mathbf{r}})\,\hat{\mathbf{q}} \rVert^2}{\lVert \mathbf{a} \rVert^2} \times 100\,\%$$

the share of the map the dipole does not explain. A common rule in EEGLAB work is to
trust a dipole below **15 %**. It is a convention, not a test: a low RV says the map *can* be made by one dipole, not that it *was*.

**Tools → Source localization using DIPFIT → Component dipole autofit**

![Autofit dialog](../images/c5_02_autofit_dialog.png)

1. Components: `1:59`, all of them.
2. Rejection threshold: `100`. EEGLAB's default is 40 %: fits above it are marked as
   rejected (their RV set to 1); I keep every fit, so I can show the bad ones too, and apply the 15 % rule myself.
3. *Remove dipoles outside the head*: off. Off also shows us what the artifacts do.
4. *Fit bilateral dipoles*: off for now (step 7).
5. **Ok**. 59 fits took 68 s.

```matlab
EEG = pop_multifit(EEG, 1:59, 'threshold', 100, 'dipoles', 1);
rv  = [EEG.dipfit.model.rv]';                                  % fraction, not %
pos = cell2mat(arrayfun(@(m) m.posxyz(1, :), EEG.dipfit.model', 'uni', 0));   % MNI, mm
```

## Step 4 · How good are the fits?

![Residual variance by ICLabel class](../figures/c5_rv_by_class.png)

Each dot is one component, grouped by its most probable ICLabel class.

| ICLabel class | Components | Median RV | RV < 15 % |
|---|---|---|---|
| Brain | 11 | 5.1 % | 9 |
| Eye or Muscle | 3 | 11.2 % | 2 |
| Other or Noise | 45 | 26.6 % | 9 |

Brain components are dipolar, almost all of them. "Other" components mostly are not:
many of them are mixtures, noise or small left-overs of a
59-component decomposition, and a single dipole can't make their maps. Two things to keep in mind:

- **Dipolar is not the same as brain.** The two eye components fit well (5.9 % and
  11.2 %), because the eye is a dipole too (the cornea is positive with respect to the
  retina). Nine "Other" components also fit under 15 %. RV and ICLabel answer different
  questions; use both.
- **The muscle component fits badly** (IC7, 36.7 %): a temporal muscle is a wide sheet
  outside the skull, not a point inside the brain.

Nine components are both brain (> 0.5) and dipolar (< 15 %): ICs 3, 4, 5, 8, 10, 13, 16,
19 and 35. Those are the ones I look at from now on.

## Step 5 · Where the components are

**Tools → Source localization using DIPFIT → Component dipole plot**

![Dipole plot dialog](../images/c5_03_dipplot_dialog.png)

1. Components: `[3 4 5 8 10 13 16 19 35]`. Empty means all.
2. Or an RV range instead, such as `0 15`.
3. The MRI to draw the dipoles on: the template, filled in by the head model settings.
4. *Normalized dipole length*: all dipoles drawn at the same length, so the direction is
   visible even for weak components.
5. More `dipplot` options; `'projlines','on'` draws lines to the three slices, which
   helps to read depth.

EEGLAB draws the dipoles inside the MRI, in a 3-D view you can turn with the mouse. For
the page I drew the same fits on the cortex points of the template from three sides:

![Dipoles of brain, eye and muscle components](../figures/c5_dipoles_glass.png)

The brain components fall into three groups: **occipital** (ICs 3, 4, 10), **central**
and **sensorimotor** (ICs 5, 8, 13, 19, 35) and **medial parietal** (IC16). The eye
components (red) sit low and in front, just behind the eyes: the head model has no eyes,
so the dipole lands on the nearest place inside the brain compartment that makes the
same map. The muscle component (amber) sits at the side of the head.

```matlab
pop_dipplot(EEG, [3 4 5 8 10 13 16 19 35], 'mri', EEG.dipfit.mrifile, ...
            'normlen', 'on', 'projlines', 'on');
pop_topoplot(EEG, 0, [1 3 5 13 16 7], 'ICs with dipoles', [2 3], 1, 'electrodes', 'off');
```

![Maps with dipoles](../images/c5_12_maps_dipoles.png)

The second plot puts the dipole, seen from above, on each map, with the RV in the title.

1. **IC5**: a negative pole over left centro-parietal cortex with a positive pole over the
   front: the dipole is tangential, pointing forward and up, under the zero line between
   the two poles.
2. **IC13**: the same shape on the right. Its RV is 5.1 %.
3. **IC7**: a muscle map, all its weight at the edge of the head. RV 37 %. Its "dipole"
   means nothing.

## Step 6 · Which area? A word of caution about atlas labels

EEGLAB can name the atlas area of each dipole with `eeg_compatlas`, which adds a field
`areadk` to every entry of `EEG.dipfit.model`. In EEGLAB 2026.1.0 the names are wrong for
our data. `eeg_compatlas` moves the cortex mesh into MNI space with
`EEG.dipfit.coord_transform` when that field is set. But that field holds the transform
of the *electrodes* (the −90° rotation of Lesson 1), not the one of the *mesh*, which
needs its own shift, rotation and a factor of 1000 from metres to millimetres. Mesh and
dipoles end up in different places, and the "nearest area" is a random neighbour.

I replicated the lookup outside MATLAB with both transforms to confirm it, then wrote
[`c5_dipole_area.m`](../code/c5_dipole_area.m): it moves the 5003 Colin27 cortex points into
MNI space with the mesh's own transform, finds the point closest to each dipole and
returns its Desikan-Killiany label and the distance.

```matlab
[area, dist] = c5_dipole_area(pos);           % pos: dipoles x 3, MNI mm
```

| IC | ICLabel | RV | MNI position (mm) | Nearest cortex area | Distance | `eeg_compatlas` says |
|---|---|---|---|---|---|---|
| 1 | Eye 0.92 | 5.9 % | [−4 32 −39] | medial orbitofrontal L | 4.2 mm | medial orbitofrontal L |
| 3 | Brain 0.97 | 2.4 % | [31 −55 −1] | lingual R | 10.3 mm | lateral occipital R |
| 4 | Brain 0.93 | 2.7 % | [5 −66 5] | lingual R | 2.4 mm | lateral occipital R |
| 5 | Brain 0.99 | 4.6 % | [−33 −35 35] | supramarginal L | 17.4 mm | superior parietal L |
| 8 | Brain 0.90 | 5.1 % | [−24 −13 32] | posterior cingulate L | 20.6 mm | superior parietal L |
| 10 | Brain 0.90 | 3.6 % | [−14 −87 17] | pericalcarine L | 11.4 mm | lateral occipital L |
| 13 | Brain 0.66 | 5.1 % | [36 −13 51] | precentral R | 5.4 mm | superior parietal R |
| 16 | Brain 0.97 | 7.1 % | [5 −36 43] | isthmus cingulate R | 1.6 mm | superior parietal R |
| 19 | Brain 0.60 | 9.4 % | [58 18 26] | precentral R | 3.0 mm | precentral R |
| 35 | Brain 0.93 | 8.0 % | [24 −31 39] | postcentral R | 19.2 mm | inferior parietal R |

Two lessons from this table:

- **The label is the label of the nearest cortex point, nothing more.** IC5, IC8 and IC35
  are 17 to 21 mm away from any cortex point: they sit in the white matter. That is
  common for equivalent dipoles. A patch of active cortex spread over a curved gyrus or
  over both walls of a sulcus is summarized by one dipole that tends to lie deeper than
  the patch, and a template head adds its own error. Read "supramarginal L, 17 mm" as
  "left parietal, near the central region", not as an anatomical finding.
- **Check any automatic label against the map and the dipole on the MRI.** IC13 is a
  right central component with a mu rhythm (Lesson 3): "precentral R" fits that;
  "superior parietal R" doesn't.

## Step 7 · One dipole or two symmetric ones?

Some sources are bilateral: the two occipital cortices often produce alpha together. For
such components, fit **two dipoles constrained to mirror positions** across the midline
(tick *Fit bilateral dipoles* in step 3's dialog, or `'dipoles', 2`).

| IC | One dipole | Two symmetric dipoles | Positions |
|---|---|---|---|
| 3 (occipital alpha) | 2.4 % | **1.6 %** | ±32, −64, −6 |
| 5 (left mu) | 4.6 % | 4.4 % | ±25, −39, 34 |
| 13 (right mu) | 5.1 % | 4.4 % | ±30, −26, 49 |

```matlab
B = pop_multifit(EEG, 3, 'threshold', 100, 'dipoles', 2);
B.dipfit.model(3).rv, B.dipfit.model(3).posxyz
```

A second dipole always lowers the RV a little, because the model has more freedom. The
question is whether it lowers it by a lot. For IC3 it removes a third of the unexplained
variance (2.4 → 1.6 %), and the alpha map is spread over both sides: a bilateral
occipital source is plausible. For IC5 and IC13 the gain is small, and the maps are
clearly one-sided: one dipole is the better description.

## Check

- You can say why a component map is a better target for one dipole than an ERP map
- You can write the RV formula and say what 15 % means and doesn't mean
- You know why the eye components fit well and the muscle component doesn't
- You know why `eeg_compatlas` gives wrong labels here, and what `c5_dipole_area` does instead
- You can decide, with numbers, whether a second symmetric dipole is worth it
