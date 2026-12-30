*! version 1.2.2  30dec2026  I I Bolotov
program define xtarimau, rclass
	version 16.0
	/*
		Selects the best [S]ARIMA[X] model in every panel of a heterogeneous
		panel with arimaauto, the sister program of xtetsu. The user can run a
		command or program before and after each estimation, generating new
		variables, and export the estimates to a .ster file. With option r, it
		corresponds to panelauto() of the R package rpanelauto 1.1.0 with
		estimate = forecast::auto.arima (forecast 9.1.0): a table of the
		models, the dispersion of the selected orders, forecasts with
		prediction intervals, and the handling of errors, gaps and reverse
		time order (backcasts).

		Author: Ilya Bolotov, MBA, Ph.D.
		Date: 30 December 2026
	*/
	tempname panelval limits models hetero fcast row afc
	tempfile tmpf
	// check for arimaauto
	cap which arimaauto
	if _rc {
		di as err "arimaauto not found; install arimaauto 1.3.0 or later"
		exit 499
	}
	// replay last result
	if replay() {
		if _by() {
			error 190
		}
		cap confirm mat r(models)
		if _rc {
			di as err "results of xtarimau not found"
			exit 301
		}
		/* copy return values                                                 */
		loc ictests  `=r(ictests)'
		loc icarima  `=r(icarima)'
		mat `limits'  = r(limits)
		mat `models'  = r(models)
		cap mat `hetero' = r(heterogeneity)
		cap mat `fcast'  = r(forecasts)
		/* print output                                                       */
		_xtarimau_print `models' `"`icarima'"'
		/* return output                                                      */
		cap ret        loc ictests  `ictests'
		cap ret        loc icarima  `icarima'
		cap ret hidden mat limits = `limits'
		cap ret        mat models = `models'
		cap ret        mat heterogeneity = `hetero'
		cap ret        mat forecasts = `fcast'
		exit 0
	}
	// syntax
	syntax																	///
	[varlist(ts fv)] [if] [in] [iw] [,										///
		PREestimation(string asis) POSTestimation(string asis)				///
		export(string asis) SDtest HETerogeneity							///
		ONerror(string) GAPs(string) REVerse								///
		FORecast(integer 0) FLevel(cilevel) *								///
	]
	// adjust and preprocess options
	loc rmode = ustrregexm(" `options' ", " r ")		// option r of arimaauto
	loc tmp = ustrregexm(`"`options'"', ".*ic[(](\w+)[)].*", 1)
	loc ic  = strlower(ustrregexs(1))
	if "`ic'" == "" loc ic = cond(`rmode', "aicc", "aic")
	if "`ic'" == "bic" loc ic "sic"
	loc tmp = ustrregexm(`"`options'"', "trace[(] *([0-9]+) *[)]", 1)
	loc noi = cond(ustrregexs(1) != "" & ustrregexs(1) != "0", "noisily", "")
	loc onerror = cond(`"`onerror'"' == "", "stop", strlower(`"`onerror'"'))
	loc gaps    = cond(`"`gaps'"'    == "", "warn", strlower(`"`gaps'"'))
	if ! inlist(`"`onerror'"', "stop", "warn", "skip") {
		di as err "onerror() must be stop, warn or skip"
		exit 198
	}
	if ! inlist(`"`gaps'"', "fill", "warn", "stop") {
		di as err "gaps() must be fill, warn or stop"
		exit 198
	}
	if `forecast' < 0 {
		di as err "forecast() must be a positive integer"
		exit 198
	}
	// get timevar, panelvar and panelval
	qui tsset
	if "`r(panelvar)'" == "" {						 // examine data
		di as err "command requires panel data"
		exit 459
	}
	loc timevar  `r(timevar)'
	loc panelvar `r(panelvar)'
	loc delta    = r(tdelta)
	loc unit     `r(unit1)'
	loc tfmt     : format `timevar'
	loc period   = cond("`unit'" == "q", 4, cond("`unit'" == "m", 12, 1))
	/* period() of arimaauto overrides the period of the time unit          */
	if ustrregexm(`"`options'"', "per(i|io|iod)?[(] *([0-9]+) *[)]") {
		loc period = ustrregexs(2)
	}
	/* only the panels with observations in the sample, as a subset in R     */
	marksample touse, novarlist
	qui levelsof `panelvar' if `touse', matrow(`panelval')
	loc n        = r(r)
	// check if system limit is not exceeded
	qui estimates dir
	if (`: word count `r(names)'' + `n') > 300 & trim(`"`export'"') == "" {
		di as err															///
		"operation will exceed system limit, please add an export() option"
		exit 1000
	}
	// perform estimation
	cap estimates drop ts_*							 // drop xtarimau estimates
	qui ds `panelvar' `timevar', not			 // get the initial varlist
	loc tmp
	foreach v in `r(varlist)' {
		/* not the sample markers of estimates store (_est_*)                 */
		if substr("`v'", 1, 5) != "_est_" loc tmp `tmp' `v'
	}
	loc rnames										 // panels in r(models)
	forv i = 1/`n' {
		loc pval = `panelval'[`i',1]
		/* preserve, reduce the dataset to 1 time series and re-set the data  */
		preserve
		tempvar pos rtime
		qui {
			keep `panelvar' `timevar' `tmp' `touse' // the initial dataset
			/* the sample (if/in) as a subset, as R: `in' refers to the  */
			/* observation numbers of the full dataset, not of the panel  */
			keep if `panelvar' == `pval' & `touse'
			tsset, clear
			tsset `timevar', delta(`delta')
			tsreport
			loc ngaps = r(N_gaps)
		}
		loc tvar `timevar'
		loc shift 0
		if `ngaps' & "`gaps'" == "stop" {
			di as err "panel `pval': `ngaps' gap(s) in `timevar'"
			exit 459
		}
		if `ngaps' & "`gaps'" == "warn" {
			/* as R's panelauto: the series is treated as equally spaced      */
			di as txt "warning: panel `pval': `ngaps' gap(s) in `timevar';"	///
					  " the series is treated as equally spaced"
			qui {
				sort `timevar'
				gen double `pos' = `timevar'[1] + (_n - 1) * `delta'
				format `pos' `tfmt'
				tsset `pos', delta(`delta')
				/* the forecasts follow the last observation                  */
				loc shift = `timevar'[_N] - `pos'[_N]
			}
			loc tvar `pos'
		}
		if `ngaps' & "`gaps'" == "fill" {
			/* missing values in the missing periods; arima filters over      */
			/* them (Kalman filter), the unit root tests need a series        */
			/* without gaps                                                   */
			qui tsfill
		}
		if "`reverse'" != "" {
			/* estimate in reverse time order: forecasts are backcasts        */
			qui {
				gen double `rtime' = -`tvar'
				format `rtime' `tfmt'
				tsset `rtime', delta(`delta')
			}
			loc tvar `rtime'
			loc shift .							 // backcasts have no time
		}
		/* run preestimation command/program (= multiple commands)            */
		if trim(`"`preestimation'"') != "" {
			`=cond("`noi'" == "", "qui", "")' `preestimation'
		}
		/* run arimaauto, store/save estimates and fill r(models)             */
		qui ds
		loc before   `r(varlist)'
		cap `noi' arimaauto `varlist' [`weight'`exp'], `options'			///
			`=cond(`forecast', "forecast(`forecast') flevel(`flevel')", "")'
		loc rc = _rc
		cap mat drop `afc'
		if ! `rc' & `forecast' {
			/* the forecasts of arimaauto (with option r, those of R)        */
			cap mat `afc' = r(forecasts)
		}
		if `rc' == 1 {
			exit 1
		}
		if `rc' & "`onerror'" == "stop" {
			di as err "panel `pval': arimaauto failed"
			exit `rc'
		}
		if `rc' & "`onerror'" == "warn" {
			di as txt "warning: panel `pval': arimaauto failed with r(`rc')"
		}
		if ! `rc' {
			loc ictests `=r(ictests)'				 // read from r(...)
			loc icarima `=r(icarima)'
			mat `limits'  = r(limits)
			mata: _xtarimau_best("`ic'", "`row'", `period')
			mat `models' = nullmat(`models') \ `row'
			loc rnames `rnames' `pval'
			if trim(`"`export'"') == "" {
				qui estimates store ts_`i'
			}
			else {
				qui estimates save `"`export'"', append
			}
			/* forecasts with prediction intervals                            */
			if `forecast' {
				cap confirm mat `afc'
				if ! _rc {
					mata: _xtarimau_fc("`afc'", `pval', `shift', "`fcast'")
				}
			}
		}
		else if "`onerror'" == "warn" {
			mat `row' = J(1, 16, .)
			mat `row'[1,16] = `rc'
			mat `models' = nullmat(`models') \ `row'
			loc rnames `rnames' `pval'
		}
		/* drop the ancillary variables of arimaauto (only those it created)  */
		qui ds
		loc after    `r(varlist)'
		loc after    : list after - before
		foreach v of loc after {
			if substr("`v'", 1, 1) == "_" cap drop `v'
		}
		/* run postestimation command/program (= multiple commands)           */
		if trim(`"`postestimation'"') != "" & ! `rc' {
			`=cond("`noi'" == "", "qui", "")' `postestimation'
		}
		/* pass eventual new variables to the dataset                         */
		cap drop `pos'
		cap drop `rtime'
		qui ds `panelvar' `timevar' `tmp', not
		loc newv `r(varlist)'
		if "`newv'" != "" {
			qui keep `panelvar' `timevar' `newv'
			qui drop if missing(`panelvar')			 // periods of tsfill
			qui save `tmpf', replace
		}
		restore
		if "`newv'" != "" {
			qui merge 1:1 `panelvar' `timevar' using `tmpf', update nogen
		}
		/* draw a dot                                                         */
		if "`noi'" == "" {
			di as txt "." _continue
		}
	}
	qui tsset `panelvar' `timevar', delta(`delta')
	cap confirm matrix `models'
	loc hasm = ! _rc
	cap confirm matrix `fcast'
	loc hasf = ! _rc
	// get models
	if `hasm' {
		mat rownames `models' = `rnames'
		loc icname = cond("`ic'" == "aicc", "AICc", strupper("`ic'"))
		mat colnames `models' = p d q P D Q const `icname' s llf aic aicc	///
								sic N k rc
		mata: _xtarimau_hetero("`models'", "`hetero'")
	}
	if `hasf' {
		mat colnames `fcast' = panel step time mean lower upper
	}
	// print output
	if `hasm' {
		_xtarimau_print `models' `"`ic'"'
	}
	// print the dispersion of the selected orders (replaces sdtesti)
	if `"`sdtest'`heterogeneity'"' != "" & `hasm' {
		di as res _n "Dispersion of the orders across the panels:"
		matlist `hetero', format(%9.4g)
		if `"`sdtest'"' != "" {
			di as txt "note: sdtest now reports the dispersion of the"		///
					  " selected orders; a variance test against 0 is not"	///
					  " a valid test of discrete orders"
		}
	}
	// return output
	cap ret        loc ictests  `ictests'
	cap ret        loc icarima  `icarima'
	cap ret hidden mat limits = `limits'
	if `hasm' {
		ret mat heterogeneity = `hetero'
		ret mat models = `models'
	}
	if `hasf' {
		ret mat forecasts = `fcast'
	}
	// clear memory: the active results only, not the last stored ts_#
	ereturn clear
