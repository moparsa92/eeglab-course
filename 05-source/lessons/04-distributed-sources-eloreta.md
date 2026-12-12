# Lesson 4 · Distributed sources: minimum norm and eLORETA

A dipole fit assumes one or two point sources and asks where they are. A distributed
solution assumes nothing about the number of sources: it puts a dipole at every one of
the 5003 cortex points and solves for all of them at once. Lesson 1 showed that this
problem has infinitely many solutions, so each method adds a rule that picks one. This
lesson derives two of them, the minimum norm and eLORETA, tests them on simulated sources
where the answer is known, runs eLORETA in EEGLAB, and then applies it to our components,
where the answer depends more on one parameter than you might like.

⏱ about 55 minutes · previous: [Lesson 3](03-components-and-function.md) · next: [Lesson 5](05-script-and-summary.md)

---

## Step 1 · The lead field on the cortex, in EEGLAB

**Tools → Source localization using DIPFIT → Distributed source Leadfield matrix**

![Lead field dialog](../images/c5_04_leadfield_dialog.png)

1. The source model. EEGLAB offers two cortical surfaces and two volume grids; the dialog
   opened on *Volumetric source model: LORETA-KEY*. I chose **Surface source model:
   Colin27 (with Desikan-Kilianny atlas)**: 5003 points on the cortex of the template
   brain, each with an atlas label.
2. The transform from the source model to MNI coordinates. When you pick the Colin27
   surface, EEGLAB fills one in. I typed the one from `pop_leadfield`'s help, which is
   also the one `eeg_compatlas` uses: `0 -26.6046 -46 0.1235 0 -1.5708 1000 1000 1000`
   (a shift, a rotation, and metres to millimetres). The two differ by a few millimetres.
3. **Ok**. It took about 8 s.

The lead field doesn't depend on the data, but `pop_leadfield` and the eLORETA function
work on a dataset, and the eLORETA function (step 5) runs a spectral analysis over the
whole dataset before it uses only the component maps. On our 17 minutes of continuous
data that step took so long that I stopped it. **Select a 10 s copy first**; the result
is the same, because only `EEG.icawinv` is used.

```matlab
S = pop_select(EEG, 'time', [0 10]);
S = pop_leadfield(S, 'sourcemodel', hmf, 'sourcemodel2mni', ...
        [0 -26.6046230000 -46 0.1234625600 0 -1.5707963000 1000 1000 1000]);
L = cat(3, S.dipfit.sourcemodel.leadfield{:});      % 58 x 3 x 5003
L = L - mean(L, 1);                                  % average reference
```

## Step 2 · The minimum-norm solution

Among all current distributions that explain the data, take the one with the least
total current. With noise, trade the fit against the size of the solution:

$$\hat{\mathbf{j}} = \arg\min_{\mathbf{j}}\ \lVert \mathbf{v} - \mathbf{L}\mathbf{j} \rVert^2 + \alpha\,\lVert \mathbf{j} \rVert^2
\quad\Longrightarrow\quad
\hat{\mathbf{j}} = \mathbf{L}^\top \big(\mathbf{L}\mathbf{L}^\top + \alpha\,\mathbf{I}\big)^{-1}\mathbf{v}$$

(Hämäläinen & Ilmoniemi, 1994). The second form only needs the inverse of an
$m \times m$ matrix, 58 × 58 here, not of a 15009 × 15009 one. $\alpha$ is the
regularization. I write it as a fraction $\lambda$ of the mean eigenvalue of
$\mathbf{K} = \mathbf{L}\mathbf{L}^\top$, $\alpha = \lambda\,\mathrm{tr}(\mathbf{K})/m$, so
that $\lambda$ doesn't depend on units; FieldTrip uses the same convention.

```matlab
m   = size(L, 1);  L2 = reshape(L, m, []);         % 58 x 15009
K   = L2 * L2';
M   = L2' / (K + 0.05 * trace(K) / m * eye(m));     % 15009 x 58, lambda = 5 %
j   = M * v;                                        % v: a 58 x 1 scalp vector
amp = sqrt(sum(reshape(j, 3, []).^2, 1))';          % |j| at each of the 5003 points
```

