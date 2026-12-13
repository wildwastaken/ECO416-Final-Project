// ECO416.mod: the model of "The Impacts of Stablecoin Yield on Macroeconomic Stability" (Chan, Devireddy, Liu; ECO416).
//
// A quarterly version of Hofmann, Kaldorf & Rottner (2026, BIS WP 1363) with a stablecoin
// issuer that pays a yield rs and chooses how to split its reserves between uninsured bank
// deposits (share reserve_share, lambda in the paper) and T-bills. Households perceive a
// haircut on stablecoins that depends on that split: h_dep on deposit reserves, h_bill on
// T-bill reserves. The only random shock is an iid Beta-distributed household discount factor.
// run_haircut, which raises the perceived haircut, is zero except in the run experiment.
//
// Timing: one period is a quarter. Stocks are end-of-period choices; balances chosen at t-1
// settle at t. Real payoffs are nominal payoffs deflated by gross inflation infl.
// Units: the model was converted from an annual version (Hofmann et al.'s frequency). Stocks
// keep their annual units and prod = 0.25 makes output a quarterly flow, so annual GDP is 4*y
// (stablecoins/GDP = s/(4*y)).
//
// Running dynare ECO416 (Dynare 7 on Octave) solves the baseline steady state: deposit-backed
// issuer, no yield, no perceived risk. It then runs the experiments at the end of this file and
// saves their results in data/model.


// Endogenous variables, by agent

// Households
var beta_t              (long_name='Household discount factor')
    c                   (long_name='Household consumption')
    n                   (long_name='Hours worked')
    d                   (long_name='Household bank deposits')
    log_s               (long_name='Log stablecoin holdings')
    x                   (long_name='Cash-like asset holdings')
    e0                  (long_name='Value today of a safe dollar paid next quarter')
    e1                  (long_name='Value today of a stablecoin dollar paid next quarter')
    perceived_haircut   (long_name='Perceived quarterly haircut on stablecoins');

// Firms
var y                   (long_name='Output (quarterly)')
    k                   (long_name='Capital')
    l                   (long_name='Bank loans to firms (face value)')
    mbar                (long_name='Firm default threshold')
    invest              (long_name='Investment')
    divf                (long_name='Firm-owner dividends')
    risk_wedge          (long_name='Marginal cost of default risk per unit of loans')
    qm_slope            (long_name='Slope of the loan price in the default threshold')
    mbar_slope          (long_name='Slope of next default threshold in this one');

// Banks
var rd                  (long_name='Deposit rate (quarterly)')
    qm                  (long_name='Loan price')
    ql                  (long_name='Long bond price')
    qb                  (long_name='T-bill price')
    bills               (long_name='T-bills held by banks (face value)')
    bonds               (long_name='Long bonds held by banks (face value)')
    bank_A              (long_name='Bank assets at settlement')
    bank_D              (long_name='Deposits owed by banks at settlement')
    bankfail            (long_name='Share of banks failing')
    banklost            (long_name='Share of bank assets held by failing banks')
    bankrec             (long_name='Recovery rate on bank deposits')
    cheap               (long_name='Shadow value of deposit funding')
    epl                 (long_name='Expected loan payoff next quarter')
    epb                 (long_name='Expected long bond payoff next quarter')
    epbill              (long_name='Expected T-bill payoff next quarter')
    divb                (long_name='Bank dividends');

// Stablecoin issuer
var reserve_share       (long_name='Share of issuer reserves in bank deposits')
    peg                 (long_name='Settlement payout per promised dollar')
    divs                (long_name='Issuer dividends')
    issuer_value        (long_name='Issuer value per coin')
    issuer_dvalue       (long_name='Marginal value of the deposit share')
    issuer_dcost        (long_name='Marginal effect of the deposit share on the coin user cost')
    issuer_gradient     (long_name='Issuer profit gradient per coin');

// Government and central bank
var tau                 (long_name='Output tax rate')
    Bb                  (long_name='T-bills outstanding (face value)')
    Bl                  (long_name='Long bonds outstanding (face value)')
    INS                 (long_name='Deposit insurance payout');

// Reporting variables (not needed to close the model)
var s                   (long_name='Stablecoin holdings')
    issuer_assets       (long_name='Issuer reserve assets at settlement')
    issuer_liabilities  (long_name='Issuer promised redemptions at settlement')
    issuer_deposits     (long_name='Issuer reserves held as bank deposits')
    issuer_bills        (long_name='Issuer reserves held as T-bills')
    peg_subj            (long_name='Perceived payout per coin')
    output_growth       (long_name='Output growth (log)')
    rc_gap              (long_name='Resource constraint residual');

varexo eps_beta         (long_name='Discount factor shock')
       run_haircut      (long_name='Run: rise in the perceived haircut on stablecoins');


// Parameters, grouped by agent. Each comment gives the target or source, the annual value
// where it was converted to quarterly, and Hofmann et al.'s value in parentheses where ours
// differs. Ten parameters are calibrated in this quarterly model, each to one target: nine
// targets are measured with no stablecoins (omega_s = 1e-8, no yield, no perceived risk), then
// omega_s sets the stablecoin market. The notebook compares the targets
// with the solved model. The other parameters come from Hofmann et al. or
// our annual calibration, or are modeling choices stated in their comments.
// Untargeted misses: deposits 148% of annual GDP (data 111%), household consumption 47% of GDP
// (data 68%), debt maturity 4.19 years (data 3.8), long bond - T-bill spread 40bp (data 82bp).

