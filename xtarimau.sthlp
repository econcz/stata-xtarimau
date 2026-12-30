{smcl}
{* *! version 1.2.2  30dec2026}{...}
{vieweralsosee "arimaauto" "help arimaauto"}{...}
{vieweralsosee "[TS] arima" "mansection TS arima"}{...}
{vieweralsosee "[TS] arima postestimation" "help arima postestimation"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "xtetsu" "help xtetsu"}{...}
{vieweralsosee "xtrevu" "help xtrevu"}{...}
{viewerjumpto "Syntax" "xtarimau##syntax"}{...}
{viewerjumpto "Description" "xtarimau##description"}{...}
{viewerjumpto "Methods" "xtarimau##methods"}{...}
{viewerjumpto "Postestimation" "xtarimau##postestimation"}{...}
{viewerjumpto "Remarks" "xtarimau##remarks"}{...}
{viewerjumpto "Examples" "xtarimau##examples"}{...}
{viewerjumpto "Stored results" "xtarimau##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "xtarimau##warnings"}{...}
{viewerjumpto "Limitations" "xtarimau##limitations"}{...}
{viewerjumpto "What's new" "xtarimau##whatsnew"}{...}
{viewerjumpto "References" "xtarimau##references"}{...}

{title:Title}

{phang}
{cmd:xtarimau} {hline 2} Best [S]ARIMA[X] model in every panel of a
heterogeneous panel, selected by {helpb arimaauto}

{title:Requirements}

{phang}
Stata 16 or later and {helpb arimaauto} 1.3.0 or later
({net search arimaauto:SSC} or the conda channel {bf:ilyabolotov}). The
default mode of {helpb arimaauto}
uses the community-contributed unit root tests {net sj 16-3 st0453:{bf:hegy}}
and {net sj 6-3 sts15_2:{bf:kpss}}; with option {opt r}, no other package is
needed (see {helpb arimaauto}).

{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmdab:xtarimau}
{depvar}
[{indepvars}]
{ifin}
[{it:{help xtarimau##weight:weight}}]
[{cmd:,} {it:options}]

{p 8 17 2}
{cmdab:xtarimau}

{pstd}
The second form replays the results of the last {cmd:xtarimau}.

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{syntab:Panel wrapper}
{synopt :{opt pre:estimation(string)}}Command or program (defined with
        {cmd:program define}, possibly running several commands) run before
        the estimation of each series.{p_end}
{synopt :{opt post:estimation(string)}}Command or program run after the
        estimation of each series, e.g. {cmd:predict}.{p_end}
{synopt :{opt export(filename)}}Append the estimates of every panel to the
        file {it:filename}{cmd:.ster} (otherwise they are stored as
        {bf:ts_}{it:#}).{p_end}
{synopt :{opt on:error(string)}}A panel whose estimation fails: {bf:stop}
        (the default) stops with its error, {bf:warn} displays a warning and
        keeps a row of missing values with the return code in
        {cmd:r(models)}, {bf:skip} leaves the panel out.{p_end}
{synopt :{opt gap:s(string)}}Gaps in the time variable of a panel:
        {bf:warn} (the default) displays a warning and treats the series as
        equally spaced, {bf:stop} stops, {bf:fill} fills the gaps with
        missing values ({helpb tsfill}).{p_end}
{synopt :{opt rev:erse}}Estimate every series in reverse time order, so
        that the forecasts are backcasts (see {helpb xtrevu}).{p_end}

{syntab:Forecasts}
{synopt :{opt for:ecast(#)}}Forecast every best model {it:#} periods ahead,
        with prediction intervals, in {cmd:r(forecasts)}.{p_end}
{synopt :{opt fl:evel(#)}}Level of the prediction intervals (default
        {helpb clevel:c(level)}).{p_end}
{synopt :{opt het:erogeneity}}Display the dispersion of the selected orders
        across the panels, in {cmd:r(heterogeneity)}; {opt sd:test} is a
        synonym.{p_end}

{syntab:Model selection (options of {helpb arimaauto})}
{synopt :{opt r}}Select the models as {cmd:auto.arima()} of R in every
        panel; also {opt per:iod(#)}, {opt approx:imation(true|false)} and
        {opt maxo:rder(#)}.{p_end}
{synopt :{opt ic(string)}}Selection criterion: {bf:llf}, {bf:aic},
        {bf:sic} ({bf:bic}) or {bf:aicc} (default {bf:aic}; with {opt r},
        {bf:aicc}).{p_end}
{synopt :{opt stat:ionary}}Only stationary models, ARIMA({it:p},0,{it:q})
        ({it:P},0,{it:Q}).{p_end}
{synopt :{opt noseas:onal}}Only non-seasonal models.{p_end}
{synopt :{opt nostep:wise}}Estimate the whole model space instead of the
        stepwise search.{p_end}
{synopt :{opt nocons:tant}}No constant (mean or drift) in any model.{p_end}
{synopt :{opt arima(#p #d #q)}}Starting orders; {it:d} is fixed, which
        disables the tests of {it:d}.{p_end}
{synopt :{opt sarima(#P #D #Q #s)}}Starting seasonal orders; {it:D} and
        {it:s} are fixed, which disables the seasonal test.{p_end}
{synopt :{opt max(#p #q)}}Maximum {it:p} and {it:q} (default {bf:5 5}).{p_end}
{synopt :{opt mmax(#P #Q)}}Maximum {it:P} and {it:Q} (default
        {bf:2 2}).{p_end}
{synopt :{opt maxm:odels(#)}}Maximum number of models estimated by the
        search.{p_end}
{synopt :{opt invr:oot(#)}}Largest admissible modulus of the inverse
        roots (default {bf:1/1.001}).{p_end}
{synopt :{opt iter:ate(#)}}Maximum number of iterations of every
        estimation (default {bf:100}).{p_end}

{syntab:Unit root tests of the default mode (options of {helpb arimaauto})}
{synopt :{opt l:evel(#)}}Level of the tests: {bf:90}, {bf:95} or {bf:99}
        (default {helpb clevel:c(level)}).{p_end}
{synopt :{opt m:ode(string)}}Lag selection of the tests: {bf:maic},
        {bf:bic} or {bf:seq} (default {bf:maic}).{p_end}
{synopt :{opt maxl:ag(#)}}Maximum lag of the tests.{p_end}
{synopt :{opt hegy(options)}}Options of {helpb hegy}; {opt nog:ls} for OLS
        detrending.{p_end}
{synopt :{opt dfgls(options)}}Options of {helpb dfgls}.{p_end}
{synopt :{opt kpss(options)}}Options of {helpb kpss}.{p_end}

{syntab:Reporting}
{synopt :{opt trace(#)}}Display the output of {helpb arimaauto} for each
        panel: {bf:1} the tests, {bf:2} also every estimation.{p_end}
{synopt :{it:arima_options}}Other options of {helpb arima}, passed to every
        estimation (see {help arimaauto##options:{it:arimaauto}}).{p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}
The data must be {helpb xtset} (or {helpb tsset}) with a panel variable.
{p_end}
{p 4 6 2}
{it:depvar} and {it:indepvars} may contain time-series operators; see
{help tsvarlist}.{p_end}
{p 4 6 2}
{cmd:by}, {cmd:collect}, {cmd:fp}, {cmd:rolling}, {cmd:statsby} and
{cmd:xi} are not allowed; see {help prefix}.{p_end}
{marker weight}{...}
{p 4 6 2}
{cmd:iweight}s are allowed; see {help weight}.{p_end}
{p 4 6 2}
See {ul:{bf:{help xtarimau##postestimation:Postestimation}}} for features
available after estimation.{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:xtarimau} selects the best [S]ARIMA[X] model in every panel of a
panel dataset. Each series is a separate time series: {cmd:xtarimau} runs
{helpb arimaauto} in each panel, collects the best models in one table,
forecasts them and describes how much the selected orders differ across the
panels. The panels are heterogeneous: nothing is pooled.

{pstd}
In the default mode, {helpb arimaauto} selects the orders of integration by
unit root tests ({helpb hegy}, {helpb dfgls} and {helpb kpss}) and searches
the orders of the ARMA part as the algorithm of Hyndman and Khandakar (2008).
With option {opt r}, it reproduces {cmd:auto.arima()} of the R package
{bf:forecast} in every panel: {cmd:xtarimau} then corresponds to
{cmd:panelauto()} of the R package {bf:rpanelauto} 1.1.0 with
{cmd:estimate = forecast::auto.arima}.

{pstd}
{cmd:xtarimau} is an estimation command: the estimates of every panel are
stored as {bf:ts_}{it:#} ({it:#} being the position of the panel) or
appended to a {cmd:.ster} file. Its sister programs are {helpb xtetsu}
(exponential smoothing in every panel) and {helpb xtrevu} (reverse
regressions).

{pstd}
{bf:Version of the R package forecast.} Option {opt r} of {cmd:xtarimau} 1.2.2
corresponds, with {helpb arimaauto} 1.3.0, to {bf:rpanelauto} 1.1.0 with
{cmd:auto.arima()} of {bf:forecast} 9.1.0 (CRAN, December 10, 2026).

{marker methods}{...}
{title:Methods}

{pstd}
{bf:Procedure.} For each panel, in the order of the panel variable,
{cmd:xtarimau}:

{phang2}{c -} keeps the observations of the panel selected by {cmd:if} and
{cmd:in} (a panel without observations is left out);{p_end}
{phang2}{c -} checks the time variable for gaps, as set by {opt gaps()},
and with {opt reverse} reverses the time order;{p_end}
{phang2}{c -} runs {opt preestimation()}, {helpb arimaauto} with the options
given, and {opt postestimation()};{p_end}
{phang2}{c -} stores the estimates ({bf:ts_}{it:#} or {opt export()}), adds a
row to {cmd:r(models)} and, with {opt forecast()}, the forecasts of
{helpb arimaauto} to {cmd:r(forecasts)};{p_end}
{phang2}{c -} merges the new variables created by the commands back into
the dataset.{p_end}

{pstd}
A failure of {helpb arimaauto} in a panel is handled by {opt onerror()};
the break key always stops.

{pstd}
{bf:Model selection.} The search in every panel is that of
{helpb arimaauto} (see {help arimaauto##methods:{it:Methods}} there). In the
default mode, {it:D} follows the seasonal test {helpb hegy} (HEGY;
Hylleberg et al. 1990) with the lag selected by the modified AIC (del
Barrio Castro, Osborn and Taylor 2016), BIC or sequential {it:t} tests (Hall
1994; Ng and Perron 2001) and the critical values of del Barrio Castro,
Bodnar and Sansó (2015); {it:d} follows {helpb dfgls} with the KPSS test
(Kwiatkowski et al. 1992) against overdifferencing; the maximum lag is that
of Schwert (1989) unless {opt maxlag()} is given. With {opt r}, the tests
and the search are those of {cmd:auto.arima()}.

{pstd}
{bf:Forecasts.} With {opt forecast(#)}, the forecasts and prediction
intervals are those of {helpb arimaauto} for the best model of each panel
({cmd:r(forecasts)} of {helpb arimaauto}): with option {opt r}, those of
{cmd:forecast()} in R. With {opt reverse}, they are backcasts, the values
before the first observation, and their time is missing.

{pstd}
{bf:Heterogeneity.} The selected orders are discrete, so their dispersion
across the panels is described without a test: for each order, the number
of series, of distinct values, the most frequent value (the smallest if
several), its share, the mean and the standard deviation.

{pstd}
{bf:Comparison with R.} With option {opt r}, {cmd:xtarimau} corresponds to
{cmd:panelauto()} of {bf:rpanelauto} 1.1.0:

{p2colset 9 32 34 2}{...}
{p2col:{it:xtarimau}}{it:R's rpanelauto}{p_end}
{p2line}
{p2col:{cmd:xtarimau} ..., {opt r}}{cmd:panelauto(d, var, c(id, time),}
{cmd:estimate = forecast::auto.arima)}{p_end}
{p2col:{cmd:r(models)}}{cmd:as.data.frame()}{p_end}
{p2col:{cmd:r(heterogeneity)}}{cmd:panelauto_heterogeneity()}{p_end}
{p2col:{opt forecast()}, {opt flevel()}}{cmd:panelauto_forecast(r, h,}
{cmd:level)}{p_end}
{p2col:{opt onerror()}, {opt gaps()}}{cmd:on_error}, {cmd:gaps}{p_end}
{p2col:{opt reverse}}{cmd:reverse = TRUE}{p_end}
{p2col:{opt period(#)}}{cmd:frequency}{p_end}
{p2colreset}{...}

{marker postestimation}{...}
{title:Postestimation}

{pstd}
The estimates of each panel are those of {helpb arima}. After
{cmd:estimates restore ts_}{it:#} (or {cmd:estimates use}), all
{help arima postestimation:{it:arima postestimation}} commands are
available, e.g. {cmd:predict}, {cmd:estat aroots} or {cmd:estat ic}.
Commands to run in every panel are given in {opt postestimation()}; the
variables they create are merged into the dataset, e.g.
{break}
{cmd:. xtarimau calories, noseasonal}
{cmd:postestimation(predict double res, residuals)}

{pstd}
{bf:Replay.} {cmd:xtarimau} without arguments displays the table of the last
{cmd:xtarimau} again.

{marker remarks}{...}
{title:Remarks}

{pstd}
{bf:Agreement with R.} With option {opt r}, the selected models, criteria,
forecasts and prediction intervals agree with {cmd:panelauto()} of
{bf:rpanelauto} 1.1.0 and {bf:forecast} 9.1.0. In a test of 105 annual,
quarterly and monthly series, also in reverse time order, R, Python, Julia
and Stata selected the same models; the criteria agree within 1e-7 and the
forecasts and their limits within 2e-5 (relative), and
{cmd:r(heterogeneity)} is identical. The default mode is specific to Stata.

{pstd}
{bf:Equivalents in other languages.} The same panel wrapper is available in
R ({browse "https://github.com/econcz/rpanelauto":rpanelauto}; version
1.1.0 or later), Python
({browse "https://github.com/econcz/pypanelauto":pypanelauto}) and Julia
({browse "https://github.com/econcz/PanelAuto.jl":PanelAuto.jl}, a port of
rpanelauto). They give the same models, criteria and forecasts, e.g. for
Example 6:

{p 8 8 2}
R: {cmd:r <- panelauto(d, "invest", c("company", "year"),}
{cmd:estimate = forecast::auto.arima); as.data.frame(r);}
{cmd:panelauto_forecast(r, h = 2)}
{break}Python: {cmd:r = pa.panelauto(d, ["invest"], ["company", "year"],}
{cmd:estimate=pa.auto_arima); pa.as_data_frame(r);}
{cmd:pa.panelauto_forecast(r, h=2)}
{break}Julia: {cmd:r = panelauto(d, ["invest"], ["company", "year"];}
{cmd:estimate=auto_arima); PanelAuto.as_data_frame(r);}
{cmd:panelauto_forecast(r, 2)}

{pstd}
Their READMEs contain similar examples with their output.

{pstd}
{bf:Time.} {cmd:xtarimau} runs a full search in every panel; with many
panels, {opt nostepwise}, {opt maxmodels()} or fixed orders
({opt arima()}, {opt sarima()}) shorten it.

{marker examples}{...}
{title:Examples}

{pstd}
Examples 1 to 5 use the default mode of {helpb arimaauto}, which is specific
to Stata. Examples 6 and 7 use option {opt r}; the lines {cmd:* in R:} show
the call of {cmd:panelauto()} of {bf:rpanelauto} 1.1.0 that gives the same
models, and the comments below them the result of R ({bf:forecast} 9.1.0)
and of {cmd:xtarimau}.

        * Example 1: the best model in every panel
        * sample (calories of 3 persons, daily, 2002)
        {cmd:. sysuse xtline1, clear}

        * model: one arimaauto search per person
        {cmd:. xtarimau calories, noseasonal}
        * best models: ARIMA(0,1,2), ARIMA(1,1,1) and ARIMA(3,1,3)

        * another criterion and the dispersion of the orders
        {cmd:. xtarimau calories, noseasonal ic(sic) heterogeneity}
        * best models: ARIMA(0,1,2) in all three panels

        * stationary models with at most 2 lags, a fixed d
        {cmd:. xtarimau calories, stationary noseasonal max(2 2)}
        * best models: ARIMA(1,0,2) with constant in all three panels
        {cmd:. xtarimau calories, noseasonal arima(1 1 0)}

        * Example 2: estimates and postestimation
        {cmd:. sysuse xtline1, clear}

        * a bulk search of at most 15 models, the estimates saved to a file
        {cmd:. capture erase xtarimau_test.ster}
        {cmd:. xtarimau calories, noseasonal nostepwise maxmodels(15) }{...}
{cmd:export(xtarimau_test)}
        {cmd:. estimates describe using xtarimau_test, number(1)}

        * residuals of every panel, then the estimates of panel 1
        {cmd:. xtarimau calories, noseasonal }{...}
{cmd:postestimation(predict double res, residuals)}
        {cmd:. summarize res}
        {cmd:. estimates restore ts_1}
        {cmd:. estimates replay ts_1}
        {cmd:. estat aroots, nograph}

        * Example 3: forecasts and backcasts
        {cmd:. sysuse xtline1, clear}
        {cmd:. xtarimau calories, noseasonal forecast(5) flevel(80) }{...}
{cmd:heterogeneity}
        {cmd:. matrix list r(forecasts)}
        * panel 1, 1 January 2003: 3722.22 [3708.17, 3736.26]
        {cmd:. matrix list r(heterogeneity)}
        {cmd:. xtarimau calories, noseasonal reverse forecast(2)}

        * Example 4: gaps and failing panels
        {cmd:. sysuse xtline1, clear}
        {cmd:. drop if person == 1 & inrange(_n, 10, 11)}

        * a warning by default, an error with gaps(stop)
        {cmd:. xtarimau calories, noseasonal}
        {cmd:. capture noisily xtarimau calories, noseasonal gaps(stop)}

        * filled gaps: the default mode needs fixed orders or no tests
        {cmd:. xtarimau calories, stationary noseasonal gaps(fill)}
        {cmd:. xtarimau calories, r noseasonal gaps(fill)}

        * a panel with 3 observations fails (r(2000)), but not with option r
        {cmd:. sysuse xtline1, clear}
        {cmd:. drop if person == 2 & day > day[1] + 2}
        {cmd:. capture noisily xtarimau calories, noseasonal}
        {cmd:. xtarimau calories, noseasonal onerror(warn)}
        {cmd:. xtarimau calories, noseasonal onerror(skip)}

        * Example 5: annual panel, default mode
        * sample (Grunfeld investment data, 10 companies, 1935-1954)
        {cmd:. webuse grunfeld, clear}
        {cmd:. xtarimau invest, noseasonal heterogeneity}
        * d: 0 in 5 panels, 1 in 4 and 2 in 1; p: 0 in 6 panels

        * Example 6: auto.arima() of R in every panel
        * in R: r <- panelauto(d[d$company <= 3, ], "invest",
        *            c("company", "year"), estimate = forecast::auto.arima)
        *       as.data.frame(r); panelauto_forecast(r, h = 2)
        {cmd:. xtarimau invest if company <= 3, r forecast(2) heterogeneity}
        * R and xtarimau: ARIMA(0,1,0) in all three panels, with drift in
        * panel 1; AICc 240.115, 234.516 and 185.175; panel 1 in 1955:
        * 1548.23 [1309.62, 1786.84]

        * backcasts: reverse = TRUE in R
        {cmd:. xtarimau invest if company <= 3, r reverse forecast(2)}
        * R and xtarimau: panel 1, the year before the sample:
        * 256.07 [17.46, 494.68]

        * Example 7: all ten companies
        * in R: panelauto_heterogeneity(panelauto(d, "invest",
        *            c("company", "year"), estimate = forecast::auto.arima))
        {cmd:. xtarimau invest, r heterogeneity}
        * R and xtarimau: ARIMA(0,1,0) in 9 panels, ARIMA(0,2,1) in panel 6;
        * d: mode 1, share 0.9, mean 1.1

        * other options of auto.arima(): the BIC, an exhaustive search
        {cmd:. xtarimau mvalue, r ic(bic)}
        {cmd:. xtarimau invest, r nostepwise approximation(false)}

        * results and the replay
        {cmd:. return list}
        {cmd:. matrix list r(models)}
        {cmd:. xtarimau}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:xtarimau} stores the following in {cmd:r()}:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:r(icarima)}}criterion of the model selection{p_end}
{synopt:{cmd:r(ictests)}}lag criterion of the unit root tests (default
mode){p_end}

{p2col 5 23 26 2: Matrices}{p_end}
{synopt:{cmd:r(models)}}best model of each panel: one row per panel (row
names: the panel values) with the orders {bf:p d q P D Q}, {bf:const}, the
selection criterion, the period {bf:s}, {bf:llf aic aicc sic}, {bf:N}, the
number of coefficients {bf:k} (without sigma, R's {bf:ncoef}) and the return
code {bf:rc}{p_end}
{synopt:{cmd:r(heterogeneity)}}for the orders {bf:p d q P D Q}: {bf:series},
{bf:distinct}, {bf:mode}, {bf:modal_share}, {bf:mean} and {bf:sd} (with
{opt heterogeneity}){p_end}
{synopt:{cmd:r(forecasts)}}one row per panel and step: {bf:panel step time}
{bf:mean lower upper} (with {opt forecast()}){p_end}
{p2colreset}{...}

{pstd}
The estimates of each panel are stored as {bf:ts_}{it:#} ({it:#} being the
position of the panel) or appended to the file of {opt export()}.

{marker warnings}{...}
{title:Warnings and troubleshooting}

{pstd}
{cmd:xtarimau} stops with an error message in the following cases:

{phang2}{c -} {it:arimaauto not found} (r(499)): install {helpb arimaauto}
1.2.0 or later;{p_end}
{phang2}{c -} {it:command requires panel data} (r(459)): {helpb xtset} the
data with a panel variable;{p_end}
{phang2}{c -} {it:onerror() must be stop, warn or skip} and similar messages
for {opt gaps()} and {opt forecast()} (r(198)): correct the option;{p_end}
{phang2}{c -} {it:operation will exceed system limit} (r(1000)): more than
300 panels; add {opt export()};{p_end}
{phang2}{c -} {it:panel} {it:#}{it:: # gap(s) in} {it:timevar} (r(459)):
with {opt gaps(stop)}; use {opt gaps(warn)} or {opt gaps(fill)};{p_end}
{phang2}{c -} {it:panel} {it:#}{it:: arimaauto failed} (the error of
{helpb arimaauto}): with {opt onerror(stop)}; see the message of
{helpb arimaauto} (e.g. too few observations), or use {opt onerror(warn)} or
{opt onerror(skip)}.{p_end}

{pstd}
With {opt onerror(warn)}, {cmd:xtarimau} displays {it:warning: panel #:}
{it:arimaauto failed with r(#)}, and the column {bf:rc} of {cmd:r(models)}
holds the return code; the number of failures is displayed below the table.
With {opt gaps(warn)}, it displays {it:warning: panel #: # gap(s) in}
{it:timevar}{it:; the series is treated as equally spaced}.

{marker limitations}{...}
{title:Limitations}

{phang}{c -} {bf:Gaps.} With {opt gaps(fill)}, the missing values are
filtered over. With option {opt r}, the results are those of R. The unit root
tests of the default mode need series without gaps: it then needs fixed
orders ({opt arima()} and {opt sarima()}) or {opt stationary} and
{opt noseasonal}.
{opt gaps(warn)} treats the series as equally spaced; the time of its
forecasts follows the last observation, as in Python and Julia
({bf:rpanelauto} 1.1.0 counts from the first observation, so that the time
can fall into the sample).{p_end}

{phang}{c -} {bf:Missing values.} Missing values at the end of a panel are
left out, unless the option {opt missing} of {helpb arimaauto} is specified
with {opt r}: R keeps them, and its forecasts begin after them.{p_end}

{phang}{c -} {bf:Short panels.} A panel too short for the default mode of
{helpb arimaauto} fails (e.g. r(2000)); use {opt onerror(warn)} or
{opt onerror(skip)}. With option {opt r}, it gets the model of R.{p_end}

{phang}{c -} {bf:Number of panels.} Stata keeps at most 300 stored
estimates; with more panels, {opt export()} is required.{p_end}

{phang}{c -} {bf:Precision.} The criteria and forecasts agree with R to the
precision of {helpb arimaauto} (see
{help arimaauto##limitations:{it:arimaauto}}), and data read from text
files in single precision ({cmd:float}) differ slightly from R's
doubles.{p_end}

{marker whatsnew}{...}
{title:What's new in version 1.2.2}

{pstd}
Version 1.2.2 refers to {bf:forecast} 9.1.0 and {helpb arimaauto} 1.3.0,
which can select other models than {bf:forecast} 9.0.x, and to
{bf:rpanelauto} by its released version, 1.1.0 (it was called 1.2.0 here).

{pstd}
With {opt gaps(warn)}, the time of the forecasts in {cmd:r(forecasts)} now
follows the last observation, as in Python and Julia; it was missing.
{opt gaps(fill)} now works with option {opt r}, and constant, incomplete and
very short panels get the models of R (see {helpb arimaauto}).

{title:What's new in version 1.2.0}

{pstd}
Version 1.2.0 brings {cmd:xtarimau} to the functionality of
{cmd:panelauto()} of the R package {bf:rpanelauto} 1.1.0 with
{cmd:forecast::auto.arima}. With option {opt r} of {helpb arimaauto} 1.2.0,
the selected models, criteria, forecasts and prediction intervals are those
of R (and of the Python package {bf:pypanelauto} and the Julia package
{bf:PanelAuto.jl}):

{p 8 10 2}
- {cmd:r(models)} is the table of R's {cmd:as.data.frame()}: one row per
panel with the orders, the constant, the criteria, the number of
observations, the number of coefficients {bf:k} and the return code
{bf:rc};{p_end}
{p 8 10 2}
- option {opt heterogeneity} and {cmd:r(heterogeneity)}, the dispersion of
the selected orders across the panels ({cmd:panelauto_heterogeneity()});
{opt sdtest} is a synonym (version 1.1.0 ran an invalid {cmd:sdtesti});{p_end}
{p 8 10 2}
- options {opt forecast()} and {opt flevel()} and {cmd:r(forecasts)}, the
forecasts of {helpb arimaauto} for every panel ({cmd:panelauto_forecast()});
with option {opt r}, the forecasts and intervals of R;{p_end}
{p 8 10 2}
- options {opt onerror()}, {opt gaps()} and {opt reverse} (R's
{cmd:on_error}, {cmd:gaps} and {cmd:reverse});{p_end}
{p 8 10 2}
- option {opt r} and the other options of {helpb arimaauto} are passed
through; with {opt r}, {opt ic()} defaults to {cmd:aicc};{p_end}
{p 8 10 2}
- {cmd:if} and {cmd:in} select the observations of every panel before the
estimation ({cmd:in} failed with r(198)), and panels without observations
are left out;{p_end}
{p 8 10 2}
- a help file with methods, warnings, limitations and detailed examples,
with the calls of {cmd:panelauto()} in R and the equivalents in Python and
Julia.{p_end}

{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
Version 1.2.0 (the correspondence with R) was prepared with the assistance
of Claude (Anthropic), an AI assistant.

{pstd}
    Thanks for citing this software and my works on the topic:

{p 8 8 2}
    Bolotov, I. (2022). XTARIMAU: Stata module to find the best [S]ARIMA[X]
    models in heterogeneous panels with the help of arimaauto. Available from
    {browse "https://ideas.repec.org/c/boc/bocode/s459048.html"}.

{marker references}{...}
{title:References}

{phang}
del Barrio Castro, T., A. Bodnar, and A. Sansó. 2015. Numerical
distribution functions for seasonal unit root tests with OLS and GLS
detrending. Working Paper 73, DEA, University of the Balearic Islands.
{browse "http://dea.uib.es/digitalAssets/353/353054_w73.pdf"}.

{phang}
del Barrio Castro, T., D. R. Osborn, and A. M. R. Taylor. 2016. The
performance of lag selection and detrending methods for HEGY seasonal unit
root tests. {it:Econometric Reviews} 35: 122–168.

{phang}
Hall, A. 1994. Testing for a unit root in time series with pretest
data-based model selection. {it:Journal of Business and Economic Statistics}
12: 461–470.

{phang}
Hylleberg, S., R. F. Engle, C. W. J. Granger, and B. S. Yoo. 1990. Seasonal
integration and cointegration. {it:Journal of Econometrics} 44: 215–238.

{phang}
Hyndman, R. J., and Y. Khandakar. 2008. Automatic time series forecasting:
The forecast package for R. {it:Journal of Statistical Software} 27(3):
1–22.

{phang}
Kwiatkowski, D., P. C. B. Phillips, P. Schmidt, and Y. Shin. 1992. Testing
the null hypothesis of stationarity against the alternative of a unit root:
How sure are we that economic time series have a unit root?
{it:Journal of Econometrics} 54: 159–178.

{phang}
Ng, S., and P. Perron. 2001. Lag length selection and the construction of
unit root tests with good size and power. {it:Econometrica} 69: 1519–1554.

{phang}
Rodrigues, P. M. M., and A. M. R. Taylor. 2007. Efficient tests of the
seasonal unit root hypothesis. {it:Journal of Econometrics} 141: 548–573.

{phang}
Schwert, G. W. 1989. Tests for unit roots: A Monte Carlo investigation.
{it:Journal of Business and Economic Statistics} 7: 147–159.