**Its weakness is depth.** A deep source has small lead-field columns: it must be strong
to make any scalp signal. Small total current is easier to get from superficial points,
so the minimum norm moves deep sources up to the surface.

## Step 3 · eLORETA

Weighted minimum norm replaces $\lVert\mathbf{j}\rVert^2$ by
$\sum_i \mathbf{j}_i^\top \mathbf{W}_i\,\mathbf{j}_i$, with a 3 × 3 weight matrix
$\mathbf{W}_i$ per point:

$$\hat{\mathbf{j}}_i = \mathbf{W}_i^{-1}\mathbf{L}_i^\top \big(\mathbf{K}_W + \alpha\,\mathbf{I}\big)^{+}\,\mathbf{v},
\qquad \mathbf{K}_W = \sum_{i} \mathbf{L}_i\,\mathbf{W}_i^{-1}\mathbf{L}_i^\top$$

$\mathbf{W}_i = \mathbf{I}$ is the plain minimum norm. **Exact low-resolution
electromagnetic tomography** (eLORETA; Pascual-Marqui, 2007; Pascual-Marqui et al.,
2011) chooses the weights so that they satisfy

$$\mathbf{W}_i = \Big[\,\mathbf{L}_i^\top \big(\mathbf{K}_W + \alpha\,\mathbf{I}\big)^{+}\,\mathbf{L}_i\,\Big]^{1/2}$$

Both sides contain the weights, so they are found by iteration: start with
$\mathbf{W}_i = \mathbf{I}$, compute $\mathbf{K}_W$, update every $\mathbf{W}_i$, repeat
until nothing changes. With these weights, a single source anywhere in the model, without
noise, is estimated with its maximum exactly at the right point (Pascual-Marqui, 2007). That is the "exact" in
the name. It doesn't make the image sharp: the estimate is still a blur of a few
centimetres around the peak ("low resolution").

[`c5_eloreta.m`](../code/c5_eloreta.m) is my implementation, written to follow FieldTrip's
`mkfilt_eloreta`; it is about 25 lines. With `pagemtimes` it runs 50 iterations for 5003
points in seconds.

```matlab
T   = c5_eloreta(L, 0.05, 50);                       % 15009 x 58
amp = sqrt(sum(reshape(T * v, 3, []).^2, 1))';
```

## Step 4 · A test where the answer is known

Before trusting either method on real data, give it a source we placed ourselves: one
dipole at a cortex point, pointing in the direction that makes the strongest scalp map,
with the scalp vector computed from the lead field. Panels C and D of the figure from
Lesson 1 show the result with $\lambda$ = 5 % and no noise:

![Lead field and the inverse problem](../figures/c5_leadfield_inverse.png)

| Simulated source | Minimum norm: peak error | eLORETA: peak error | eLORETA, 5 % noise |
|---|---|---|---|
| right hand area, [41 −10 52] | 23 mm | 0 mm | 14 mm |
| deep, midline cingulate, [4 −36 44] | 44 mm | 0 mm | 37 mm |

(The positions are the cortex points closest to the dipoles of IC13 and IC16. "5 %
noise": random noise with 5 % of the signal's power, average referenced, one draw with a
fixed seed.)

Without noise, the minimum norm puts the superficial source 23 mm off and pulls the deep
one 44 mm up to the top of the brain (panel C2). eLORETA puts both maxima exactly on the
right point (D1, D2): the zero-error property. Add a little noise and the picture
changes: the superficial source moves 14 mm, the deep one 37 mm. A deep source has a
weak lead field, so a small amount of noise is already a large part of its signal. Look
at the colours too: even without noise a large part of the hemisphere is lit. The
**maximum** is right; the **extent** is not the extent of the source.

## Step 5 · eLORETA of a component in EEGLAB

**Tools → Source localization using DIPFIT → Distributed source component modelling**

![Component eLORETA dialog](../images/c5_05_loreta_dialog.png)

1. The component, `13`. One figure per component.
2. Options for FieldTrip's `ft_sourceanalysis`: `'method', 'eloreta'`. FieldTrip's default
   regularization for eLORETA is $\lambda$ = 0.05, the same convention as mine.
