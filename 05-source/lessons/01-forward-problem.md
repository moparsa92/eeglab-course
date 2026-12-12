# Lesson 1 · From brain to scalp: the forward problem and the lead field

A scalp map shows where the voltage is, not where the source is. A source on top of the
head can make its largest voltage over the ear, and two sources far apart can make almost
the same map. Before we can ask where a component or an ERP comes from, we need the
opposite direction first: given a source, what does every electrode measure? That is the
**forward problem**. It has one answer, it is linear, and everything in this course, dipole
fitting and distributed solutions alike, is built on it.

⏱ about 40 minutes · next: [Lesson 2](02-dipole-fitting-of-components.md)

---

## The idea in one picture

![Radial and tangential sources, forward and inverse](../figures/c5_forward_inverse.png)

**A** and **B** are a two-dimensional sketch, not a head model: the same source under the
same electrode, pointing up (radial) or sideways (tangential). The radial source puts one
pole over itself. The tangential source puts a positive pole on one side and a negative
pole on the other, and almost nothing directly above it. **C** is the plan of the course:
the forward problem goes from sources to electrodes; the inverse problem goes back, either
with one or two dipoles (Lesson 2) or with a current at every point of the cortex
(Lesson 4).

## Step 1 · What the EEG measures

The EEG comes mostly from postsynaptic currents in the apical dendrites of pyramidal
cells in the cortex. These cells are lined up in parallel, perpendicular to the cortical
surface, so when thousands of them are active at the same time their currents add up. A
patch of cortex of a few square centimetres, active together, is about the smallest thing
the scalp EEG can see (Nunez & Srinivasan, 2006). Seen from the electrodes, such a patch
behaves like one **current dipole**: a position $\mathbf{r}_0$ and a moment $\mathbf{q}$
(a direction and a strength, in A·m). Its direction is the direction of the cortical
surface normal, which is why a source in a sulcus wall (tangential) and one on a gyrus
crown (radial) look so different on the scalp.

At EEG frequencies the head can be treated as quasi-static: there are no delays, and the
potential everywhere follows from the currents at the same instant (Hämäläinen et al.,
1993). In an infinite medium of conductivity $\sigma$ the potential of a dipole is

$$V(\mathbf{r}) = \frac{1}{4\pi\sigma}\,\frac{\mathbf{q}\cdot(\mathbf{r}-\mathbf{r}_0)}{\lVert\mathbf{r}-\mathbf{r}_0\rVert^{3}}$$

It is positive in front of the dipole, negative behind it, falls with the square of the
distance, and is **linear in $\mathbf{q}$**. The real head is not infinite or uniform:
brain, skull and scalp conduct differently, and the skull conducts much worse than the
tissue around it. The skull spreads the current sideways before it reaches the scalp, so
even a small source makes a broad map. This is **volume conduction**, and it is why every
electrode picks up a mixture of many sources (Course 2, [Lesson 4](../../02-preprocessing/lessons/04-ica.md)
used the same fact to explain why ICA can unmix them).

## Step 2 · The lead field: $\mathbf{v} = \mathbf{L}\mathbf{j} + \mathbf{n}$

Because the potential is linear in the dipole moment, the voltages at all $m$ electrodes
produced by a unit dipole at point $i$, pointing along $x$, $y$ or $z$, fill an
$m \times 3$ matrix $\mathbf{L}_i$. Any dipole at that point gives
$\mathbf{v} = \mathbf{L}_i\mathbf{q}$. For $N$ candidate points on the cortex, put all of
them side by side:

$$\mathbf{v} = \mathbf{L}\,\mathbf{j} + \mathbf{n}, \qquad \mathbf{L} = [\,\mathbf{L}_1\ \mathbf{L}_2\ \cdots\ \mathbf{L}_N\,] \in \mathbb{R}^{m\times 3N}$$