parameters
    // Households
    beta_mean           (long_name='Mean discount factor')
    omega_n             (long_name='Labor disutility weight')
    omega_d             (long_name='Liquidity weight')
    omega_x             (long_name='Relative weight of cash')
    omega_s             (long_name='Relative weight of stablecoins')
    elas                (long_name='Elasticity of substitution between liquid assets')
    // Firms
    alpha               (long_name='Capital share')
    delta               (long_name='Depreciation rate')
    phi                 (long_name='Elasticity of substitution between goods')
    prod                (long_name='Output scale (quarterly flows)')
    beta_f              (long_name='Firm-owner discount factor')
    sigma_m             (long_name='SD of firm risk')
    // Banks and financial markets
    chi                 (long_name='Share of loans and long bonds due per quarter')
    sigma_mu            (long_name='SD of bank asset risk')
    kappa               (long_name='Capital requirement on loans')
    ell0                (long_name='Bank liquidity cost slope')
    ell1                (long_name='Bank liquidity cost curvature')
    // Government and central bank
    infl                (long_name='Gross inflation')
    g                   (long_name='Government spending')
    zeta                (long_name='Deadweight loss of taxes')
    debt_total          (long_name='Total government debt (face value)')
    chi_b               (long_name='Share of T-bills due per quarter')
    m0                  (long_name='Average debt maturity at the reference spread (quarters)')
    phi_b               (long_name='Maturity rule slope')
    spread0             (long_name='Reference long bond - T-bill spread')
    // Stablecoin issuer
    rs                  (long_name='Stablecoin yield')
    h_bill              (long_name='Perceived haircut on T-bill reserves')
    h_dep               (long_name='Perceived haircut on deposit reserves')
    eta                 (long_name='Issuer equity buffer')
    smoothing           (long_name='Width of the smooth peg settlement')
    corner_share        (long_name='Deposit share in a corner regime')
    interior_mode       (long_name='Interior regime switch')
    // Discount factor shock
    beta_sd             (long_name='SD of the discount factor')
    beta_a              (long_name='Beta shape parameter a')
    beta_b              (long_name='Beta shape parameter b');


// Households
beta_mean = 0.99^(1/4);              // annual 0.99, as in Hofmann et al.
omega_n = 10.42885;                  // hours worked 0.30 (Hofmann: 10)
omega_d = 0.01723366;                // deposit spread -40bp (Hofmann: 0.017)
omega_x = 4.705240;                  // cash/annual GDP 8% (Hofmann: 4.25)
omega_s = 3.312319;                  // $283bn of stablecoins (Nov 2026) at rs = h = 0 (Hofmann: 0)
elas = 6;                            // Kurlat (2019); Hofmann's two elasticities are both 6

// Firms
alpha = 1/3;                         // capital share
delta = 1-(1-0.08587413)^(1/4);      // annual 0.08587413; capital/annual GDP 2.1 (Hofmann: 0.08)
phi = 6;                             // 20% markup
prod = 0.25;                         // quarterly output flows; stocks keep annual units
beta_f = 0.9951298;                  // firm leverage l/k 27%; annual 0.981 (Hofmann: 0.98)
sigma_m = 0.2478757;                 // firm default 1.85% a year
                                     // (Hofmann: 0.32, for an annual shock)

// Banks and financial markets
chi = 0.05;                          // annual 0.2, as in Hofmann et al.: loans and long bonds
                                     // last 5 years on average
sigma_mu = 0.008956531;              // bank failures 0.6% a year with no stablecoins
                                     // (Hofmann: 0.011, for an annual shock)
kappa = 0.08;                        // Basel II
ell0 = 0.02001588/4;                 // annual 0.02001588; convenience yield -40bp (Hofmann: 0.035)
ell1 = 20;                           // Hofmann's value, set for a convenience yield 5bp lower per
                                     // 1pp of T-bills/GDP (Greenwood et al., 2015); not re-targeted

// Government and central bank
infl = 1.02^(1/4);                   // annual 2% inflation target
g = 0.08685262/4;                    // annual 0.08685262; spending/GDP 20% (Hofmann: 0.1)
zeta = 2.65;                         // our annual calibration (Hofmann: 1.95, Jiang et al. 2025)
debt_total = 0.5281;                 // debt/GDP 122% in our annual calibration, 121.6% here
                                     // (Hofmann: Bl = 0.6)
chi_b = 0.5;                         // half the T-bills fall due each quarter: 2-quarter maturity
m0 = 0.18/chi_b+0.82/chi;            // average maturity (quarters) at an 18% bill share
// Hofmann et al.'s phi_b = -0.002 is per basis point (a 100bp steeper yield curve shortens maturity
// by 0.2 years), so -20 per unit of decimal spread. We apply -0.002 to decimal spreads, which in
// effect fixes the bill share at 18.0%. With -20 (-320 here, and spread0 at the model's own spread without
// stablecoins), output with T-bill backing is up to 0.02pp lower, a T-bill-backed issuer's margin reaches
// zero at 1.76% instead of 1.72%, and other results barely change.
phi_b = -0.002/(0.25^2);             // in effect no response; converted from years and annual rates
spread0 = (1+0.0081911814)^(1/4)-1;  // annual 81.9bp, the annual model's long bond - T-bill spread

// Stablecoin issuer. The experiments change these; an annual yield Y enters as
// rs = (1+Y)^(1/4)-1 and an annual perceived risk p as h = 1-(1-p)^(1/4).
rs = 0;                              // stablecoin yield, quarterly
h_bill = 0;                          // perceived haircut on T-bill reserves, quarterly
h_dep = 0;                           // perceived haircut on deposit reserves, quarterly
eta = 0;                             // no equity buffer
smoothing = 0.0001;                  // 1bp in peg units
corner_share = 1;                    // baseline regime: all reserves in deposits
interior_mode = 0;                   // 1 imposes the issuer's first-order condition instead

// Discount factor shock: iid Beta draws whose product over four quarters has the annual mean
// 0.99 and SD 0.0034 (estimated from FRED real rates). The Beta shapes need
// beta_sd^2 < beta_mean*(1-beta_mean).
beta_sd = sqrt((0.99^2+0.0034^2)^(1/4)-beta_mean^2);
beta_a = beta_mean*(beta_mean*(1-beta_mean)/beta_sd^2-1);
beta_b = (1-beta_mean)*(beta_mean*(1-beta_mean)/beta_sd^2-1);


model;

// Local definitions. The preprocessor substitutes these into the equations, with their
// leads and lags; they are not variables.

// Households: log utility, so the stochastic discount factor is beta_t*c/c(+1). The user cost
// of a liquid asset is the share of a dollar given up by holding it for a quarter: one minus
// its expected discounted payoff (e0 per safe dollar, e1 per stablecoin dollar).
# sdf = beta_t*c/c(+1);
# costd = 1-(1+rd)*e0;
# costs = 1-(1+rs)*e1;
# costx = 1-e0;
# st = exp(log_s);
# sold = exp(log_s(-1));

