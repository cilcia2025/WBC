# WBC – Wavelet Bias Correction (release v1.1)

WBC is a free, standalone software package for correcting systematic bias in climate model simulations with the Wavelet Bias Correction (WBC) method. WBC corrects the amplitude and phase of a series in the time–frequency domain with the continuous wavelet transform (CWT, bump wavelet), and corrects the trend through its mean and standard deviation.

Release v1.1 offers two methods:

| Method | Status | How it corrects |
|---|---|---|
| **WBC 1.0** (default) | The published WBC method (Kusumastuti et al., 2021, 2022), as documented in the software paper | Amplitude and phase are corrected with time-specific differences between the observations and the model in the current climate, and the same differences are applied to the future climate (stationary bias). The wavelet (oscillating) part of the current climate therefore matches the observations by construction. The delta function is optional and off by default. |
| **WBC 2.0** (user option) | Alternative method, evaluated out of sample in the Supplementary Material of the software paper | The amplitude is corrected by quantile mapping for each frequency; the phase difference (taken at the same time index, as in WBC 1.0) is weighted at each frequency by its steadiness in time, so that a random phase difference is damped. The correction factors are derived from the observation–model differences in the current climate and applied to the current and the future climates. No delta function. For WBC-disaggregated, the monthly totals are corrected on the square-root scale. For sub-daily wind, WBC 2.0 may be preferred; other sub-daily variables have not been tested. |

## Contents

| Item | Description |
|---|---|
| `WBC_1.1_installer.exe` ([Releases](../../releases)) | Windows installer of the standalone program `WBC.exe` |
| `source/` | MATLAB source code; `WBC_main.m` is the main program, `wbcCore.m` is WBC 1.0 and `wbcCore2.m` is WBC 2.0 |
| `example/` | Example input files `xOc.txt`, `xRc.txt`, `xRf.txt` |
| `example/expected_output/` | Results of WBC 1.0 (the default) for the example, to check your installation |
| `LICENSE.txt` | Terms of use |
| `CITATION.cff` | How to cite WBC |

## Installation

**Option A – standalone program (no MATLAB needed)**

1. Download `WBC_1.1_installer.exe` from the [Releases](../../releases) page.
2. Run it. It downloads and installs the free MATLAB Runtime R2025b if it is not installed yet (administrator rights may be needed).
3. Put `WBC.exe` in the folder that contains your input files, and double-click it.

**Option B – MATLAB source code**

Requires MATLAB (R2025b used for development) and the Wavelet Toolbox. The optional delta function of WBC 1.0 also needs the Statistics and Machine Learning Toolbox.

1. Download this repository and add its `source` folder to the MATLAB path.
2. In MATLAB, go to the folder with your input files and type `WBC_main`.

## Input files

Three text files with the same columns:

| File | Content |
|---|---|
| observed current climate (e.g. `xOc.txt`) | observations or reanalysis |
| raw modelled current climate (e.g. `xRc.txt`) | climate model, same period as the observations |
| raw modelled future climate (e.g. `xRf.txt`) | climate model, future period |

- Daily data: columns `Year Month Day`, then one column per variable. Monthly data: `Year Month`, then one column per variable.
- Values separated by tabs or spaces. A header line (e.g. `Year Mon Day Temp Rain RH`) is optional.
- The current and future files must have the same number of rows. Internally, the dates of the observed file are used to group the future values by month, so the future period should follow the same calendar (e.g. 1979–2014 and 2015–2050 have the same leap-year pattern).
- File names are typed without `.txt`.

## Running WBC

The program asks the following questions:

| Question | Options |
|---|---|
| Number of variable(s) | number of variable columns |
| Time scale | 1 = daily; 2 = monthly |
| Choose the method | 1 = WBC 1.0; 2 = WBC 2.0; Enter = WBC 1.0 (default) |
| Use the delta function? (WBC 1.0 only) | 1 = NO; 2 = YES; Enter = NO (default) |
| File names | observed current, raw current, raw future |
| Type of each variable | 1 = unbounded (e.g. temperature); 2 = bounded (e.g. relative humidity, values clipped to the lower and upper limits); 3 = mixed distribution (e.g. precipitation) |
| Bias correction procedure (daily data, type 3) | 1 = WBC; 2 = WBC-QM; 3 = WBC-disaggregated |
| Output file names | bias-corrected current and future climate |

**Precipitation options (daily data)**