$\mathbf{v}$ is the scalp vector at one moment (or one component map), $\mathbf{j}$ stacks
the three moments of every point, and $\mathbf{n}$ is noise. $\mathbf{L}$ is the **lead
field** (also called the gain matrix). Each column is the scalp map of one unit source.
It depends on two things only: the **head model** (shapes and conductivities) and the
**electrode positions**. It does not depend on the data.

The lead field must use the same reference as the data. Our data are average referenced,
so every column of $\mathbf{L}$ is average referenced too: subtract the mean over
electrodes, $\mathbf{L} \leftarrow (\mathbf{I} - \tfrac{1}{m}\mathbf{1}\mathbf{1}^\top)\mathbf{L}$.
FieldTrip does this for you; the warning *"the EEG data is not average referenced,
correcting this"* that DIPFIT prints is that step.

## Step 3 · The head model

Three kinds are in common use:

| Model | Shape | How it is solved | When |
|---|---|---|---|
| Spherical | 3 or 4 nested spheres | analytically, fast | quick fits, no MRI; poor at the base of the skull |
| BEM (boundary element) | surfaces of scalp, outer skull, inner skull, each with one conductivity | numerically, once per head | the usual choice for EEG |
| FEM (finite element) | a volume mesh, any conductivity per element | numerically, slow | holes, anisotropy, children's skulls |