// Firms: idiosyncratic lognormal shocks (mean one, log SD sigma_m). A firm defaults when its
// shock is below mbar; df is the share of firms that default and lost the share of capital
// they hold, which produces nothing (z is the capital that does).
# df = normcdf((log(mbar)+sigma_m^2/2)/sigma_m);
# lost = normcdf((log(mbar)-sigma_m^2/2)/sigma_m);
# df_next = normcdf((log(mbar(+1))+sigma_m^2/2)/sigma_m);
# lost_next = normcdf((log(mbar(+1))-sigma_m^2/2)/sigma_m);
# z = k(-1)*(1-lost);
// Slope of the default rate in the threshold, next quarter (2.506628274631 = sqrt(2*pi)).
# df_slope = exp(-((log(mbar(+1))+sigma_m^2/2)/sigma_m)^2/2)/(2.506628274631*sigma_m*mbar(+1));
// Factor prices net of the markup and the output tax, monopoly profits and the deadweight loss
// of taxes.
# aftertax = (phi-1)/phi*(1-tau);
# wage = aftertax*(1-alpha)*y/n;
# pz = aftertax*alpha*y/z;
# pz_next = (phi-1)/phi*(1-tau(+1))*alpha*y(+1)/(k*(1-lost_next));
# markup = (1-tau)*y/phi;
# taxw = zeta*tau^2*y;

// Real payoff of one unit of last quarter's face value: the share due now plus the market
// value of the rest, deflated by inflation. Defaulting firms pay nothing on the share due.
# pl = (chi*(1-df)+(1-chi)*qm)/infl;
# pb = (chi+(1-chi)*ql)/infl;
# pbb = (chi_b+(1-chi_b)*qb)/infl;
# pl_next = (chi*(1-df_next)+(1-chi)*qm(+1))/infl;
# pb_next = (chi+(1-chi)*ql(+1))/infl;
# pbb_next = (chi_b+(1-chi_b)*qb(+1))/infl;

// Banks: a liquidity cost that falls with the T-bills maturing this quarter, and deposits
// from households and from the issuer, both owed the deposit rate.
# liqcost = ell0/ell1*exp(-ell1*chi_b*bills(-1)/infl);
# alldep = d+(1+eta)*reserve_share*st;
# olddep = d(-1)+(1+eta)*reserve_share(-1)*sold;

// Stablecoin issuer: last quarter's reserves valued at settlement against the promised
// (1+rs) per coin. Its deposits are uninsured, so they pay the recovery rate bankrec.
# reserveA = (1+eta)*sold*((1-reserve_share(-1))*pbb/qb(-1)
                           +reserve_share(-1)*(1+rd(-1))/infl*bankrec);
# reserveD = (1+rs)*sold/infl;
# reserve_ratio = reserveA/reserveD;
// gap: expected gross reserve return per coin over the promised payout. Rinc: the extra
// return from moving reserves out of T-bills into deposits.
# Rinc = (1+eta)*((1+rd)*bankrec(+1)-(chi_b+(1-chi_b)*qb(+1))/qb);
# gap = (1+eta)*(chi_b+(1-chi_b)*qb(+1))/qb+reserve_share*Rinc-(1+rs);
// Smooth |gap| and a smooth indicator of gap > 0, with the width of the peg settlement.
# abs_gap = sqrt(gap^2+(smoothing*(1+rs))^2);
# solvent_weight = (1+gap/abs_gap)/2;
// Coin demand as a function of the reserve share: s = omega_d*c*Ks/(Bcost+costs*Ks).
# Ks = (omega_s*costd/costs)^elas;
# Bcost = costd+costx*(omega_x*costd/costx)^elas;

// Central bank: holds long bonds against the cash-like asset and pays its profit to the
// government.
# divcb = pb*x(-1)/ql(-1)-x(-1)/infl;


// Discount factor: an iid draw, observed before date-t choices.
[name='Discount factor shock']
beta_t = beta_mean+eps_beta;


// Households. Equations with leads hold in conditional expectation. A stablecoin dollar is
// valued with the perceived haircut, not with the realized peg payout.
[name='Value today of a safe dollar paid next quarter']
e0 = sdf/infl;

[name='Value today of a stablecoin dollar paid next quarter']
e1 = e0*(1-perceived_haircut);

[name='Perceived haircut on stablecoins']
perceived_haircut = h_bill*(1-reserve_share)+h_dep*reserve_share+run_haircut;

// Liquidity demand: deposits, stablecoins and cash are substitutes with elasticity elas.
// log_s keeps stablecoin holdings positive.
[name='Stablecoin demand']
log_s = log(d)+elas*(log(omega_s)+log(costd)-log(costs));

[name='Cash demand']
x = d*(omega_x*costd/costx)^elas;

[name='Liquidity demand']
costd*d+costs*st+costx*x = omega_d*c;

[name='Labor supply']
wage = omega_n*c*n;

// Deposits are repaid in full (insured); coins pay peg per promised dollar.
[name='Household budget constraint']
c+d+st+x = wage*n+markup-taxw+(1+rd(-1))/infl*d(-1)+peg*reserveD+x(-1)/infl+divb+divs;


// Firms. Capital is financed partly with long-term bank loans. A firm defaults when the
// repayment due exceeds its capital income. Firms know that more borrowing raises their default
// risk and so lowers the price of their loans (Hofmann et al., Appendix A.4). risk_wedge is
// lambda_t*mbar/l in their notation, with lambda_t the multiplier on the default threshold.
// Loans are long-term, so today's risk choice also moves next quarter's: mbar_slope is the
// slope of that policy, d mbar(+2)/d mbar(+1), and qm_slope the slope of the loan price.
[name='Production']
y = prod*z^alpha*n^(1-alpha);

[name='Firm default threshold']
mbar = chi*l(-1)/(infl*pz*k(-1));

[name='Loan demand']
qm = beta_f*pl_next+risk_wedge;

[name='Capital demand']
1 = beta_f*(1-delta+pz_next*(1-lost_next))+risk_wedge*l/k;

[name='Default risk choice']
risk_wedge*l/mbar(+1) = -qm_slope*(l-(1-chi)*l(-1)/infl)
    -beta_f*(l(+1)-(1-chi)*l/infl)*qm_slope(+1)*mbar_slope;

[name='Slope of the risk policy']
risk_wedge+mbar(+1)*qm_slope = beta_f*(1-chi)/infl*mbar(+1)*qm_slope(+1)*mbar_slope;

