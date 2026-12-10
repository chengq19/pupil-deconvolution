# Pupil dilation deconvolution — EyeLink pipeline and MATLAB reimplementation

Analysis code for recovering discrete attentional "pulses" from continuous pupil
dilation recordings, written for a psychophysics experiment on eccentricity and
time perception (PhD, National University of Singapore).

Two things are in here:

1. **A complete pipeline** that takes raw EyeLink `.asc` output through blink and
   saccade rejection, epoching, baseline normalisation and downsampling, to a
   deconvolved estimate of pulse strength over time.
2. **A reimplementation in MATLAB** of a deconvolution method published in R, with
   the comparison that checks the two agree.

## Why the reimplementation

The deconvolution method is Wierda, van Rijn, Taatgen & Martens's, published with
R code. The rest of the analysis for this experiment was in MATLAB, and moving
the data back and forth per trial was not practical at the number of iterations
the method needs.

Reimplementing it meant choosing an optimiser. The original uses R's
`constrOptim`; the MATLAB version uses Nelder–Mead through `fminsearchbnd`, which
needed bounded parameters and repeated restarts from random starting points,
because a single run can settle in a local minimum and report a plausible fit
that is not the best one available.

Porting a fitting routine is only half the job. `validation/compare_r_matlab.m`
fits the same trace with both implementations and compares the residual sum of
squares — the quantity each one is actually minimising — rather than comparing
parameter values and hoping. 

## The pipeline

Run in order. Each stage writes to disk and the next reads from it.

| | Script | What it does |
|---|---|---|
| 1 | `pipeline/asc2mat.m` | Parses raw EyeLink `.asc` samples into a numeric matrix; empty and `.` fields become `NaN` |
| 2 | `pipeline/pupil_blink_remove.m` | Reads the EyeLink event file and removes blink intervals, including blinks nested inside saccade events |
| 3 | `pipeline/pupil_extract.m` | Pulls sampling rate and stimulus onsets out of the event file |
| 4 | `pipeline/pupil_epoch.m` | Cuts the continuous record into baseline, standard and target windows per trial |
| 5 | `pipeline/remove_trials.m` | Drops trials with saccades, or with blinks at a stimulus onset |
| 6 | `pipeline/rename_epoch_files.m` | Renumbers the surviving trials consecutively |
| 7 | `pipeline/pupil_downsample_norm.m` | Downsamples to 100 Hz and normalises each trial against its own baseline |
| 8 | `pipeline/pd_deconvolution.m` | Runs the deconvolution, restarting it 400 times per condition and averaging |
| 9 | `pipeline/graph_eye_data_pred.m` | Plots model against data, and pulse strength with standard errors |

## The model

| File | What it is |
|---|---|
| `model/func_prf.m` | Hoeks & Levelt pupillary response function (Erlang gamma) |
| `model/func_pupil_model_strength.m` | Predicted trace: pulses convolved with the response function, plus a linear drift term |
| `model/func_pupil_optim_slope.m` | The fit — bounded Nelder–Mead over pulse strengths and slope, minimising squared error |
| `model/func_prf_deconvo.m` | Wrapper returning the fitted parameters |

## Try it without data

```matlab
cd example
demo_recover_known_pulses
```

This builds a pupil trace from two pulses of known strength, adds noise, and then
recovers the pulses from it. The printed table compares what went in with what
came back out. No participant data is needed, and nothing but the model functions
is used.

## Dependency

fminsearchbnd by John D'Errico, from the MATLAB File Exchange:

https://www.mathworks.com/matlabcentral/fileexchange/8277-fminsearchbnd-fminsearchcon

It is not redistributed here. Download it, read the licence linked on that page, and add it to your MATLAB path before running anything in model/, validation/ or example/.

## Credit

The deconvolution method, and the R implementation this one was checked against:

> Wierda, S. M., van Rijn, H., Taatgen, N. A., & Martens, S. Pupil dilation
> deconvolution reveals the dynamics of attention at high temporal resolution.

The pupillary response function:

> Hoeks, B., & Levelt, W. J. M. (1993). Pupillary dilation as a measure of
> attention: a quantitative system analysis. *Behavior Research Methods,
> Instruments, & Computers*, 25, 16–26.

Please cite Wierda et al. for any work using this method. Their original R code
is not redistributed here; see their SourceForge project for it.

## What is not here

No participant data. The recordings this was written for are not mine to publish
and are not covered by the ethics approval for release.

Known rough edges are listed in [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).
This is research code, written to be run by the person who wrote it; it has been
tidied for reading but not rewritten.

## Licence

MIT, for the code in this repository. See `LICENSE`. The dependency and the method
carry their own terms.