end

program define _xtarimau_print
	args models ic
	di as res _n "Best models for each time series:"
	matlist `models'[., 1..15], format(%9.4g)
	mata: st_local("failed", strofreal(sum(st_matrix("`models'")[,16] :!= 0)))
	if `failed' {
		di as txt "failed estimations: `failed' (see column rc of r(models))"
	}
end

version 16.0
mata:
// the best model of arimaauto by ic: p d q P D Q const IC s llf aic aicc sic
// N k rc; with option r, the model selected by arimaauto (r(bestmodel)), as
// the R mode can reject models after their criteria are computed
void _xtarimau_best(string scalar ic, string scalar out, real scalar period)
{
	real matrix    ms
	real rowvector u
	real scalar    c, r, s, j
	string matrix  stripe

	ms = st_matrix("r(models)")
	// d and D of the best model, from its dependent variable (D.y, DS12.y):
	// also right when arima() or sarima() fix the orders and no test is run
	u  = _xtarimau_diff()
	u  = u[1..2]
	c  = (ic :== ("llf", "aic", "sic", "aicc")) * (6::9)
	if (st_global("r(mode)") == "r") r = st_numscalar("r(bestmodel)")
	else r = selectindex(ms[,c] :== (c == 6 ? max(ms[,c]) : min(ms[,c])))[1]
	// the period of a seasonal model is in the equation name (ARMA12)
	s      = period
	stripe = st_matrixcolstripe("e(b)")
	for (j = 1; j <= rows(stripe); j++)
		if (regexm(stripe[j,1], "^ARMA([0-9]+)$"))
			s = strtoreal(regexs(1))
	// k: the number of coefficients without sigma (ncoef of R's panelauto)
	st_matrix(out, (ms[r,1], u[1], ms[r,2..3], u[2], ms[r,4..5], ms[r,c],
	                s, ms[r,(6,7,9,8)], st_numscalar("e(N)"),
	                cols(st_matrix("e(b)")) - 1, 0))
}