[name='Slope of the loan price']
qm_slope = (sdf*(1-banklost(+1))+(1-kappa)*cheap)/infl
    *(-chi*df_slope+(1-chi)*qm_slope(+1)*mbar_slope);

[name='Investment']
invest = k-(1-delta)*k(-1);

[name='Firm-owner dividends']
divf = pz*z-chi*l(-1)/infl*(1-df)-invest+qm*(l-(1-chi)*l(-1)/infl);


// Banks. Each bank's assets get an iid lognormal shock (mean one, log SD sigma_mu); a bank
// fails when its assets fall short of its deposits, and its depositors share its assets.
[name='Bank assets']
bank_A = pl*l(-1)+pbb*bills(-1)+pb*bonds(-1)-liqcost;

[name='Bank deposits owed']
bank_D = (1+rd(-1))/infl*olddep;

[name='Share of banks failing']
bankfail = normcdf((log(bank_D/bank_A)+sigma_mu^2/2)/sigma_mu);

[name='Share of bank assets in failing banks']
banklost = normcdf((log(bank_D/bank_A)-sigma_mu^2/2)/sigma_mu);

[name='Recovery rate on bank deposits']
bankrec = 1-bankfail+bank_A/bank_D*banklost;

// Capital requirement, binding: deposits plus interest equal the expected assets next quarter
// less kappa times the expected loan payoff. Capital is required against loans only, so the
// issuer's deposits add leverage without adding equity.
[name='Capital requirement']
(1+rd)/infl*alldep = bank_A(+1)-kappa*pl_next*l;

// Asset pricing. cheap is what bank owners gain per unit of promised deposit repayment: it
// raises infl/(1+rd) today and is repaid only by surviving banks. It is the multiplier on the
// capital requirement. cheap, epl, epb and epbill are separate variables so that the products
// below are products of conditional expectations, as in the bank's first-order conditions,
// not expectations of products.
[name='Shadow value of deposit funding']
cheap = infl/(1+rd)-sdf*(1-bankfail(+1));

[name='Expected loan payoff']
epl = pl_next;

[name='Expected long bond payoff']
epb = pb_next;

[name='Expected T-bill payoff']
epbill = pbb_next;

[name='Loan pricing']
qm = sdf*(1-banklost(+1))*pl_next+(1-kappa)*cheap*epl;

[name='Long bond pricing']
ql = sdf*(1-banklost(+1))*pb_next+cheap*epb;

// T-bills also lower next quarter's liquidity cost: their convenience yield.
[name='T-bill pricing']
qb = sdf*(1-banklost(+1))*pbb_next+cheap*epbill
     +(sdf*(1-banklost(+1))+cheap)*chi_b/infl*ell0*exp(-ell1*chi_b*bills/infl);

// Dividends: equity of surviving banks plus new deposits, less the cost of new assets
// (negative values are equity injections).
[name='Bank dividends']
divb = (1-banklost)*bank_A-(1-bankfail)*bank_D+alldep-qm*l-qb*bills-ql*bonds;


// Stablecoin issuer. Each coin pays peg per promised dollar: the minimum of one and the
// reserve ratio, smoothed over a width of 1bp so the model stays differentiable.
[name='Peg settlement']
peg = (1+reserve_ratio-sqrt((1-reserve_ratio)^2+smoothing^2))/2;

// Each quarter the old issuer settles pro rata and pays out what is left; a new issuer starts
// with equity eta per coin.
[name='Issuer dividends']
divs = reserveA-peg*reserveD-eta*st;

// Value per coin: the expected discounted smooth max(gap, 0) less the equity buffer.
[name='Issuer value per coin']
issuer_value = sdf/infl*(gap+abs_gap)/2-eta;

// The issuer chooses its deposit share to maximize s*issuer_value, taking prices, consumption
// and the bank recovery rate as given. Moving reserves into deposits changes the value per
// coin by issuer_dvalue and, when h_dep differs from h_bill, the coin user cost by
// issuer_dcost, which moves demand: d log(s)/d share =
// -(elas*Bcost+costs*Ks)/(costs*(Bcost+costs*Ks))*issuer_dcost. issuer_gradient is the
// derivative of s*issuer_value with respect to the share, divided by s.
[name='Marginal value of the deposit share']
issuer_dvalue = sdf/infl*Rinc*solvent_weight;

[name='Marginal effect of the deposit share on the coin user cost']
issuer_dcost = (1+rs)*e0*(h_dep-h_bill);

[name='Issuer profit gradient']
issuer_gradient = issuer_dvalue
                  -issuer_value*issuer_dcost*(elas*Bcost+costs*Ks)/(costs*(Bcost+costs*Ks));

// Reserve choice. interior_mode = 0 fixes the share at a corner (corner_share = 0 or 1);
// interior_mode = 1 imposes the first-order condition. The experiments solve all three regimes.
// A regime is an equilibrium only if its share is a best response at its own prices: at all
// deposits issuer_gradient >= 0, at all bills issuer_gradient <= 0, and an interior solution
// always is, because at given prices profit has one peak in the share (checked on a grid of 1,001
// shares at every equilibrium). The notebook applies these conditions and keeps the most profitable
// equilibrium.
[name='Reserve choice']
(1-interior_mode)*(reserve_share-corner_share)+interior_mode*issuer_gradient=0;


// Government and central bank
[name='Total debt']
Bb+Bl = debt_total;

// Average maturity in quarters (bills last 1/chi_b quarters, bonds 1/chi) falls as the long
// bond - T-bill spread rises (phi_b < 0). At this phi_b the response is tiny: the bill share
// stays at 18% in every experiment.
[name='Maturity rule']
(Bb/chi_b+Bl/chi)/(Bb+Bl) = m0+phi_b*((chi/ql-chi)-chi_b*(1/qb-1)-spread0);

// Deposit insurance makes households whole, not the issuer (equal priority before insurance).
[name='Deposit insurance']
INS = (1+rd(-1))/infl*d(-1)*(1-bankrec);

// The output tax balances the budget every quarter: spending, deposit insurance and debt
// coming due are paid by taxes, new debt issuance and central bank profits.
[name='Government budget']
g+INS+(chi*Bl(-1)+chi_b*Bb(-1))/infl
    = tau*y+ql*(Bl-(1-chi)*Bl(-1)/infl)+qb*(Bb-(1-chi_b)*Bb(-1)/infl)+divcb;