- **WBC:** the WBC series without further adjustment; it can contain negative values and many zero days.
- **WBC-QM:** WBC followed by an empirical, rank-based quantile matching per calendar month; negative future values left after the matching are set to zero.
- **WBC-disaggregated:** WBC is applied to monthly totals (negative totals set to zero and the mean restored), and the corrected totals are distributed over the days with the raw model's daily pattern. Recommended for most uses. With WBC 2.0, the monthly totals are corrected on the square-root scale.

**Delta function (WBC 1.0 only):** an optional adjustment of the future trend for continuity with the current climate (Kusumastuti et al., 2021). It is off by default and is applied only when the user answers YES. It should be used only when the observed or the raw current series has a statistically significant trend.

## Outputs

| File | Content |
|---|---|
| `<name>.txt` (current and future) | bias-corrected series, same columns as the input |
| `WBC_StatsSum.txt` | daily, monthly, seasonal and annual statistics (mean, standard deviation, minimum, maximum, lag-1 and lag-2 autocorrelation) of the observed, raw and bias-corrected series |
| `SpecDens_Current_<n>.jpg`, `SpecDens_Future_<n>.jpg` | wavelet spectral density of variable *n* |
| `Mean_*.jpg`, `SD_*.jpg`, `Lag1_*.jpg`, `Lag2_*.jpg`, `xCorr_*.jpg` | raw and bias-corrected statistics against the observations, for more than one variable |

Seasons are January–March, April–June, July–September and October–December. The figures are shown in windows and saved at 300 dpi. In the standalone program, press Enter at the end to close the figures and exit.

## Example

The `example` folder contains daily air temperature, precipitation and relative humidity for one grid cell near Sydney, Australia: observed current climate 1979–2014 from the NCEP-DOE Reanalysis II (NCEP2), and raw current (1979–2014) and future (2015–2050) climates of the CMIP6 model MIROC6. Run WBC in that folder with these answers:

`3`, `1`, Enter, Enter, `xOc`, `xRc`, `xRf`, `1`, `3`, `3`, `2`, `1`, `0`, `100`, `bcc`, `bcf`

**Check your installation:** your `bcc.txt`, `bcf.txt` and `WBC_StatsSum.txt` should be identical to the files in `example/expected_output/`. These are the results of the case study (WBC 1.0 without the delta function, precipitation corrected with WBC-disaggregated). To try WBC 2.0, answer `2` at the method question.

## Known limitations

- Each variable and location is corrected separately; the dependence between variables is not modelled explicitly.
- The bias is assumed to be stationary: the correction factors derived from the observation–model differences in the current climate are applied to the future climate.
- The trend is corrected through its mean and standard deviation, which suits linear or low-order trends.
- The CWT has edge effects, so long records are recommended. The future series must not be longer than the current series.
- Bounded variables are clipped to their limits.
- The precipitation options involve trade-offs: zero days, dry spells and lag-1 autocorrelation are reproduced differently by the three options.
- WBC 2.0 with WBC-disaggregated strengthened the projected change of heavy daily precipitation in the test of the software paper.

## How to cite

If you use WBC, please cite the software and the papers that describe the WBC method:

- Kusumastuti, C., Mehrotra, R., & Sharma, A. (2026). WBC – Wavelet Bias Correction (Version 1.1) [Computer software]. https://github.com/cilcia2025/WBC
- Kusumastuti, C., Jiang, Z., Mehrotra, R., & Sharma, A. (2021). *Geophysical Research Letters*. https://doi.org/10.1029/2021GL092953
- Kusumastuti, C., Jiang, Z., Mehrotra, R., & Sharma, A. (2022). *Geophysical Research Letters*. https://doi.org/10.1029/2022GL100550

Robust bias correction concept: Mehrotra, R., & Sharma, A. (2021). *Environmental Modelling & Software*, 139, 105019.

## Version history

| Version | Date | Changes |
|---|---|---|
| 1.1 | 2026 | WBC 2.0 added as a user option (method question; Enter = WBC 1.0). WBC 1.0 results unchanged. |
| 1.0 | 2026 | First public version of the source code. Delta function optional and off by default; WBC-QM sorted by value for the future period; bounded variables clipped; dry raw months kept dry in WBC-disaggregated; input files may have a header line; spectral densities computed from the final bias-corrected series; named figure windows. Still available under the tag `v1.0`. |

## License

WBC is the property of the authors. It is free of charge for non-commercial research and education. Commercial use, modification and redistribution are not permitted without written permission of the authors. See `LICENSE.txt`.

## Contact

Cilcia Kusumastuti – cilciakusumastuti@gmail.com
