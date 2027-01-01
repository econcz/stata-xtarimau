# xtarimau

Best \[S\]ARIMA\[X\] model in every panel of a heterogeneous panel, selected by [`arimaauto`](https://github.com/econcz/stata-arimaauto).

[SSC](https://ideas.repec.org/c/boc/bocode/s459048.html) · [Conda](https://anaconda.org/ilyabolotov/stata-xtarimau) · [Releases](https://github.com/econcz/stata-xtarimau/releases) · [License](#license)

This page is the help file of the command (`help xtarimau` in Stata). Underlined letters in the names of options are the shortest abbreviation.

## Contents

[Installation](#installation) · [Requirements](#requirements) · [Syntax](#syntax) · [Description](#description) · [Methods](#methods) · [Postestimation](#postestimation) · [Remarks](#remarks) · [Examples](#examples) · [Stored results](#stored-results) · [Warnings and troubleshooting](#warnings-and-troubleshooting) · [Limitations](#limitations) · [What's new in version 1.2.2](#whats-new-in-version-122) · [What's new in version 1.2.0](#whats-new-in-version-120) · [Author](#author) · [References](#references) · [License](#license)

## Installation

From SSC, in Stata:

```stata
ssc install xtarimau, replace
```

From Conda, in a terminal:

```sh
conda install -c ilyabolotov stata-xtarimau
```

Then add the folder of the package to the search path of Stata, with the path of the Conda environment in place of `prefix`:

```stata
adopath ++ "prefix/share/stata/ado"
```

Or copy the files of the [latest release](https://github.com/econcz/stata-xtarimau/releases/latest) into a folder on the `adopath`, e.g., the PERSONAL folder. The version on SSC can be older than the one here.

## Requirements

Stata 16 or later and [`arimaauto`](https://github.com/econcz/stata-arimaauto) 1.3.0 or later ([SSC](https://github.com/econcz/stata-arimaauto) or the conda channel **ilyabolotov**). The default mode of [`arimaauto`](https://github.com/econcz/stata-arimaauto) uses the community-contributed unit root tests **hegy** and **kpss**; with option `r`, no other package is needed (see [`arimaauto`](https://github.com/econcz/stata-arimaauto)).

## Syntax

<pre><b>xtarimau</b> <i>depvar</i> [<i>indepvars</i>] [<i>if</i>] [<i>in</i>] [<i>weight</i>] [<b>,</b> <i>options</i>]</pre>

<pre><b>xtarimau</b></pre>

The second form replays the results of the last `xtarimau`.

| Option | Description |
|:---|:---|
| **Panel wrapper** | |
| <code><ins>pre</ins>estimation(<i>string</i>)</code> | Command or program (defined with `program define`, possibly running several commands) run before the estimation of each series. |
| <code><ins>post</ins>estimation(<i>string</i>)</code> | Command or program run after the estimation of each series, e.g. `predict`. |
| <code>export(<i>filename</i>)</code> | Append the estimates of every panel to the file *filename*`.ster` (otherwise they are stored as **ts\_**<i>#</i>). |
| <code><ins>on</ins>error(<i>string</i>)</code> | A panel whose estimation fails: **stop** (the default) stops with its error, **warn** displays a warning and keeps a row of missing values with the return code in `r(models)`, **skip** leaves the panel out. |
| <code><ins>gap</ins>s(<i>string</i>)</code> | Gaps in the time variable of a panel: **warn** (the default) displays a warning and treats the series as equally spaced, **stop** stops, **fill** fills the gaps with missing values (`tsfill`). |
| <code><ins>rev</ins>erse</code> | Estimate every series in reverse time order, so that the forecasts are backcasts (see [`xtrevu`](https://github.com/econcz/stata-xtrevu)). |
| **Forecasts** | |
| <code><ins>for</ins>ecast(<i>#</i>)</code> | Forecast every best model *#* periods ahead, with prediction intervals, in `r(forecasts)`. |
| <code><ins>fl</ins>evel(<i>#</i>)</code> | Level of the prediction intervals (default `c(level)`). |
| <code><ins>het</ins>erogeneity</code> | Display the dispersion of the selected orders across the panels, in `r(heterogeneity)`; <code><ins>sd</ins>test</code> is a synonym. |
| **Model selection (options of [`arimaauto`](https://github.com/econcz/stata-arimaauto))** | |
| `r` | Select the models as `auto.arima()` of R in every panel; also <code><ins>per</ins>iod(<i>#</i>)</code>, <code><ins>approx</ins>imation(<i>true&#124;false</i>)</code> and <code><ins>maxo</ins>rder(<i>#</i>)</code>. |
| <code>ic(<i>string</i>)</code> | Selection criterion: **llf**, **aic**, **sic** (**bic**) or **aicc** (default **aic**; with `r`, **aicc**). |
| <code><ins>stat</ins>ionary</code> | Only stationary models, ARIMA(*p*,0,*q*) (*P*,0,*Q*). |
| <code><ins>noseas</ins>onal</code> | Only non-seasonal models. |
| <code><ins>nostep</ins>wise</code> | Estimate the whole model space instead of the stepwise search. |
| <code><ins>nocons</ins>tant</code> | No constant (mean or drift) in any model. |
| <code>arima(<i>#p #d #q</i>)</code> | Starting orders; *d* is fixed, which disables the tests of *d*. |
| <code>sarima(<i>#P #D #Q #s</i>)</code> | Starting seasonal orders; *D* and *s* are fixed, which disables the seasonal test. |
| <code>max(<i>#p #q</i>)</code> | Maximum *p* and *q* (default **5 5**). |
| <code>mmax(<i>#P #Q</i>)</code> | Maximum *P* and *Q* (default **2 2**). |
| <code><ins>maxm</ins>odels(<i>#</i>)</code> | Maximum number of models estimated by the search. |
| <code><ins>invr</ins>oot(<i>#</i>)</code> | Largest admissible modulus of the inverse roots (default **1/1.001**). |
| <code><ins>iter</ins>ate(<i>#</i>)</code> | Maximum number of iterations of every estimation (default **100**). |
| **Unit root tests of the default mode (options of [`arimaauto`](https://github.com/econcz/stata-arimaauto))** | |
| <code><ins>l</ins>evel(<i>#</i>)</code> | Level of the tests: **90**, **95** or **99** (default `c(level)`). |
| <code><ins>m</ins>ode(<i>string</i>)</code> | Lag selection of the tests: **maic**, **bic** or **seq** (default **maic**). |
| <code><ins>maxl</ins>ag(<i>#</i>)</code> | Maximum lag of the tests. |
| <code>hegy(<i>options</i>)</code> | Options of `hegy`; <code><ins>nog</ins>ls</code> for OLS detrending. |
| <code>dfgls(<i>options</i>)</code> | Options of `dfgls`. |
| <code>kpss(<i>options</i>)</code> | Options of `kpss`. |
| **Reporting** | |
| <code>trace(<i>#</i>)</code> | Display the output of [`arimaauto`](https://github.com/econcz/stata-arimaauto) for each panel: **1** the tests, **2** also every estimation. |
| *arima_options* | Other options of `arima`, passed to every estimation (see [*arimaauto*](https://github.com/econcz/stata-arimaauto)). |

The data must be `xtset` (or `tsset`) with a panel variable.

*depvar* and *indepvars* may contain time-series operators; see `tsvarlist`.

`by`, `collect`, `fp`, `rolling`, `statsby` and `xi` are not allowed; see `prefix`.

`iweight`s are allowed; see `weight`.

See [**Postestimation**](#postestimation) for features available after estimation.

## Description

`xtarimau` selects the best \[S\]ARIMA\[X\] model in every panel of a panel dataset. Each series is a separate time series: `xtarimau` runs [`arimaauto`](https://github.com/econcz/stata-arimaauto) in each panel, collects the best models in one table, forecasts them and describes how much the selected orders differ across the panels. The panels are heterogeneous: nothing is pooled.

In the default mode, [`arimaauto`](https://github.com/econcz/stata-arimaauto) selects the orders of integration by unit root tests (`hegy`, `dfgls` and `kpss`) and searches the orders of the ARMA part as the algorithm of Hyndman and Khandakar (2008). With option `r`, it reproduces `auto.arima()` of the R package **forecast** in every panel: `xtarimau` then corresponds to `panelauto()` of the R package **rpanelauto** 1.1.0 with `estimate = forecast::auto.arima`.

`xtarimau` is an estimation command: the estimates of every panel are stored as **ts\_**<i>#</i> (*#* being the position of the panel) or appended to a `.ster` file. Its sister programs are [`xtetsu`](https://github.com/econcz/stata-xtetsu) (exponential smoothing in every panel) and [`xtrevu`](https://github.com/econcz/stata-xtrevu) (reverse regressions).

**Version of the R package forecast.** Option `r` of `xtarimau` 1.2.2 corresponds, with [`arimaauto`](https://github.com/econcz/stata-arimaauto) 1.3.0, to **rpanelauto** 1.1.0 with `auto.arima()` of **forecast** 9.1.0 (CRAN, December 10, 2026).

## Methods

**Procedure.** For each panel, in the order of the panel variable, `xtarimau`:

- keeps the observations of the panel selected by `if` and `in` (a panel without observations is left out);
- checks the time variable for gaps, as set by `gaps()`, and with `reverse` reverses the time order;
- runs `preestimation()`, [`arimaauto`](https://github.com/econcz/stata-arimaauto) with the options given, and `postestimation()`;
- stores the estimates (**ts\_**<i>#</i> or `export()`), adds a row to `r(models)` and, with `forecast()`, the forecasts of [`arimaauto`](https://github.com/econcz/stata-arimaauto) to `r(forecasts)`;
- merges the new variables created by the commands back into the dataset.

A failure of [`arimaauto`](https://github.com/econcz/stata-arimaauto) in a panel is handled by `onerror()`; the break key always stops.

**Model selection.** The search in every panel is that of [`arimaauto`](https://github.com/econcz/stata-arimaauto) (see [*Methods*](https://github.com/econcz/stata-arimaauto) there). In the default mode, *D* follows the seasonal test `hegy` (HEGY; Hylleberg et al. 1990) with the lag selected by the modified AIC (del Barrio Castro, Osborn and Taylor 2016), BIC or sequential *t* tests (Hall 1994; Ng and Perron 2001) and the critical values of del Barrio Castro, Bodnar and Sansó (2015); *d* follows `dfgls` with the KPSS test (Kwiatkowski et al. 1992) against overdifferencing; the maximum lag is that of Schwert (1989) unless `maxlag()` is given. With `r`, the tests and the search are those of `auto.arima()`.

**Forecasts.** With <code>forecast(<i>#</i>)</code>, the forecasts and prediction intervals are those of [`arimaauto`](https://github.com/econcz/stata-arimaauto) for the best model of each panel (`r(forecasts)` of [`arimaauto`](https://github.com/econcz/stata-arimaauto)): with option `r`, those of `forecast()` in R. With `reverse`, they are backcasts, the values before the first observation, and their time is missing.

**Heterogeneity.** The selected orders are discrete, so their dispersion across the panels is described without a test: for each order, the number of series, of distinct values, the most frequent value (the smallest if several), its share, the mean and the standard deviation.

**Comparison with R.** With option `r`, `xtarimau` corresponds to `panelauto()` of **rpanelauto** 1.1.0:

| *xtarimau* | *R's rpanelauto* |
|:---|:---|
| `xtarimau` ..., `r` | `panelauto(d, var, c(id, time), estimate = forecast::auto.arima)` |
| `r(models)` | `as.data.frame()` |
| `r(heterogeneity)` | `panelauto_heterogeneity()` |
| `forecast()`, `flevel()` | `panelauto_forecast(r, h, level)` |
| `onerror()`, `gaps()` | `on_error`, `gaps` |
| `reverse` | `reverse = TRUE` |
| <code>period(<i>#</i>)</code> | `frequency` |

## Postestimation

The estimates of each panel are those of `arima`. After `estimates restore ts_`<i>#</i> (or `estimates use`), all *arima postestimation* commands are available, e.g. `predict`, `estat aroots` or `estat ic`. Commands to run in every panel are given in `postestimation()`; the variables they create are merged into the dataset, e.g.<br>`xtarimau calories, noseasonal postestimation(predict double res, residuals)`

**Replay.** `xtarimau` without arguments displays the table of the last `xtarimau` again.

## Remarks

**Agreement with R.** With option `r`, the selected models, criteria, forecasts and prediction intervals agree with `panelauto()` of **rpanelauto** 1.1.0 and **forecast** 9.1.0. In a test of 105 annual, quarterly and monthly series, also in reverse time order, R, Python, Julia and Stata selected the same models; the criteria agree within 1e-7 and the forecasts and their limits within 2e-5 (relative), and `r(heterogeneity)` is identical. The default mode is specific to Stata.

**Equivalents in other languages.** The same panel wrapper is available in R ([rpanelauto](https://github.com/econcz/rpanelauto); version 1.1.0 or later), Python ([pypanelauto](https://github.com/econcz/pypanelauto)) and Julia ([PanelAuto.jl](https://github.com/econcz/PanelAuto.jl), a port of rpanelauto). They give the same models, criteria and forecasts, e.g. for Example 6:

> R: `r <- panelauto(d, "invest", c("company", "year"), estimate = forecast::auto.arima); as.data.frame(r); panelauto_forecast(r, h = 2)`<br>Python: `r = pa.panelauto(d, ["invest"], ["company", "year"], estimate=pa.auto_arima); pa.as_data_frame(r); pa.panelauto_forecast(r, h=2)`<br>Julia: `r = panelauto(d, ["invest"], ["company", "year"]; estimate=auto_arima); PanelAuto.as_data_frame(r); panelauto_forecast(r, 2)`

Their READMEs contain similar examples with their output.

**Time.** `xtarimau` runs a full search in every panel; with many panels, `nostepwise`, `maxmodels()` or fixed orders (`arima()`, `sarima()`) shorten it.

## Examples

Examples 1 to 5 use the default mode of [`arimaauto`](https://github.com/econcz/stata-arimaauto), which is specific to Stata. Examples 6 and 7 use option `r`; the lines `* in R:` show the call of `panelauto()` of **rpanelauto** 1.1.0 that gives the same models, and the comments below them the result of R (**forecast** 9.1.0) and of `xtarimau`.

```stata
* Example 1: the best model in every panel
* sample (calories of 3 persons, daily, 2002)
sysuse xtline1, clear

* model: one arimaauto search per person
xtarimau calories, noseasonal
* best models: ARIMA(0,1,2), ARIMA(1,1,1) and ARIMA(3,1,3)

* another criterion and the dispersion of the orders
xtarimau calories, noseasonal ic(sic) heterogeneity
* best models: ARIMA(0,1,2) in all three panels

* stationary models with at most 2 lags, a fixed d
xtarimau calories, stationary noseasonal max(2 2)
* best models: ARIMA(1,0,2) with constant in all three panels
xtarimau calories, noseasonal arima(1 1 0)
```

```stata
* Example 2: estimates and postestimation
sysuse xtline1, clear

* a bulk search of at most 15 models, the estimates saved to a file
capture erase xtarimau_test.ster
xtarimau calories, noseasonal nostepwise maxmodels(15) export(xtarimau_test)
estimates describe using xtarimau_test, number(1)

* residuals of every panel, then the estimates of panel 1
xtarimau calories, noseasonal postestimation(predict double res, residuals)
summarize res
estimates restore ts_1
estimates replay ts_1
estat aroots, nograph
```

```stata
* Example 3: forecasts and backcasts
sysuse xtline1, clear
xtarimau calories, noseasonal forecast(5) flevel(80) heterogeneity
matrix list r(forecasts)
* panel 1, 1 January 2003: 3722.22 [3708.17, 3736.26]
matrix list r(heterogeneity)
xtarimau calories, noseasonal reverse forecast(2)
```

```stata
* Example 4: gaps and failing panels
sysuse xtline1, clear
drop if person == 1 & inrange(_n, 10, 11)

* a warning by default, an error with gaps(stop)
xtarimau calories, noseasonal
capture noisily xtarimau calories, noseasonal gaps(stop)

* filled gaps: the default mode needs fixed orders or no tests
xtarimau calories, stationary noseasonal gaps(fill)
xtarimau calories, r noseasonal gaps(fill)

* a panel with 3 observations fails (r(2000)), but not with option r
sysuse xtline1, clear
drop if person == 2 & day > day[1] + 2
capture noisily xtarimau calories, noseasonal
xtarimau calories, noseasonal onerror(warn)
xtarimau calories, noseasonal onerror(skip)
```

```stata
* Example 5: annual panel, default mode
* sample (Grunfeld investment data, 10 companies, 1935-1954)
webuse grunfeld, clear
xtarimau invest, noseasonal heterogeneity
* d: 0 in 5 panels, 1 in 4 and 2 in 1; p: 0 in 6 panels
```

```stata
* Example 6: auto.arima() of R in every panel
* in R: r <- panelauto(d[d$company <= 3, ], "invest",
*            c("company", "year"), estimate = forecast::auto.arima)
*       as.data.frame(r); panelauto_forecast(r, h = 2)
xtarimau invest if company <= 3, r forecast(2) heterogeneity
* R and xtarimau: ARIMA(0,1,0) in all three panels, with drift in
* panel 1; AICc 240.115, 234.516 and 185.175; panel 1 in 1955:
* 1548.23 [1309.62, 1786.84]

* backcasts: reverse = TRUE in R
xtarimau invest if company <= 3, r reverse forecast(2)
* R and xtarimau: panel 1, the year before the sample:
* 256.07 [17.46, 494.68]
```

```stata
* Example 7: all ten companies
* in R: panelauto_heterogeneity(panelauto(d, "invest",
*            c("company", "year"), estimate = forecast::auto.arima))
xtarimau invest, r heterogeneity
* R and xtarimau: ARIMA(0,1,0) in 9 panels, ARIMA(0,2,1) in panel 6;
* d: mode 1, share 0.9, mean 1.1

* other options of auto.arima(): the BIC, an exhaustive search
xtarimau mvalue, r ic(bic)
xtarimau invest, r nostepwise approximation(false)

* results and the replay
return list
matrix list r(models)
xtarimau
```

## Stored results

`xtarimau` stores the following in `r()`:

**Macros**

| Result | Description |
|:---|:---|
| `r(icarima)` | criterion of the model selection |
| `r(ictests)` | lag criterion of the unit root tests (default mode) |

**Matrices**

| Result | Description |
|:---|:---|
| `r(models)` | best model of each panel: one row per panel (row names: the panel values) with the orders **p d q P D Q**, **const**, the selection criterion, the period **s**, **llf aic aicc sic**, **N**, the number of coefficients **k** (without sigma, R's **ncoef**) and the return code **rc** |
| `r(heterogeneity)` | for the orders **p d q P D Q**: **series**, **distinct**, **mode**, **modal_share**, **mean** and **sd** (with `heterogeneity`) |
| `r(forecasts)` | one row per panel and step: **panel step time mean lower upper** (with `forecast()`) |

The estimates of each panel are stored as **ts\_**<i>#</i> (*#* being the position of the panel) or appended to the file of `export()`.

## Warnings and troubleshooting

`xtarimau` stops with an error message in the following cases:

- *arimaauto not found* (r(499)): install [`arimaauto`](https://github.com/econcz/stata-arimaauto) 1.2.0 or later;
- *command requires panel data* (r(459)): `xtset` the data with a panel variable;
- *onerror() must be stop, warn or skip* and similar messages for `gaps()` and `forecast()` (r(198)): correct the option;
- *operation will exceed system limit* (r(1000)): more than 300 panels; add `export()`;
- *panel* *#: # gap(s) in* *timevar* (r(459)): with <code>gaps(<i>stop</i>)</code>; use <code>gaps(<i>warn</i>)</code> or <code>gaps(<i>fill</i>)</code>;
- *panel* *#: arimaauto failed* (the error of [`arimaauto`](https://github.com/econcz/stata-arimaauto)): with <code>onerror(<i>stop</i>)</code>; see the message of [`arimaauto`](https://github.com/econcz/stata-arimaauto) (e.g. too few observations), or use <code>onerror(<i>warn</i>)</code> or <code>onerror(<i>skip</i>)</code>.

With <code>onerror(<i>warn</i>)</code>, `xtarimau` displays *warning: panel #: arimaauto failed with r(#)*, and the column **rc** of `r(models)` holds the return code; the number of failures is displayed below the table. With <code>gaps(<i>warn</i>)</code>, it displays *warning: panel #: # gap(s) in timevar; the series is treated as equally spaced*.

## Limitations

- **Gaps.** With <code>gaps(<i>fill</i>)</code>, the missing values are filtered over. With option `r`, the results are those of R. The unit root tests of the default mode need series without gaps: it then needs fixed orders (`arima()` and `sarima()`) or `stationary` and `noseasonal`. <code>gaps(<i>warn</i>)</code> treats the series as equally spaced; the time of its forecasts follows the last observation, as in Python and Julia (**rpanelauto** 1.1.0 counts from the first observation, so that the time can fall into the sample).
- **Missing values.** Missing values at the end of a panel are left out, unless the option `missing` of [`arimaauto`](https://github.com/econcz/stata-arimaauto) is specified with `r`: R keeps them, and its forecasts begin after them.
- **Short panels.** A panel too short for the default mode of [`arimaauto`](https://github.com/econcz/stata-arimaauto) fails (e.g. r(2000)); use <code>onerror(<i>warn</i>)</code> or <code>onerror(<i>skip</i>)</code>. With option `r`, it gets the model of R.
- **Number of panels.** Stata keeps at most 300 stored estimates; with more panels, `export()` is required.
- **Precision.** The criteria and forecasts agree with R to the precision of [`arimaauto`](https://github.com/econcz/stata-arimaauto) (see [*arimaauto*](https://github.com/econcz/stata-arimaauto)), and data read from text files in single precision (`float`) differ slightly from R's doubles.

## What's new in version 1.2.2

Version 1.2.2 refers to **forecast** 9.1.0 and [`arimaauto`](https://github.com/econcz/stata-arimaauto) 1.3.0, which can select other models than **forecast** 9.0.x, and to **rpanelauto** by its released version, 1.1.0 (it was called 1.2.0 here).

With <code>gaps(<i>warn</i>)</code>, the time of the forecasts in `r(forecasts)` now follows the last observation, as in Python and Julia; it was missing. <code>gaps(<i>fill</i>)</code> now works with option `r`, and constant, incomplete and very short panels get the models of R (see [`arimaauto`](https://github.com/econcz/stata-arimaauto)).

## What's new in version 1.2.0

Version 1.2.0 brings `xtarimau` to the functionality of `panelauto()` of the R package **rpanelauto** 1.1.0 with `forecast::auto.arima`. With option `r` of [`arimaauto`](https://github.com/econcz/stata-arimaauto) 1.2.0, the selected models, criteria, forecasts and prediction intervals are those of R (and of the Python package **pypanelauto** and the Julia package **PanelAuto.jl**):

- `r(models)` is the table of R's `as.data.frame()`: one row per panel with the orders, the constant, the criteria, the number of observations, the number of coefficients **k** and the return code **rc**;
- option `heterogeneity` and `r(heterogeneity)`, the dispersion of the selected orders across the panels (`panelauto_heterogeneity()`); `sdtest` is a synonym (version 1.1.0 ran an invalid `sdtesti`);
- options `forecast()` and `flevel()` and `r(forecasts)`, the forecasts of [`arimaauto`](https://github.com/econcz/stata-arimaauto) for every panel (`panelauto_forecast()`); with option `r`, the forecasts and intervals of R;
- options `onerror()`, `gaps()` and `reverse` (R's `on_error`, `gaps` and `reverse`);
- option `r` and the other options of [`arimaauto`](https://github.com/econcz/stata-arimaauto) are passed through; with `r`, `ic()` defaults to `aicc`;
- `if` and `in` select the observations of every panel before the estimation (`in` failed with r(198)), and panels without observations are left out;
- a help file with methods, warnings, limitations and detailed examples, with the calls of `panelauto()` in R and the equivalents in Python and Julia.

## Author

**Ilya Bolotov**<br>Prague University of Economics and Business<br>Prague, Czech Republic<br>[ilya.bolotov@vse.cz](mailto:ilya.bolotov@vse.cz)

Version 1.2.0 (the correspondence with R) was prepared with the assistance of Claude (Anthropic), an AI assistant.

Thanks for citing this software and my works on the topic:

> Bolotov, I. (2022). XTARIMAU: Stata module to find the best \[S\]ARIMA\[X\] models in heterogeneous panels with the help of arimaauto. Available from <https://ideas.repec.org/c/boc/bocode/s459048.html>.

## References

del Barrio Castro, T., A. Bodnar, and A. Sansó. 2015. Numerical distribution functions for seasonal unit root tests with OLS and GLS detrending. Working Paper 73, DEA, University of the Balearic Islands. <http://dea.uib.es/digitalAssets/353/353054_w73.pdf>.

del Barrio Castro, T., D. R. Osborn, and A. M. R. Taylor. 2016. The performance of lag selection and detrending methods for HEGY seasonal unit root tests. *Econometric Reviews* 35: 122–168.

Hall, A. 1994. Testing for a unit root in time series with pretest data-based model selection. *Journal of Business and Economic Statistics* 12: 461–470.

Hylleberg, S., R. F. Engle, C. W. J. Granger, and B. S. Yoo. 1990. Seasonal integration and cointegration. *Journal of Econometrics* 44: 215–238.

Hyndman, R. J., and Y. Khandakar. 2008. Automatic time series forecasting: The forecast package for R. *Journal of Statistical Software* 27(3): 1–22.

Kwiatkowski, D., P. C. B. Phillips, P. Schmidt, and Y. Shin. 1992. Testing the null hypothesis of stationarity against the alternative of a unit root: How sure are we that economic time series have a unit root? *Journal of Econometrics* 54: 159–178.

Ng, S., and P. Perron. 2001. Lag length selection and the construction of unit root tests with good size and power. *Econometrica* 69: 1519–1554.

Rodrigues, P. M. M., and A. M. R. Taylor. 2007. Efficient tests of the seasonal unit root hypothesis. *Journal of Econometrics* 141: 548–573.

Schwert, G. W. 1989. Tests for unit roots: A Monte Carlo investigation. *Journal of Business and Economic Statistics* 7: 147–159.

## License

GNU General Public License, version 3 (GPL-3.0-only). See [LICENSE](LICENSE).