// Market clearing: banks hold the T-bills the issuer does not (the issuer buys a market
// value of reserves) and the long bonds the central bank does not.
[name='T-bill market clearing']
bills = Bb-(1+eta)*(1-reserve_share)*st/qb;

[name='Long bond market clearing']
bonds = Bl-x/ql;


// Reporting
[name='Stablecoin holdings']
s = st;

[name='Issuer reserve assets']
issuer_assets = reserveA;

[name='Issuer promised redemptions']
issuer_liabilities = reserveD;

[name='Issuer deposits']
issuer_deposits = (1+eta)*reserve_share*st;

[name='Issuer T-bills']
issuer_bills = (1+eta)*(1-reserve_share)*st;

[name='Perceived payout per coin']
peg_subj = 1-perceived_haircut;

[name='Output growth']
output_growth = log(y/y(-1));

// The goods market clears by Walras' law; rc_gap checks it and should be zero.
[name='Resource constraint check']
rc_gap = y-c-divf-g-invest-liqcost-taxw;

end;


// Where these numbers come from: they are not inputs. They are the model's baseline steady
// state, the values of all the variables that solve the equations above at the calibrated
// parameters (deposit-backed issuer, no stablecoin yield, no perceived risk). Dynare's steady()
// below re-solves them every run, in about a second; they are written here only as the solver's
// starting guess, rounded to 3 significant digits (the solver gets the exact values from the
// equations; rounding the guess does not change the result). The comments say
// where each group comes from.
initval;
    // Fixed by the parameters or by definition
    beta_t = 0.997;                 // = beta_mean (no shock in steady state): 0.99 a year
    eps_beta = 0;                   // no shocks in steady state
    run_haircut = 0;
    reserve_share = 1;              // = corner_share: the issuer holds 100% deposits
    perceived_haircut = 0;          // h_bill = h_dep = 0: no perceived risk
    peg_subj = 1;                   // 1 - perceived haircut
    e0 = 0.993;                     // beta / inflation: value of a safe dollar next quarter
    e1 = 0.993;                     // = e0, since the perceived haircut is 0
    issuer_deposits = 0.0039;       // = s, since all reserves are deposits
    issuer_bills = 0;
    issuer_dcost = 0;               // zero when h_dep = h_bill
    output_growth = 0;              // steady state: output does not change
    rc_gap = 0;                     // resource-constraint check, zero when the model is solved

    // Pinned by the calibration targets (Appendix A)
    n = 0.3;                        // hours worked: target 0.30
    k = 0.911;                      // capital = 2.1 x annual output (4y)
    s = 0.0039;                     // stablecoins: $283bn = 31,500 x s / (4y)
    x = 0.0321;                     // cash: 8% of annual output without stablecoins, 7.4% with them
    Bb = 0.0951;                    // T-bills: 18% of total debt (0.5281)
    Bl = 0.433;                     // long bonds: the other 82%
    bankfail = 0.00157;             // share of banks failing per quarter (0.15% without stablecoins)
    rd = 0.00652;                   // deposit rate (quarterly): 40bp a year below the safe rate

    // Solved jointly by Dynare from the equations
    c = 0.0511;                     // household consumption
    d = 0.64;                       // household deposits
    log_s = -5.5468;                // log of s
    y = 0.109;                      // output (quarterly)
    l = 0.246;                      // bank loans
    mbar = 0.509;                   // firm default threshold
    invest = 0.0202;                // investment
    divf = 0.0034;                  // firm-owner dividends
    risk_wedge = 0.00278;           // marginal cost of default risk
    qm_slope = -0.0514;             // slope of the loan price
    mbar_slope = 0.95;              // slope of the risk policy: (1-chi)/(infl*beta_f)
    qm = 0.878;                     // loan price
    ql = 0.885;                     // long bond price
    qb = 0.989;                     // T-bill price
    bills = 0.0951;                 // T-bills held by banks (= Bb, since the issuer holds none)
    bonds = 0.397;                  // long bonds held by banks
    bank_A = 0.662;                 // bank assets
    bank_D = 0.645;                 // deposits banks owe
    banklost = 0.00153;             // share of bank assets in failing banks
    bankrec = 1;                    // recovery rate on bank deposits
    cheap = 0.00253;                // shadow value of deposit funding
    epl = 0.88;                     // expected loan payoff
    epb = 0.887;                    // expected long bond payoff
    epbill = 0.99;                  // expected T-bill payoff
    divb = -0.000145;               // bank dividends
    peg = 1;                        // payout per promised dollar: 1 (up to the 1bp smoothing)
    divs = 2.53e-05;                // issuer dividends
    issuer_value = 0.00647;         // issuer value per coin
    issuer_dvalue = 0.00102;        // marginal value of the deposit share
    issuer_gradient = 0.00102;      // issuer profit gradient (> 0: deposits are the best choice)
    tau = 0.204;                    // output tax rate (20.4%)
    INS = 2.58e-06;                 // deposit insurance payout
    issuer_assets = 0.00391;        // issuer reserves at settlement
    issuer_liabilities = 0.00388;   // what the issuer owes holders
end;

// solve_algo=2 applies Newton steps with a line search to the model's recursive blocks; the
// default trust-region solver fails in most experiments. solve_steady below uses the same settings.
steady(solve_algo=2, maxit=500, tolf=1e-10, tolx=1e-10);

// Used by Dynare's own moments and impulse responses; the experiments simulate with Beta draws.
shocks;
    var eps_beta; stderr beta_sd;
end;


// ---------------------------------------------------------------------------------------------
// Experiments. Everything below is Octave code that solves the model at different yields and
// reserves and saves the results in data/model, which the notebook reads. All of it takes about
// 15 minutes. In backing and share columns, 1 is 100% deposits, 0 is 100% T-bills and -1 is no
// stablecoins. Perceived risk of 5bp a quarter is 0.2% a year.
// ---------------------------------------------------------------------------------------------

verbatim;

1;

% ----- Helpers -----

function index = at(names)
% Positions of endogenous variables in a steady-state vector.
global M_
[found, index] = ismember(names, M_.endo_names);
assert(all(found), 'unknown variable');
end


function set_params(varargin)
% Set parameters from name, value pairs.
for i = 1:2:numel(varargin)
    set_param_value(varargin{i}, varargin{i+1});
