* CERTIFICATION FILE for xtarimau 1.2.1
* (reference values computed with panelauto() of rpanelauto 1.1.0 and
*  forecast::auto.arima() of forecast 9.1.0; relative tolerance 1e-4)
version 16.0
clear all
set more off

* grunfeld_r: option r in companies 1 to 3 (ARIMA(0,1,0), with drift in 1)
webuse grunfeld, clear
quietly xtarimau invest if company <= 3, r forecast(2) heterogeneity
matrix M = r(models)
matrix F = r(forecasts)
assert rowsof(M) == 3 & rowsof(F) == 6
assert el(M, 1, colnumb(M, "p")) == 0 & el(M, 1, colnumb(M, "q")) == 0
assert el(M, 1, colnumb(M, "d")) == 1
assert el(M, 1, colnumb(M, "const")) == 1
assert reldif(el(M, 1, colnumb(M, "llf")), -117.682389) < 1e-4
assert reldif(el(M, 1, colnumb(M, "aicc")), 240.114778) < 1e-4
assert el(M, 2, colnumb(M, "d")) == 1
assert el(M, 2, colnumb(M, "const")) == 0
assert reldif(el(M, 2, colnumb(M, "llf")), -116.140309) < 1e-4
assert reldif(el(M, 2, colnumb(M, "aicc")), 234.515913) < 1e-4
assert el(M, 3, colnumb(M, "d")) == 1
assert el(M, 3, colnumb(M, "const")) == 0
assert reldif(el(M, 3, colnumb(M, "llf")), -91.469776) < 1e-4
assert reldif(el(M, 3, colnumb(M, "aicc")), 185.174845) < 1e-4
assert reldif(F[1,4], 1548.231578) < 1e-4
assert reldif(F[1,5], 1309.621382) < 1e-4
assert reldif(F[1,6], 1786.841775) < 1e-4
assert reldif(F[2,4], 1609.763157) < 1e-4
assert reldif(F[2,5], 1272.317381) < 1e-4
assert reldif(F[2,6], 1947.208932) < 1e-4
assert reldif(F[3,4], 459.299990) < 1e-4
assert reldif(F[3,5], 245.158810) < 1e-4
assert reldif(F[3,6], 673.441170) < 1e-4
assert reldif(F[4,4], 459.299990) < 1e-4
assert reldif(F[4,5], 156.458629) < 1e-4
assert reldif(F[4,6], 762.141351) < 1e-4
assert reldif(F[5,4], 189.600010) < 1e-4
assert reldif(F[5,5], 131.149155) < 1e-4
assert reldif(F[5,6], 248.050865) < 1e-4
assert reldif(F[6,4], 189.600010) < 1e-4
assert reldif(F[6,5], 106.938019) < 1e-4
assert reldif(F[6,6], 272.262001) < 1e-4

* grunfeld_r_reverse: backcasts (reverse = TRUE in R)
quietly xtarimau invest if company <= 3, r reverse forecast(2)
matrix F = r(forecasts)
assert missing(F[1,3])
assert reldif(F[1,4], 256.068432) < 1e-4
assert reldif(F[1,5], 17.457193) < 1e-4
assert reldif(F[1,6], 494.679670) < 1e-4
assert reldif(F[2,4], 194.536853) < 1e-4
assert reldif(F[2,5], -142.910397) < 1e-4
assert reldif(F[2,6], 531.984103) < 1e-4
assert reldif(F[3,4], 209.899990) < 1e-4
assert reldif(F[3,5], -4.241269) < 1e-4
assert reldif(F[3,6], 424.041249) < 1e-4
assert reldif(F[4,4], 209.899990) < 1e-4
assert reldif(F[4,5], -92.941483) < 1e-4
assert reldif(F[4,6], 512.741463) < 1e-4
assert reldif(F[5,4], 33.099998) < 1e-4
assert reldif(F[5,5], -25.350917) < 1e-4
assert reldif(F[5,6], 91.550913) < 1e-4
assert reldif(F[6,4], 33.099998) < 1e-4
assert reldif(F[6,5], -49.562079) < 1e-4
assert reldif(F[6,6], 115.762075) < 1e-4

* gaps(warn): the forecasts follow the last observation (1954), and backcasts
* have no time
webuse grunfeld, clear
drop if company == 1 & inlist(year, 1940, 1945, 1946)
quietly xtarimau invest if company <= 2, r forecast(2)
matrix F = r(forecasts)
assert F[1,3] == 1955 & F[2,3] == 1956 & F[3,3] == 1955 & F[4,3] == 1956
quietly xtarimau invest if company <= 2, r forecast(2) reverse
matrix F = r(forecasts)
assert missing(F[1,3]) & missing(F[2,3]) & missing(F[3,3])

* gaps(fill): the missing periods are filtered, as in R, and the data are
* unchanged; a panel with 3 observations is estimated
webuse grunfeld, clear
drop if company == 1 & inlist(year, 1940, 1945, 1946)
drop if company == 2 & year > 1937
local N = _N
quietly xtarimau invest if company <= 3, r gaps(fill) forecast(1)
matrix M = r(models)
matrix F = r(forecasts)
assert _N == `N' & rowsof(M) == 3
assert F[1,3] == 1955 & F[2,3] == 1938 & F[3,3] == 1955
assert reldif(M[1,colnumb(M,"aicc")], 193.686366) < 1e-5
assert missing(M[2,colnumb(M,"aicc")])
assert reldif(M[3,colnumb(M,"aicc")], 185.174845) < 1e-5
assert reldif(F[1,4], 1693.084594) < 1e-4
assert reldif(F[1,5], 1456.936788) < 1e-4
assert reldif(F[1,6], 1929.232401) < 1e-4
assert reldif(F[2,4], 345.033323) < 1e-4
assert reldif(F[2,5], 89.642771) < 1e-4
assert reldif(F[2,6], 600.423876) < 1e-4
assert reldif(F[3,4], 189.60001) < 1e-4
assert reldif(F[3,5], 131.149155) < 1e-4
assert reldif(F[3,6], 248.050865) < 1e-4

di as res _n "xtarimau: all certification checks passed"