// forecasts of a panel: r(forecasts) of arimaauto (step, time, mean, lower
// and upper limits; with option r, the forecasts and intervals of R's
// forecast::forecast()), with the panel in the first column; shift moves the
// time behind the last observation (gaps) or is missing (reverse)
void _xtarimau_fc(string scalar af, real scalar pval, real scalar shift,
                  string scalar out)
{
	real matrix F
	F = st_matrix(af)
	if (!rows(F) | cols(F) < 5) return
	F = J(rows(F), 1, pval), F[,1..5]
	F[,3] = F[,3] :+ shift
	if (rows(st_matrix(out))) F = st_matrix(out) \ F
	st_matrix(out, F)
}

// the differences (d, D, s) of the active arima fit, from its dependent
// variable: D.y, D2.y, S12.y, DS12.y
real rowvector _xtarimau_diff()
{
	string scalar depvar, ops
	real scalar   d, D, S

	depvar = st_global("e(depvar)")
	ops    = (strpos(depvar, ".") ? substr(depvar, 1, strrpos(depvar, ".") - 1)
	                              : "")
	d = 0; D = 0; S = 1
	while (ops != "") {
		if (regexm(ops, "^[Dd]([0-9]*)")) {
			d   = d + (regexs(1) == "" ? 1 : strtoreal(regexs(1)))
			ops = substr(ops, strlen(regexs(0)) + 1, .)
		}
		else if (regexm(ops, "^[Ss]([0-9]*)")) {
			D   = D + 1
			S   = (regexs(1) == "" ? 1 : strtoreal(regexs(1)))
			ops = substr(ops, strlen(regexs(0)) + 1, .)
		}
		else ops = ""
	}
	return((d, D, S))
}

// dispersion of the selected orders across the panels (rows with rc 0), as
// panelauto_heterogeneity() in R: series, distinct, mode, modal share, mean, sd
void _xtarimau_hetero(string scalar models, string scalar out)
{
	real matrix    M, H
	real colvector x, u
	real rowvector cnt
	real scalar    j, k, n

	M = st_matrix(models)
	M = select(M, M[,16] :== 0)
	H = J(6, 6, .)
	for (j = 1; j <= 6; j++) {
		x = select(M[,j], M[,j] :< .)
		n = rows(x)
		if (!n) continue
		u   = uniqrows(x)
		cnt = J(1, rows(u), 0)
		for (k = 1; k <= rows(u); k++) cnt[k] = sum(x :== u[k])
		H[j,] = (n, rows(u), u[selectindex(cnt :== max(cnt))[1]],
		         max(cnt) / n, mean(x), (n > 1 ? sqrt(variance(x)) : .))
	}
	st_matrix(out, H)
	st_matrixrowstripe(out, (J(6, 1, ""), ("p", "d", "q", "P", "D", "Q")'))
	st_matrixcolstripe(out, (J(6, 1, ""),
	                         ("series", "distinct", "mode", "modal_share",
	                          "mean", "sd")'))
}
end