3. Options for `ft_sourceplot`: `'method', 'slice'` draws the result on axial slices.

What the function does: it puts the outer product of the component map with itself,
$\mathbf{a}\mathbf{a}^\top$, where FieldTrip expects a cross-spectral matrix, and asks
eLORETA for the power at every point. That is the squared amplitude
$|\hat{\mathbf{j}}_i|^2$ of the eLORETA solution for the map $\mathbf{a}$.

```matlab
pop_dipfit_loreta(S, 13);                % S: the 10 s copy with the lead field
```

![eLORETA of IC13 in EEGLAB](../images/c5_20_eloreta_ic13.png)

1. The highest values are in the right hemisphere, high on the central region, the same
   region as IC13's dipole (right precentral). The slices also show weaker activity spread
   well beyond that region; that is the low resolution of Step 4, not extra sources.

## Step 6 · Component maps: how much the answer depends on $\lambda$

I ran my implementation on the maps of four components with good dipoles and measured
how far the eLORETA maximum is from the fitted dipole:

![eLORETA of four components, two regularizations](../figures/c5_eloreta_components.png)

| $\lambda$ | IC3 (occipital alpha) | IC13 (right mu) | IC5 (left mu) | IC16 (medial parietal) |
|---|---|---|---|---|
| 1 % | 25 mm | 39 mm | 46 mm | 37 mm |
| 5 % | 20 mm | 39 mm | 47 mm | 37 mm |
| 20 % | 17 mm | 26 mm | 47 mm | 37 mm |
| 100 % | 14 mm | 9 mm | 26 mm | 35 mm |

Distance in mm between the eLORETA maximum and the dipole of Lesson 2.

This does not look like the simulation, and the reason is instructive. In the
simulation the map came from the same lead field that the inverse uses. A real component
map doesn't: the head is a template, the electrode positions are template positions, and
even a good dipole leaves 2 to 7 % of the map unexplained. With little regularization,
eLORETA works hard to explain that unexplained part too, and puts strong currents
wherever a small change of the map is cheap to make, which is often at the edge of the
source space, at the top of the brain. With more regularization it explains less of the
map and the maximum moves closer to the dipole (IC13: 9 mm at 100 %), but the image
gets broader. IC16, a deep medial component, stays far from its dipole at every
$\lambda$.

What I take from this:

- **A distributed solution is a picture of a region, not a coordinate.** Report the
  lobe or the region that is clearly highest, not the peak voxel.
- **Look at more than one $\lambda$.** If the conclusion changes with it, it was not a
  conclusion. With real noise in real data (not component maps), choose $\lambda$ from the
  signal-to-noise ratio of the whitened data (MNE-Python uses $1/\mathrm{SNR}^2$ with
  SNR = 3 by default; Gramfort et al., 2013), or by cross-validation.
- **For a single component, a dipole is usually the better tool.** One component, one
  source: that is exactly the assumption a dipole makes. Distributed methods are for data
  that are mixtures (an ERP at one moment, a spectrum over channels) or for sources you
  expect to be extended.

## Which method when

| | Dipole fit | Minimum norm | eLORETA |
|---|---|---|---|
| Assumes | 1–2 point sources | small total current | small weighted current |
| Answer | position, direction, strength | current at every point | current at every point |
| Deep sources | fine, if the map is clean | pulled to the surface | no bias without noise |
| Good for | ICA components | superficial, extended sources | mixtures, unknown number of sources |
| Main risk | wrong number of dipoles | depth bias | low resolution, choice of $\lambda$ |

All three get better with an individual head model and digitized electrodes. With a
template, as here, expect errors of the order of a centimetre or two at best.

## Check

- You can derive the minimum-norm formula and say why it needs only a 58 × 58 inverse
- You can say why the minimum norm puts deep sources near the surface
- You can state the eLORETA property exactly: what is exact, and under which conditions
- You know why the eLORETA function in EEGLAB should get a short copy of the data
- You can explain why eLORETA of a real component map depends on $\lambda$ while a
  simulated map doesn't
