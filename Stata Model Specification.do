clear all
import excel "C:\Users\L E N O V O\Documents\Healthcare expenditure\My DFs\Final_DF.xlsx", sheet("Sheet1") cellrange(B1:V343) firstrow
encode country_code, gen(country_id)
xtset country_id year, yearly

dsregress log_he log_epu, controls(pop_growth life_expectancy dependency log_gdp housing log_exchange tax_rev infant urban commodity_import unemployment cancer industry co2 fertility) vce(cluster country_id) selection(plugin) rseed(12345)
 
ereturn list
display "`e(controls_sel)'" 


xtsum log_he log_epu dependency log_gdp commodity_import industry co2

sum log_he log_epu dependency log_gdp commodity_import industry co2

corr log_he log_epu dependency log_gdp commodity_import industry co2

xtunitroot ips log_he, lags(1)
xtunitroot ips log_epu, lags(1)
xtunitroot ips log_gdp, lags(1)
xtunitroot ips industry, lags(1)
xtunitroot ips commodity_import, lags(1)
xtunitroot ips housing, lags(1)
xtunitroot ips co2, lags(1)

xtunitroot ips d.log_he, lags(1)
xtunitroot ips d.log_epu, lags(1)
xtunitroot ips d.log_gdp, lags(1)
xtunitroot ips d.industry, lags(1)
xtunitroot ips d.commodity_import, lags(1)
xtunitroot ips d.housing, lags(1)
xtunitroot ips d.co2, lags(1)


xtcointtest pedroni log_he log_epu log_gdp industry commodity_import housing co2 , demean

xtcointtest westerlund log_he log_epu log_gdp industry commodity_import housing co2, demean

forvalues i = 1/19 {
    di as txt "=== country_id = `i' ==="   

    quietly ardl log_he log_epu log_gdp industry commodity_import housing co2 ///
        if country_id == `i', maxlags(1 2 1 1 1 1 1) bic

    matrix list e(lags)
    di _newline
}


xtpmg d.log_he d.log_epu L.d.log_epu d.log_gdp d.industry d.commodity_import d.housing d.co2, lr(L.log_he log_epu log_gdp industry commodity_import housing co2) ec(ECT) replace pmg

/// Robustness check

/// 1. MG vs. PMG 
xtpmg d.log_he d.log_epu L.d.log_epu d.log_gdp d.industry d.commodity_import d.housing d.co2, lr(L.log_he log_epu log_gdp industry commodity_import housing co2) ec(ECT) replace mg
hausman mg pmg, sigmamore
/// 2. Dynamic and Static FE
set seed 123
xtpmg d.log_he d.log_epu L.d.log_epu d.log_gdp d.industry d.commodity_import d.housing d.co2, lr(L.log_he log_epu log_gdp industry commodity_import housing co2) ec(ECT) replace dfe cluster(country_id)
xtreg log_he log_epu co2 commodity_import housing industry log_gdp , fe absorb(year country_code)
/// 3. CSD
xtpmg d.log_he d.log_epu L.d.log_epu d.log_gdp d.industry d.commodity_import d.housing d.co2, lr(L.log_he log_epu log_gdp industry commodity_import housing co2) ec(ECT) replace pmg
predict yhat_pmg, xb
gen uhat_pmg = d.log_he - yhat_pmg if e(sample)
xtcd2 uhat_pmg, pesaran cdw cdstar
xtmg log_he log_epu co2 commodity_import housing industry log_gdp, cce