Without an MRI of the participant we use a **template**: EEGLAB's *Template Boundary
Element Model (MNI)* is a three-layer BEM of the MNI head (FieldTrip's `standard_vol.mat`),
with the MNI brain for plotting and the 10-05 electrode positions that belong to it
(Fuchs et al., 2002; Oostenveld & Praamstra, 2001), computed with FieldTrip (Oostenveld
et al., 2011). A template puts the sources in the right lobe and sulcal
neighbourhood, not to the millimetre; Lesson 2 shows what that costs.

## Step 4 · Coregistration: electrodes and head model in one frame

Electrode positions and head model have to be in the same coordinate system, in the same
units. In Course 3, [Lesson 1](../../03-time-domain/lessons/01-task-data-and-averaging.md),
we looked the channel positions up in `standard_1005.elc`, the very
file that comes with the template BEM. So the positions are already on the template head,
and only the axes differ: EEGLAB's channel convention has $+x$ towards the nose, MNI has
$+x$ towards the right ear. A rotation of 90° about the vertical axis maps one onto the
other (written as $-\pi/2$ in DIPFIT's convention):

$$\texttt{coord\_transform} = [\,0\ 0\ 0\quad 0\ 0\ {-\pi/2}\quad 1\ 1\ 1\,]$$

(shifts in x, y, z; rotations about x, y, z in radians; scaling in x, y, z). With your own
digitized positions you'd instead fit a transform with the **Co-register** button, by
matching fiducials (nasion and ears) or by aligning the cloud of electrodes to the scalp.

Two channels of this cap, **CB1 and CB2** (over the cerebellum), are not part of the 10-05
system and have no template position. They stay in the data but can't be used for
fitting: DIPFIT uses **58** of the 60 EEG channels (FT8 was removed as a bad channel in
Lesson 2, step 1).

**Tools → Source localization using DIPFIT → Head model and settings**

![DIPFIT settings](../images/c5_01_dipfit_settings.png)

1. **Template Boundary Element Model (MNI)**. Output coordinates: MNI.
2. The three files that go with it: the BEM (`standard_vol.mat`), the MRI used only for
   plotting (`standard_mri.mat`) and the template electrodes (`standard_1005.elc`).
3. The transform from your channel positions to the head model. Type
   `0 0 0 0 0 -1.5708 1 1 1`.
4. **Co-register** opens a 3-D view of electrodes on the scalp, to check the alignment
   or to fit a transform. Tick *No Co-Reg.* only if your positions are already in MNI
   coordinates.
5. Channels to leave out of the fit. Here: the EOG channels, which are not on the scalp
   (click `...` and pick them, or leave it empty and use `'chansel'` in code).
6. **Ok**.

```matlab
eegi = find(strcmp({EEG.chanlocs.type}, 'EEG'));          % scalp channels only
EEG  = pop_dipfit_settings(EEG, 'model', 'standardBEM', ...
           'coord_transform', [0 0 0 0 0 -pi/2 1 1 1], 'chansel', eegi);
numel(EEG.dipfit.chansel)                                  % 60 here; CB1, CB2 drop out at fitting
```

## Step 5 · Looking at the lead field

To see the lead field itself I computed it on EEGLAB's cortex mesh: 5003 points of the
Colin27 brain, each labelled with an area of the Desikan-Killiany atlas (Desikan et al.,
2006). That gives $\mathbf{L}$ of size $58 \times 15009$. Lesson 4 shows the dialog; in
code it is one line:

```matlab
hmf = fullfile(fileparts(which('eeglab')), 'functions', 'supportfiles', ...
               'head_modelColin27_5003_Standard-10-5-Cap339.mat');
S   = pop_select(EEG, 'time', [0 10]);                    % the lead field doesn't need the data
S   = pop_leadfield(S, 'sourcemodel', hmf, 'sourcemodel2mni', ...
          [0 -26.6046230000 -46 0.1234625600 0 -1.5707963000 1000 1000 1000]);
L   = cat(3, S.dipfit.sourcemodel.leadfield{:});        % 58 x 3 x 5003
L   = L - mean(L, 1);                                    % average reference
```

![Lead field and the inverse problem](../figures/c5_leadfield_inverse.png)

**A1–A3** are the three columns of $\mathbf{L}_i$ for the cortex point closest to IC13's
dipole (Lesson 2), in the right hand area of the motor cortex (MNI [41 −10 52]). The $x$ column (pointing to the right ear) and the $y$
column (pointing to the nose) are tangential here: a positive and a negative pole on
either side of the source. The $z$ column (pointing up) is close to radial: one pole right
above it. Same place, three very different maps. A scalp maximum is only above its source
when the source is radial.

**B** shows the singular values of $\mathbf{L}$. 58 numbers describe 15009 unknowns, so at
most 58 independent combinations of sources can be seen at all; the rest of the
15009-dimensional space produces no scalp signal. The last singular value is essentially
zero because the average reference removes one dimension: 57 are left. The others fall by
a factor of about 128 from the first to the 57th, so some source patterns reach the
scalp more than a hundred times more weakly than others. Panels C and D come in Lesson 4.

## Step 6 · Why the inverse problem has no unique answer

The forward problem has exactly one answer. The inverse problem, from $\mathbf{v}$ back to
$\mathbf{j}$, does not, for two reasons:

- **Too few equations.** 57 independent measurements, 15009 unknowns. For any solution
  $\mathbf{j}$ you can add any $\mathbf{j}_0$ with $\mathbf{L}\mathbf{j}_0 = \mathbf{0}$ and
  the scalp won't notice.
- **Silent sources exist even with infinitely many electrodes.** Helmholtz showed in 1853
  that a distribution of currents inside a conductor can't be recovered from the potential
  on its surface. Some configurations, such as a closed shell of radial dipoles, make no
  field outside at all.

So every inverse method adds an assumption. **Dipole fitting** assumes that one or two
point sources explain the map (Lesson 2). **Minimum norm** and **eLORETA** assume the
current is spread over the cortex and pick, among all solutions, the one that is smallest
or smoothest in a defined sense (Lesson 4). The answer is only as good as the assumption,
and the assumption has to suit the data.

## Check

- You can say why a tangential source makes its largest voltage beside it, not above it
- You can write $\mathbf{v} = \mathbf{L}\mathbf{j} + \mathbf{n}$ and say what one column of
  $\mathbf{L}$ is
- You know the two things the lead field depends on, and that it doesn't depend on the data
- You know why the coordinate transform here is only a rotation, and why CB1 and CB2 drop out
- You can give both reasons why the inverse problem has no unique answer