end
end


function r = quarterly(percent)
% A yield in % a year as a quarterly rate.
r = (1+percent/100)^(1/4)-1;
end


function save_csv(name, header, rows)
fid = fopen(fullfile('data', 'model', [name '.csv']), 'w');
fprintf(fid, '%s\n', header);
fprintf(fid, [repmat('%.12g,', 1, size(rows, 2)-1) '%.12g\n'], rows');
fclose(fid);
end


function [ys, converged] = solve_steady(guess)
% The steady state at the current parameters, with the same settings as steady() above.
global M_ options_ oo_
options_.solve_algo = 2;
options_.solve_tolf = 1e-10;
options_.solve_tolx = 1e-10;
options_.steady.maxit = 500;
try
    [ys, ~, info] = evaluate_steady_state(guess, [oo_.exo_steady_state; oo_.exo_det_steady_state], M_, options_, ...
                                          ~options_.steadystate.nocheck);
    converged = info(1) == 0;
catch
    ys = guess;
    converged = false;
end
end


function [ys, valid, profit] = solve_regime(base, regime, varargin)
% The steady state when the issuer holds all T-bills (regime 0), all deposits (1), or the mix that satisfies its
% first-order condition (2), after setting the parameters given as name, value pairs. It is valid if the share is
% in [0, 1], the goods market clears, and stablecoins and banks' T-bills are not negative. A mix is solved from
% the steady state with the share fixed at 0.5, then 0.2, then 0.8, until one is valid.
set_params(varargin{:}, 'interior_mode', double(regime == 2), 'corner_share', double(regime == 1));
starts = regime;
if regime == 2
    starts = [0.5 0.2 0.8];
end
ys = nan(size(base));
valid = false;
for start = starts
    guess = base;
    guess(at('reserve_share')) = start;
    if regime == 2
        set_params('interior_mode', 0, 'corner_share', start);
        [fixed, converged] = solve_steady(guess);
        if converged
            guess = fixed;
        end
        set_params('interior_mode', 1, 'corner_share', 0);
    end
    [solution, converged] = solve_steady(guess);
    if converged
        ys = solution;
        share = ys(at('reserve_share'));
        valid = isreal(ys) && all(isfinite(ys)) && share > -1e-6 && share < 1+1e-6 ...
                && abs(ys(at('rc_gap'))) < 1e-7 && ys(at('s')) > 0 && ys(at('bills')) >= 0;
        if valid
            break
        end
    end
end
profit = ys(at('issuer_value'))*ys(at('s'));
end


function r = bill_rate(ys)
% The T-bill rate, % a year.
chi_b = get_param_by_name('chi_b');
qb = ys(at('qb'));
r = 100*(((chi_b+(1-chi_b)*qb)/qb)^4-1);
end


% ----- Calibration: every parameter, and the ten moments the calibration targets -----

function calibration()
global M_ oo_
fid = fopen('data/model/model_parameters.csv', 'w');
fprintf(fid, 'name,value\n');
for i = 1:numel(M_.param_names)
    fprintf(fid, '%s,%.17g\n', M_.param_names{i}, M_.params(i));
end
fclose(fid);

% stablecoins in the baseline, $bn with GDP of $31.5tn; the other nine in the economy without stablecoins
stablecoins = 31500*oo_.steady_state(at('s'))/(4*oo_.steady_state(at('y')));
set_params('omega_s', 1e-8);            % not 0, because log_s uses log(omega_s)
[ys, converged] = solve_steady(oo_.steady_state);
assert(converged, 'calibration: no steady state without stablecoins');
v = @(name) ys(at(name));
p = @get_param_by_name;
annual = @(r) (1+r)^4-1;
gdp = 4*v('y');
firm_default = 0.5*erfc(-(log(v('mbar'))+p('sigma_m')^2/2)/p('sigma_m')/sqrt(2));
risk_free = p('infl')/p('beta_mean')-1;
% the convenience yield compares the T-bill yield with the one T-bills would have without their liquidity value
chi_b = p('chi_b');
infl = p('infl');
qb = v('qb');
liquidity = chi_b/infl*p('ell0')*exp(-p('ell1')*chi_b*v('bills')/infl);
discount = qb/((chi_b+(1-chi_b)*qb)/infl+liquidity);
qb_plain = discount*chi_b/infl/(1-discount*(1-chi_b)/infl);
moments = {
    'labor',                       v('n'),                                                   'share of time'
    'capital_to_gdp',              v('k')/gdp,                                               'ratio to annual GDP'
    'government_spending_to_gdp',  100*p('g')/v('y'),                                        'percent of GDP'
    'cash_to_gdp',                 100*v('x')/gdp,                                           'percent of annual GDP'
    'firm_leverage',               100*v('l')/v('k'),                                        'percent'
    'firm_default_rate',           100*(1-(1-firm_default)^4),                               'percent per year'
    'bank_failure_rate',           100*(1-(1-v('bankfail'))^4),                              'percent per year'
    'deposit_spread',              1e4*(annual(v('rd'))-annual(risk_free)),                  'bp'
    'tbill_convenience_yield',     1e4*(annual(chi_b*(1/qb-1))-annual(chi_b*(1/qb_plain-1))), 'bp'
    'stablecoins',                 stablecoins,                                              '$bn'
}';
fid = fopen('data/model/calibration_moments.csv', 'w');
fprintf(fid, 'moment,value,unit\n');
fprintf(fid, '%s,%.12g,%s\n', moments{:});
fclose(fid);
end


% ----- Steady states at every yield with the issuer's deposit share held fixed -----

function steady_states()
% Shares of 0 to 1 with 0.2% a year of perceived risk, then all T-bills and all deposits with none and with 1%.
% risk_bp is the perceived haircut in bp a quarter. ok = 0 where banks would have to hold negative T-bills.
global M_ oo_
base = oo_.steady_state;
one_percent = 1-0.99^(1/4);
cases = [repmat(5e-4, 6, 1), (0:0.2:1)'; 0, 0; 0, 1; one_percent, 0; one_percent, 1];
rows = [];
for i = 1:size(cases, 1)
    for yield = [0:0.1:1.7 1.718]
        rows(end+1, :) = fixed_share(base, cases(i, 1), cases(i, 2), yield);
    end
end
set_params('omega_s', 1e-8);            % no stablecoins
rows(end+1, :) = fixed_share(base, 0, 1, 0);
rows(end, 2) = -1;
save_csv('steady_states', ['risk_bp,share,yield_pct,' strjoin(M_.endo_names(:)', ',') ',ok'], rows);
end


function row = fixed_share(base, risk, share, yield)
set_params('h_bill', risk, 'h_dep', risk, 'rs', quarterly(yield), 'interior_mode', 0, 'corner_share', share);
base(at('reserve_share')) = share;
[ys, converged] = solve_steady(base);
ok = converged && isreal(ys) && all(isfinite(ys)) && abs(ys(at('rc_gap'))) < 1e-7 && ys(at('s')) >= 0 && ys(at('bills')) >= 0;
row = [1e4*risk, share, yield, ys', ok];
end


% ----- The issuer's reserve choice by yield and perceived risk on deposits -----

function reserve_choice()
% All T-bills (regime 0), all deposits (1) and a mix (2), with 5bp a quarter of perceived risk on T-bills. The
% notebook keeps the most profitable one that is a best response at its own prices: all deposits if
% issuer_gradient >= 0, all T-bills if it is <= 0, a mix always.
global oo_
set_params('h_bill', 5e-4, 'h_dep', 5e-4);
[base, converged] = solve_steady(oo_.steady_state);
assert(converged, 'reserve_choice: no starting steady state');
keep = at({'reserve_share', 'y', 's', 'd', 'l', 'tau', 'qb', 'Bb', 'bills'});
issuer = at({'issuer_value', 'issuer_gradient', 'rd'});
rows = [];
for h_dep = [5 7.5 10 12.5 15 20 25 30]
    for yield = [0:.1:1.7 1.718]
        for regime = 0:2
            [ys, valid, profit] = solve_regime(base, regime, 'h_dep', h_dep/1e4, 'rs', quarterly(yield));
            rows(end+1, :) = [h_dep, 5, yield, regime, ys(keep)', profit, valid, ys(issuer)'];
        end
    end
end
save_csv('reserve_choice', ['hdep_bp,hbill_bp,yield_pct,regime,share,y,s,d,l,tau,qb,Bb,bank_bills,profit,ok,' ...
                            'issuer_value,issuer_gradient,rd'], rows);
end


% ----- The highest yield a T-bill-backed issuer can pay, and the issuer's margin at each yield -----

function yield_limits()
% Walks the yield up, then bisects, to where the T-bill rate less the yield is zero (limit 1) and to where the
% issuer needs every T-bill in the economy (limit 2). crossed = 1 if the model solves past the limit, so that it is
% a true crossing and not a failure of the solver.
global oo_
rows = [];
for risk = [0 5e-4]
    for limit = 1:2
        ys = oo_.steady_state;
        lo = 0;
        hi = NaN;
        for yield = 0:0.05:2.5
            [next, gap] = tbill_gap(ys, yield, risk, limit);
            if ~(gap >= 0)
                hi = yield;
                break
            end
            ys = next;
            lo = yield;
        end
        crossed = gap < 0;
        while hi-lo > 1e-9
            mid = (lo+hi)/2;
            [next, gap] = tbill_gap(ys, mid, risk, limit);
            if gap >= 0
                ys = next;
                lo = mid;
            else
                hi = mid;
                crossed = crossed || gap < 0;
            end
        end
        [~, gap] = tbill_gap(ys, lo, risk, limit);
        rows(end+1, :) = [risk, limit, lo, crossed, gap, bill_rate(ys), ys(at('bills')), 100*ys(at('s'))/(4*ys(at('y'))), ...
                          ys(at('issuer_assets'))/ys(at('issuer_liabilities')), ys(at('rc_gap'))];
    end
end
save_csv('yield_limits', ['risk,limit,yield_pct,crossed,gap,bill_rate_pct,bank_bills,coins_gdp,reserve_ratio,' ...
                          'rc_gap'], rows);

rows = [];                              % what reserves earn less the yield, % a year, with 0.2% perceived risk
for backing = [1 0]
    ys = oo_.steady_state;
    for yield = 0:0.05:2
        [ys, valid] = solve_regime(ys, backing, 'h_bill', 5e-4, 'h_dep', 5e-4, 'rs', quarterly(yield));
        earned = bill_rate(ys);
        if backing == 1
            earned = 100*((1+ys(at('rd')))^4-1);
        end
        rows(end+1, :) = [backing, yield, earned, earned-yield, valid];
    end
end
save_csv('issuer_margin_curve', 'backing,yield_pct,reserve_return_pct,margin_pp,valid', rows);
end


function [ys, gap] = tbill_gap(ys, yield, risk, limit)
% What is left before the limit; NaN if there is no solution.
ys = solve_regime(ys, 0, 'h_bill', risk, 'h_dep', risk, 'rs', quarterly(yield));
gap = NaN;
if isreal(ys) && all(isfinite(ys))
    gap = ys(at('bills'));
    if limit == 1
        gap = bill_rate(ys)-yield;
    end
end
end


% ----- Random discount factor shocks: stress quarters, volatility and the issuer's reserves -----

function beta_shocks()
% 1,000 paths of 40 quarters (first order), with the same draws in every case. A stress quarter is one with beta at
% least 2 SD below its mean. ds_gdp, dd_gdp and dall_gdp are the average changes in a stress quarter in stablecoins,
% household deposits and all bank deposits (% of annual GDP); ds_pct and worst_ds_pct are the average and largest
% falls in stablecoins (%); sd_c is the SD of consumption; ratio_* is the issuer's reserves over what it owes.
% tbills_negative is the share of quarters (%) in which banks' T-bills fall below zero, which the model does not rule
% out: with 0.2% of perceived risk, 2.3% of quarters with T-bill backing at 1.718% and none at 1.5% or below.
% Leaving those quarters out changes little.
global M_ options_ oo_
a = get_param_by_name('beta_a');
b = get_param_by_name('beta_b');
sigma_mu = get_param_by_name('sigma_mu');
omega_s = get_param_by_name('omega_s');
rng(416);
draws = betaincinv(rand(40, 1000), a, b)-get_param_by_name('beta_mean');
stress = draws <= -2*sqrt(a*b/((a+b)^2*(a+b+1)));
options_.order = 1;
options_.irf = 0;
options_.nograph = true;
options_.noprint = true;
base = oo_.steady_state;
rows = [];
for risk = [5e-4 0]
    yields = 0:0.25:1.5;
    if risk > 0
        yields(end+1) = 1.718;          % with no perceived risk, T-bills run out at 1.547%
    end
    for backing = [1 0 -1]
        for yield = yields
            if backing < 0
                set_params('omega_s', 1e-8, 'rs', 0, 'h_bill', 0, 'h_dep', 0, 'corner_share', 1, 'interior_mode', 0);
                [ys, valid] = solve_steady(base);
            else
                set_params('omega_s', omega_s);
                [ys, valid] = solve_regime(base, backing, 'rs', quarterly(yield), 'h_bill', risk, 'h_dep', risk);
            end
            assert(valid, 'beta_shocks: no valid steady state');
            ys = solve_steady(ys);
            oo_.steady_state = ys;
            [info, oo_, options_, M_] = stoch_simul(M_, options_, oo_, {});
            assert(info(1) == 0, 'beta_shocks: stoch_simul failed');
            paths = zeros(M_.endo_nbr, 41, 1000);               % the first column is the steady state
            for j = 1:1000
                shocks = zeros(40, M_.exo_nbr);
                shocks(:, strcmp(M_.exo_names, 'eps_beta')) = draws(:, j);
                paths(:, :, j) = simult_(M_, options_, ys, oo_.dr, shocks, 1);
            end
            get = @(name) squeeze(paths(at(name), :, :));
            gdp = 100/(4*ys(at('y')));
            on = @(x) mean(x(stress));
            s = get('s');
            d = get('d');
            c = get('c');
            fall = 100*diff(s)./s(1:end-1, :);
            fail = 50*erfc(-(log(get('bank_D')./get('bank_A'))+sigma_mu^2/2)/(sqrt(2)*sigma_mu))(2:end, :);
            ratio = (get('issuer_assets')./get('issuer_liabilities'))(2:end, :);
            rows(end+1, :) = [1e4*risk, backing, yield, 100*mean(stress(:)), gdp*on(diff(s)), gdp*on(diff(d)), ...
                              gdp*on(diff(d+get('issuer_deposits'))), on(fall), min(fall(:)), on(fail), mean(fail(~stress)), ...
                              100*mean(std(c(2:end, :)))/ys(at('c')), quantile(ratio(:), [0.5 0.99])(:)', min(ratio(:)), ...
                              100*mean(ratio(:) < 1), 100*mean((get('bills')(2:end, :) < 0)(:))];
        end
    end
end
rows(rows(:, 2) < 0, [5 8 9 13 14 15 16]) = NaN;                % these need stablecoins
save_csv('beta_shocks', ['risk_bp,backing,yield_pct,stress_share,ds_gdp,dd_gdp,dall_gdp,ds_pct,worst_ds_pct,' ...
                         'fail_stress,fail_normal,sd_c,ratio_p50,ratio_p99,ratio_min,depeg_quarters,' ...
                         'tbills_negative'], rows);
end


% ----- A run on 75% of stablecoins -----

function stablecoin_run()
% The run is imposed: it is not a panic that starts because other households redeem. In quarter 1 the perceived
% haircut jumps by enough that households redeem 75% of stablecoins (jump_bp, in bp a quarter), then the increase
% halves every quarter. There is no fire-sale discount on T-bills. Perfect foresight over 120 quarters; the secant
% method finds the size of the jump. Quarter 0 is before the run.
global M_ options_ oo_
options_.periods = 120;
options_.dynatol.f = 1e-9;
options_.dynatol.x = 1e-9;
options_.simul.maxit = 12;
oo_.initial_steady_state = [];
base = oo_.steady_state;
names = {'bankfail', 's', 'd', 'y', 'peg'};
rows = [];
for backing = [1 0]
    jump = 2.1e-3;                      % first guess; each yield starts from the last one's
    for yield = [0:0.25:1.5 1.718]
        [ys, valid] = solve_regime(base, backing, 'h_bill', 5e-4, 'h_dep', 5e-4, 'rs', quarterly(yield));
        assert(valid, 'stablecoin_run: no valid steady state');
        oo_.steady_state = ys;
        path = [];
        last = 0;                       % the previous jump, and the share of stablecoins left after it
        last_left = 1;
        left = 1;
        for attempt = 1:40
            trial = run_path(ys, jump, path);
            if isempty(trial)           % no solution: try a smaller jump
                jump = (jump+last)/2;
                continue
            end
            path = trial;
            left = path(at('s'), 2)/ys(at('s'));
            if abs(left-.25) < 1e-6
                break
            end
            slope = (log(left)-log(last_left))/(jump-last);
            last = jump;
            last_left = left;
            jump = jump+(log(.25)-log(left))/slope;
        end
        assert(abs(left-.25) < 1e-6, 'stablecoin_run: no solution');
        rows = [rows; repmat([backing yield], 9, 1), (0:8)', path(at(names), 1:9)', repmat(1e4*jump, 9, 1)];
    end
end
save_csv('stablecoin_run', ['backing,yield_pct,quarter,' strjoin(names, ',') ',jump_bp'], rows);
end


function path = run_path(ys, jump, guess)
% The economy's path after the jump; empty if there is no solution.
global M_ options_ oo_
path = [];
try
    oo_ = perfect_foresight_setup(M_, options_, oo_);
    if ~isempty(guess)
        oo_.endo_simul = guess;
    end
    oo_.endo_simul(:, 1) = ys;
    oo_.exo_simul(2:end-1, strcmp(M_.exo_names, 'run_haircut')) = jump*0.5.^(0:options_.periods-1)';
    evalc('oo_ = perfect_foresight_solver(M_, options_, oo_);');
    if oo_.deterministic_simulation.status
        path = oo_.endo_simul;
    end
catch
end
end


% ----- Run them all, each from the baseline -----

if ~isfolder('data/model')
    mkdir('data/model');
end
baseline = {M_, options_, oo_};
for experiment = {'calibration', 'steady_states', 'yield_limits', 'beta_shocks', 'stablecoin_run', 'reserve_choice'}
    [M_, options_, oo_] = baseline{:};
    tic;
    feval(experiment{1});
    fprintf('%s done in %.0f s\n', experiment{1}, toc);
end
[M_, options_, oo_] = baseline{:};

end;
