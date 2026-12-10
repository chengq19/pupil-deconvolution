# Known issues

This is research code. It has been tidied for reading, not rewritten. The
following are known and left deliberately, so that what is here is still
recognisably the code that produced the results.

## Paths

Several scripts navigate with `cd ../..` partway through, and expect a particular
folder layout around them (`Raw Data (Samples)`, `Raw Data (Events)`, `Results`,
and a `Subject List for Analysis.xlsx` naming the participants to include).
The R scripts in the original set also contained an absolute `setwd()`.

Running these on another machine means recreating that layout or editing the
paths. A rewrite onto a single configuration file would be the right fix and has
not been done.

## Experiment-specific constants

Target durations, eccentricity conditions, block letters and trial counts are
written into each script as literals. They belong to one experiment.

## Fixed since the code was in use

- `pd_deconvolution.m` wrote the fit parameters over the model data file,
  because the second `save` named the wrong path variable.
- `asc2mat.m` and `graph_eye_data_pred.m` were both left looping over a single
  hard-coded participant, with the real loop commented out.
- `asc2mat.m` did not reset `data_raw` between files, so a shorter recording
  inherited trailing rows from a longer one read before it.
- `compare_r_matlab.m` referred to a variable that had been commented out, and
  took one slope per iteration with `unique`, which silently drops duplicates
  and reorders; it now indexes the slopes directly.
- `strread` and the `BufSize` option to `textscan` were removed from MATLAB some
  releases ago. Both have been replaced with `strsplit` and a plain `textscan`.

## Not verified on a current MATLAB

The changes above were made by reading, not by running — there was no MATLAB
licence to hand. Run `example/demo_recover_known_pulses.m` first; it exercises
the model functions end to end and needs no data.
