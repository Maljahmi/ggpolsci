# Recipe gallery

Ten figures that political scientists draw often, each in a few lines.
Nine are styled with
[`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md);
the seat chart uses
[`theme_void()`](https://ggplot2.tidyverse.org/reference/ggtheme.html),
since it has no axes. Six use other packages for the method (the
specification curve uses [`lm()`](https://rdrr.io/r/stats/lm.html), with
sandwich for robust standard errors and patchwork to join its two
panels, and the last three use ggpolsci’s own scales and seat chart), so
those packages must be installed to run the code. ggpolsci does not need
them. To save a figure at a journal’s size and resolution, see
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
and the `journal_specs` table.

``` r

library(ggpolsci)
library(ggplot2)
```

Every recipe below assumes these two lines have run. The method packages
are called with `::`, so they only need to be installed.

**Every number in the first seven recipes comes from simulated data.**
The data are made up for the recipe, with a seed so they repeat. No
result here is a finding about the world: the point is to show the
figure, the method behind it and the words to go with it. The last three
recipes use `elections_example`, a small table of real results that
ships with the package.

The recipes show figures, not research designs. Each method has
assumptions that the simulation satisfies by construction and real data
may not.

## 1. Coefficient plot

Use it to show a regression at a glance: each dot is an estimate and
each line is its confidence interval.
[`modelsummary::modelplot()`](https://modelsummary.com/man/modelplot.html)
draws it from a fitted model.

The simulated data are 600 House candidates. We regress the candidate’s
vote share on incumbency, whether the candidate has held elective office
before, spending, the district’s unemployment rate and its share of
college graduates (in tens of percentage points).

``` r

set.seed(101)
n <- 600
house <- data.frame(
  incumbent = rbinom(n, 1, 0.5),
  prior_office = rbinom(n, 1, 0.3),
  spending = rexp(n, 1 / 1.5),
  unemployment = rnorm(n, 5, 1.5),
  college = rnorm(n, 3, 0.8)
)
house$vote_share <- with(house,
  47 + 4 * incumbent + 2.5 * prior_office + 1.2 * spending -
    0.8 * unemployment + 0.5 * college + rnorm(n, 0, 5))

m <- lm(vote_share ~ incumbent + prior_office + spending + unemployment +
          college, data = house)

# The names left of the = are the model's terms; the words on the right are
# what the figure shows. Terms left out of the map are dropped.
terms <- c(incumbent = "Incumbent",
           prior_office = "Has held elective office",
           spending = "Spending ($ millions)",
           unemployment = "Unemployment rate (points)",
           college = "College graduates (per 10 points)")

# modelplot() draws the first entry at the bottom, so rev() puts the first
# term on top. vcov = "HC3" gives robust standard errors (it needs the
# sandwich package); with a district or state column, vcov = ~state clusters.
modelsummary::modelplot(m, coef_map = rev(terms), vcov = "HC3") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey40") +
  labs(x = "Change in vote share (percentage points)", y = NULL) +
  theme_polsci()
```

![Coefficient plot with five dots and 95 percent confidence intervals.
Incumbency, prior office and spending have positive estimates;
unemployment is negative; college share is near
zero.](recipes_files/figure-html/coef-1.png)

The dots are least squares estimates, and the lines are 95 percent
confidence intervals (`modelplot()`’s default; change it with
`conf_level`). The dashed line marks zero, so a line that crosses it is
an estimate you cannot tell from no effect at that level. The intercept
is left out of the plot with `coef_map`. The intervals use HC3 robust
standard errors. With real data, candidates in the same district or
state are not independent, so cluster by it. The five coefficients are
in different units (a yes or no trait, a million dollars, a point of
unemployment, ten points of college share), so compare each one with
zero, not with the others. To compare sizes, put the variables on one
scale first, such as one standard deviation. In this simulation the true
effect of incumbency is 4 points, and the estimate should sit near it.

## 2. Interaction

Use it when the effect of one variable depends on another. A table of
coefficients makes the reader do the arithmetic.
[`marginaleffects::plot_slopes()`](https://rdrr.io/pkg/marginaleffects/man/plot_slopes.html)
does it for them.

The simulated data are 1,000 counties. Turnout rises with the number of
campaign contacts per voter, and more steeply where the last race was
close.

``` r

set.seed(102)
n <- 1000
county <- data.frame(contacts = runif(n, 0, 5), closeness = runif(n))
county$turnout <- with(county,
  45 + 1 * contacts + 5 * closeness + 2.5 * contacts * closeness +
    rnorm(n, 0, 4))

m <- lm(turnout ~ contacts * closeness, data = county)
```

``` r

marginaleffects::plot_slopes(m, variables = "contacts",
                             condition = "closeness") +
  labs(x = "Closeness of the last race (0 = a landslide, 1 = a tie)",
       y = "Slope of turnout on contacts\n(points per extra contact)") +
  theme_polsci()
```

![A rising line with a gray confidence band. The slope of turnout on
campaign contacts grows from about 1.1 where the last race was a
landslide to about 3.4 where it was a
tie.](recipes_files/figure-html/interaction-plot-1.png)

The line is the slope of `contacts` (the change in turnout for one more
contact per voter), drawn at each value of `closeness`. The band is a 95
percent confidence interval for that slope. It is not a plot of turnout
itself. In this simulation the true slope is 1 where the race was a
landslide and 3.5 where it was a tie, and the line should rise from the
first to the second. If the band includes zero at some values of
`closeness`, the data cannot tell the slope from no effect there.

## 3. Event study

Use it for a before-and-after design with a comparison group, to see the
effect over time and to check that the groups moved together before the
change.

The simulated data are 50 states over the 11 elections from 2000 to
2020. In 2012 half of the states adopt a voter registration reform and
the other half never do. We measure time in election cycles from the
reform (0 is 2012, -1 is 2010).

``` r

set.seed(103)
panel <- expand.grid(state = 1:50, year = seq(2000, 2020, by = 2))
panel$treated <- as.integer(panel$state <= 25)
panel$time_to_treatment <- (panel$year - 2012) / 2

state_effect <- rnorm(50, 55, 6)
year_effect <- rnorm(11, 0, 2)
panel$turnout <- state_effect[panel$state] +
  year_effect[match(panel$year, seq(2000, 2020, by = 2))] +
  panel$treated * (panel$time_to_treatment >= 0) *
    (2 + 0.5 * panel$time_to_treatment) +
  rnorm(nrow(panel), 0, 1)

es <- fixest::feols(
  turnout ~ i(time_to_treatment, treated, ref = -1) | state + year,
  data = panel, cluster = ~state)
```

``` r

ggfixest::ggiplot(es) +
  labs(x = "Election cycles since the reform", y = "Change in turnout (points)",
       title = NULL) +
  theme_polsci()
```

![Event study. Estimates before the reform range from 0.4 to 1.0, and
the interval misses zero in 1 of the 5 cycles; the reference cycle is at
zero; estimates after the reform rise from about 2.3 to about 5.0
points, with 95 percent confidence
intervals.](recipes_files/figure-html/event-plot-1.png)

Each dot is the difference in turnout between treated and never-treated
states in that cycle, compared with the same difference in the last
cycle before the reform (-1, the reference period: its dot sits at zero
by construction, and the dashed vertical line marks it). The lines are
95 percent confidence intervals, with standard errors clustered by
state. They are pointwise: each covers its own cycle, not the whole
path. Dots before 0 near zero fit the claim that the two groups were
moving together before the reform, but they do not prove it. The test
below puts the five pre-period dots together.

``` r

pre <- grep("::-", names(coef(es)), value = TRUE)
pre_test <- fixest::wald(es, keep = "::-", print = FALSE)
pre_ci <- confint(es)[pre, ]
post <- grep("::[0-9]", names(coef(es)), value = TRUE)
```

The simulation has no pre-trend, so the dots before 0 differ from zero
only by chance. In this draw the reference cycle happened to be low for
the treated states, so every pre-period dot sits a little above zero
(0.35 to 1.05), and 1 of the 5 intervals misses zero. A joint test of
the pre-period dots,
[`fixest::wald()`](https://lrberge.github.io/fixest/reference/wald.html)
with `keep = "::-"`, gives p = 0.07. With real data, a pattern like this
calls for a closer look. After the reform the dots run from 2.3 to 5.0;
the simulated effect is 2 points at 0 and grows by half a point each
cycle.

Do not read a passing pre-trend test as proof of parallel trends. The
test often has low power, so a real trend can pass it. Choosing to go
ahead only when the test passes can also bias the estimates after the
reform (Roth 2022, *American Economic Review: Insights*). Better: report
how the estimates change if trends differ by a stated amount, with the
HonestDiD package (Rambachan and Roth 2023, *Review of Economic
Studies*). To make a claim about the whole path, such as “all pre-period
effects are zero”, use a simultaneous (sup-t) band, which is wider than
the pointwise intervals drawn here.

This design has one treatment date for all treated units. When units are
treated at different times, a plain two-way fixed effects event study
can give wrong answers, because already-treated units serve as
comparisons for later ones. Use an estimator built for staggered timing
in that case, such as Callaway and Sant’Anna (2021, *Journal of
Econometrics*; the did package) or Sun and Abraham (2021, *Journal of
Econometrics*;
[`fixest::sunab()`](https://lrberge.github.io/fixest/reference/sunab.html)).

## 4. Regression discontinuity

Use it when a rule gives treatment to units just above a cutoff. The
familiar example is a close election: a party that barely wins is much
like one that barely loses, so a jump in the outcome at the cutoff is
the effect of winning.

The simulated data are 1,500 elections. The running variable is the
Democratic margin of victory in percentage points (zero is a tie), and
the outcome is the party’s vote share in the next election. The
simulated jump at the cutoff is 5 points.

[`rdrobust::rdrobust()`](https://rdrr.io/pkg/rdrobust/man/rdrobust.html)
picks a bandwidth around the cutoff and fits a straight line on each
side within it (a local linear fit), giving more weight to elections
closer to the cutoff. Estimate first, then plot the same fit:

``` r

set.seed(104)
n <- 1500
rd <- data.frame(margin = runif(n, -30, 30))
rd$next_share <- 47 + 0.2 * rd$margin + 5 * (rd$margin > 0) +
  rnorm(n, 0, 4)

est <- rdrobust::rdrobust(rd$next_share, rd$margin, c = 0)
h <- est$bws["h", 1]
# The conventional estimate with the robust bias-corrected interval, as
# summary(est) prints them
cat(sprintf(paste0("Bandwidth %.1f points\n",
                   "Estimate (local linear, conventional): %.1f\n",
                   "Robust bias-corrected 95%% CI: [%.1f, %.1f]\n"),
            h, est$coef["Conventional", 1],
            est$ci["Robust", 1], est$ci["Robust", 2]))
#> Bandwidth 8.4 points
#> Estimate (local linear, conventional): 5.8
#> Robust bias-corrected 95% CI: [4.2, 7.4]
```

``` r

# Plot the elections within the bandwidth, with the fit rdrobust() uses:
# p = 1 (a line), the same bandwidth and its triangular kernel.
# hide = TRUE: rdplot() returns its bins and fit without drawing its own plot.
near <- abs(rd$margin) <= h
bins <- rdrobust::rdplot(rd$next_share[near], rd$margin[near], c = 0,
                         p = 1, h = h, kernel = "triangular", ci = 95,
                         hide = TRUE)

means <- bins$vars_bins
fit <- bins$vars_poly
# The left fit comes first and the right fit starts again at the cutoff, so
# a step back or a repeat of x starts a new line
fit$side <- cumsum(c(0, diff(fit$rdplot_x) <= 0))

ggplot() +
  geom_pointrange(data = means, aes(rdplot_mean_x, rdplot_mean_y,
                                    ymin = rdplot_ci_l, ymax = rdplot_ci_r),
                  color = "grey50", size = 0.2) +
  geom_line(data = fit, aes(rdplot_x, rdplot_y, group = side), linewidth = 0.9) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey40") +
  labs(x = "Democratic margin of victory (percentage points)",
       y = "Democratic vote share in the next election") +
  theme_polsci()
```

![Binned means of next-election vote share, with 95 percent intervals,
against the Democratic margin of victory within 8.4 points of zero, with
a straight fitted line on each side. The fit jumps up by about 5.8
points at zero.](recipes_files/figure-html/rd-plot-1.png)

The dots are binned means with 95 percent intervals: `rdplot()` splits
the margin into bins and averages the outcome within each. The lines are
the local linear fit, so the jump at zero in the figure is the
conventional estimate printed above. Avoid a high-order polynomial over
the whole range, which is `rdplot()`’s default (order 4): it is a
different model from the estimate and can show jumps that are not there
(Gelman and Imbens 2019, *Journal of Business & Economic Statistics*).

Report the conventional estimate with the robust bias-corrected
confidence interval, as `summary(est)` does. The interval is not
centered on the estimate, because it corrects for the bias of the
MSE-optimal bandwidth (Calonico, Cattaneo and Titiunik 2014,
*Econometrica*). In this simulation the true jump is 5. A real analysis
would also test for sorting at the cutoff, for example with a density
test of the margin (`rddensity::rddensity()`), and show that the result
holds for other bandwidths. Lee (2008, *Journal of Econometrics*) is the
source of the close-election design, and Caughey and Sekhon (2011,
*Political Analysis*) show why sorting needs a check in close House
races.

## 5. Conjoint

Use it for a survey experiment in which respondents choose between
profiles whose features are randomized, such as two candidates. The
figure shows how much each feature changes the chance that a profile is
chosen.

The simulated data are 1,000 respondents, who each choose between two
candidates in four tasks. The first task is shown a second time, which
lets `projoint` estimate how often a respondent’s answer is just noise.
Each candidate has a party, an office held and a position on
immigration.

``` r

set.seed(105)
n_id <- 1000
levs <- list(
  Party = c("Democrat", "Republican"),
  Office = c("None", "State legislator", "Governor"),
  Immigration = c("Keep current rules", "Stricter limits", "More open"))
effects <- list(Party = c(0, 0.5), Office = c(0, 0.5, 1),
                Immigration = c(0, 0.4, -0.4))

profiles <- expand.grid(id = 1:n_id, task = 1:4, profile = 1:2)
profiles <- profiles[order(profiles$id, profiles$task, profiles$profile), ]
utility <- 0
for (a in names(levs)) {
  pick <- sample(seq_along(levs[[a]]), nrow(profiles), replace = TRUE)
  profiles[[a]] <- factor(levs[[a]][pick], levels = levs[[a]])
  utility <- utility + effects[[a]][pick]
}

# The left profile wins when its utility plus a logistic shock is higher
shock <- rlogis(nrow(profiles) / 2) - rlogis(nrow(profiles) / 2)
left <- seq(1, nrow(profiles), by = 2)
gap <- utility[left] - utility[left + 1] + shock
choose_left <- as.integer(gap > 0)

# Each answer is flipped with probability 0.2 (noise), so the repeated answer
# differs from the first one about a third of the time
answer <- function(true_left) {
  flip <- rbinom(length(true_left), 1, 0.2)
  ifelse(flip == 1, 1 - true_left, true_left)
}
first <- answer(choose_left)
again <- answer(choose_left)

profiles$selected <- as.vector(rbind(first, 1 - first))
# Only the profiles of the first task have a repeated answer
profiles$selected_repeated <- ifelse(profiles$task == 1,
                                     as.vector(rbind(again, 1 - again)), NA)

pj <- projoint::make_projoint_data(
  profiles, .attribute_vars = names(levs), .id_var = "id",
  .task_var = "task", .profile_var = "profile",
  .selected_var = "selected", .selected_repeated_var = "selected_repeated")

mm <- projoint::projoint(pj, .structure = "profile_level", .estimand = "mm")

plot(mm, .estimates = "both") +
  scale_color_manual(values = c(corrected = "black", uncorrected = "gray60")) +
  theme_polsci()
```

![Dot plot of marginal means for party, office and immigration position,
in black for corrected and gray for uncorrected estimates, around a
dashed line at 0.5. Corrected estimates are farther from
0.5.](recipes_files/figure-html/conjoint-1.png)

The dots are marginal means: the share of times a profile with each
level is chosen. By default (`.remove_ties = TRUE`), `projoint` uses
only the tasks in which exactly one of the two profiles has that level.
A value of 0.5 means that the level does not change the choice.
`projoint` draws two sets of estimates. The uncorrected ones treat every
answer as the respondent’s true choice. The corrected ones adjust for
answers that are noise, using the repeated task. A respondent who
answers the same question differently the second time shows that the
answers are not perfectly reliable, and ignoring that pulls the
uncorrected estimates toward 0.5. The correction needs the repeated
task, so build it into the survey. In this simulation 20 percent of
answers are flipped, and the corrected estimates should sit farther from
0.5. The standard errors are `projoint`’s defaults: clustered by
respondent.

In a real survey, repeat one earlier task with the two profiles in
swapped positions, which is `projoint`’s design, and record the repeated
choice for each profile, as `selected_repeated` does here. (The
simulated repeat keeps the original positions, so it needs no swap.) For
survey exports,
[`projoint::reshape_projoint()`](https://yhoriuchi.github.io/projoint/reference/reshape_projoint.html)
handles the swap with `.flipped = TRUE`, its default.

Marginal means describe each level on its own. The other common
estimand, the AMCE (`.estimand = "amce"`), is the difference from a
baseline level, so its size depends on the baseline you pick. To compare
subgroups, compare marginal means, not AMCEs (Leeper, Hobolt and Tilley
2020, *Political Analysis*). Both rest on the design: levels assigned at
random and independently (or the restrictions taken into account), no
carryover from one task to the next, and no effect of a profile’s
position. Both also depend on how often each level was shown. Last, a
plot like this holds many intervals: for a level with no effect, the
interval misses 0.5 about 1 time in 20 by chance alone. Adjust for
multiple comparisons (Bonferroni or Benjamini-Hochberg), or test each
feature as a whole.

## 6. Covariate balance

Use it when you compare treated and untreated units that were not
randomly assigned. The figure shows whether weighting made the two
groups alike on the variables that you measured.

The simulated data are 1,000 voters. Some received a canvasser visit,
and the visits went more often to older, more educated, more partisan
voters. We estimate each voter’s chance of a visit with a logistic
regression (the propensity score) and weight by its inverse, so the
weighted groups resemble each other.

``` r

set.seed(106)
n <- 1000
voters <- data.frame(
  age = round(rnorm(n, 50, 15)),
  college = rbinom(n, 1, 0.4),
  strong_partisan = rbinom(n, 1, 0.5),
  voted_before = rbinom(n, 1, 0.6)
)
visit_logit <- with(voters,
  -2.2 + 0.03 * age + 0.6 * college + 0.7 * strong_partisan +
    0.5 * voted_before)
voters$visited <- rbinom(n, 1, plogis(visit_logit))

ps_model <- glm(visited ~ age + college + strong_partisan + voted_before,
                family = binomial, data = voters)
ps <- fitted(ps_model)

# Weights for the average treatment effect: 1 / p for visited voters and
# 1 / (1 - p) for the others
voters$w <- ifelse(voters$visited == 1, 1 / ps, 1 / (1 - ps))
```

``` r

# With two statistics, love.plot() joins two plots and returns a grob, so the
# theme goes in through `themes`, not with +
th <- theme_polsci() +
  theme(legend.position = "none", plot.margin = margin(5, 5, 5, 15))

cobalt::love.plot(
  visited ~ age + college + strong_partisan + voted_before,
  data = voters, weights = voters$w, estimand = "ATE",
  stats = c("mean.diffs", "variance.ratios"),
  binary = "std", abs = TRUE, thresholds = c(m = 0.1, v = 2),
  var.names = c(age = "Age", college = "College degree",
                strong_partisan = "Strong partisan",
                voted_before = "Voted last time"),
  sample.names = c("Unweighted", "Weighted"), colors = c("grey60", "black"),
  title = NULL, position = "bottom",
  themes = list(mean.diffs = th, variance.ratios = th))
```

![Love plot in two panels for four voter characteristics. Left: absolute
standardized mean differences; unweighted differences range from about
0.24 to 0.41, and weighted ones are at most 0.01, left of the 0.1 line.
Right: the variance ratio for age, 1.07 before weighting and 1.11 after,
well below the line at 2.](recipes_files/figure-html/balance-plot-1.png)

Each dot is a standardized mean difference: the gap between the visited
and unvisited voters on one variable, divided by its standard deviation,
so variables on different scales can be compared. The dashed line at 0.1
is a common rule of thumb for a gap small enough to ignore. Before
weighting, the gaps are larger; after weighting the dots should fall
left of the line. Equal means do not make equal distributions, so the
right panel shows the variance ratio for age (binary variables have
none): near 1 is good, and the line at 2 is a common rule of thumb.

Also check the weights themselves: the largest weights, the overlap of
the propensity scores in the two groups, and the effective sample size
(here about 524 visited and 370 unvisited voters, from 569 and 431). The
standard error of the weighted estimate should account for the estimated
propensity score, for example by bootstrapping the score model and the
weighting together. Balance on the measured variables says nothing about
the unmeasured ones, which is where selection into treatment can still
bias a comparison.

## 7. Specification curve

Use it to show how much an estimate depends on the choices behind it.
Instead of reporting one model, fit every specification you could defend
and show every estimate.

The simulated data are 800 voters. We estimate the effect of a campaign
contact on turnout (the true effect in the simulation is 3 points) under
every combination of three controls (age, college and income, each in or
out) and three samples: everyone, voters under 65 and voters outside the
top income decile.

``` r

set.seed(107)
n <- 800
sv <- data.frame(age = round(rnorm(n, 48, 16)), college = rbinom(n, 1, 0.4),
                 income = rlnorm(n, 4, 0.5))
sv$contacted <- rbinom(n, 1, plogis(-1 + 0.02 * (sv$age - 48) +
                                      0.5 * sv$college))
sv$turnout <- 40 + 3 * sv$contacted + 0.15 * sv$age + 6 * sv$college +
  0.02 * sv$income + rnorm(n, 0, 12)

controls <- c("age", "college", "income")
samples <- list("Everyone" = rep(TRUE, n),
                "Under 65" = sv$age < 65,
                "Not top income decile" = sv$income < quantile(sv$income, 0.9))

# Robust (HC3) standard errors if the sandwich package is installed;
# otherwise the usual ones
robust <- requireNamespace("sandwich", quietly = TRUE)

specs <- list()
for (s in names(samples)) {
  for (k in 0:3) {
    for (cs in if (k == 0) list(character(0)) else combn(controls, k, simplify = FALSE)) {
      f <- reformulate(c("contacted", cs), response = "turnout")
      fit <- lm(f, data = sv[samples[[s]], ])
      V <- if (robust) sandwich::vcovHC(fit, type = "HC3") else vcov(fit)
      se <- sqrt(V["contacted", "contacted"])
      t95 <- qt(0.975, df.residual(fit))
      b <- coef(fit)[["contacted"]]
      specs[[length(specs) + 1]] <- data.frame(
        sample = s, age = "age" %in% cs, college = "college" %in% cs,
        income = "income" %in% cs,
        estimate = b, lower = b - t95 * se, upper = b + t95 * se)
    }
  }
}
specs <- do.call(rbind, specs)
specs <- specs[order(specs$estimate), ]
specs$rank <- seq_len(nrow(specs))
# The choice that matters most here: does the model control for both
# age and college?
specs$both <- ifelse(specs$age & specs$college, "Controls for age and college",
                     "Leaves out age or college")

# One row per choice that a model makes, for the lower panel
used <- data.frame(
  "Control: age" = specs$age, "Control: college" = specs$college,
  "Control: income" = specs$income,
  "Sample: everyone" = specs$sample == "Everyone",
  "Sample: under 65" = specs$sample == "Under 65",
  "Sample: not top income decile" = specs$sample == "Not top income decile",
  check.names = FALSE)
choices <- data.frame(
  rank = rep(specs$rank, ncol(used)),
  both = rep(specs$both, ncol(used)),
  choice = factor(rep(names(used), each = nrow(specs)),
                  levels = rev(names(used))))[unlist(used), ]
```

``` r

both_scales <- list(
  scale_color_manual(values = c("black", "grey55"), name = NULL),
  scale_shape_manual(values = c(16, 1), name = NULL),
  scale_x_continuous(limits = c(0.5, nrow(specs) + 0.5), expand = c(0, 0)))

curve <- ggplot(specs, aes(rank, estimate, color = both, shape = both)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey40") +
  geom_pointrange(aes(ymin = lower, ymax = upper), size = 0.3) +
  both_scales +
  labs(x = NULL, y = "Effect of contact on\nturnout (points)") +
  theme_polsci() +
  theme(axis.text.x = element_blank(), legend.position = "top")

panel <- ggplot(choices, aes(rank, choice, color = both, shape = both)) +
  geom_point(size = 1.8) +
  both_scales +
  labs(x = "Specification, ordered from the smallest estimate to the largest",
       y = NULL) +
  theme_polsci() +
  theme(legend.position = "none")

# patchwork stacks the two panels and lines up their x axes
patchwork::wrap_plots(curve, panel, ncol = 1, heights = c(2, 1.2))
```

![Specification curve in two panels. Top: 24 estimates of the effect of
contact on turnout, ranked from 3.2 to 5.1 points, each with a 95
percent confidence interval; 24 of the 24 intervals lie above zero.
Black filled points control for age and college and average 3.5; gray
open points leave out one or both and average 4.4. Bottom: below each
estimate, dots mark the controls and the sample that the model
uses.](recipes_files/figure-html/speccurve-plot-1.png)

Top: each of the 24 points is the estimate from one model, with its 95
percent confidence interval (HC3 robust standard errors). The points are
ordered by size. Bottom: the dots in each column show the choices behind
the estimate above them: which controls the model includes and which
voters it uses. Black filled points control for both age and college;
gray open points leave out one or both.

Read the two panels together. Here the models without age or without
college overstate the effect, because both raise the chance of contact
and turnout: the models without age average 4.54 points and those
without college 4.55, against 3.50 for the models with both. Only the
models with both come close to the true 3 points.

The curve is descriptive, not a test. The models share the same data and
differ in a few choices, so their estimates are highly dependent: many
intervals above zero are not many separate pieces of evidence. Each
interval is pointwise, so together they are not a joint test across
specifications; Simonsohn, Simmons and Nelson (2020, *Nature Human
Behaviour*) give a permutation test for that. The curve covers only the
choices that the author lists, and it does not make a biased
specification reasonable.

## 8. Seat chart

Use
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
to draw one dot for each seat of a parliament. The [seat charts
guide](https://maljahmi.github.io/ggpolsci/articles/seat-charts.md)
covers the options.

``` r

uk <- subset(elections_example, country == "GBR" & seats > 0)
uk$party <- party_factor(uk$party, country = "GBR")
#> party_factor(): 3 parties not found: Independent, TUV, Speaker. Check the spelling; ?party_table says which parties are included.
#> ℹ This message is shown once per session.
#> 4 parties (All, DUP, Reform, SF) have family-level left-right scores, not expert scores; their order may not be meaningful.

ggplot(uk, aes(seats = seats, fill = party)) +
  geom_parliament(majority = TRUE) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_void() +
  theme(legend.position = "bottom")
#> scale_fill_party(): 1 party not found: TUV. Check the spelling;
#> ?party_table says which parties are included.
```

![Seat chart of the House of Commons after the 2024 election, from left
to right. Labour holds most seats, Conservatives are on the right, and
independents and others are
gray.](recipes_files/figure-html/seats-1.png)

The two messages come from
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
and the scale, and both list the same three entries: Independent,
Speaker and TUV. They are not in the party table, so their seats are
gray.
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
seats the parties from left to right by their ParlGov scores, and
unscored ones come last, at the right edge. `check = FALSE` turns off
the readability message, since so many small parties always have colors
that look alike. That hides the message, not the problem. The dashed
line marks where a majority is reached, with the seat count in the
label.

## 9. Election results

Use bars of vote share when you want to compare parties in one election.
[`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
swaps the short names for the English names.

``` r

de <- subset(elections_example, country == "DEU" & seats > 0)
de$party <- reorder(de$party, de$vote_share)

ggplot(de, aes(vote_share, party, fill = party)) +
  geom_col(show.legend = FALSE) +
  scale_fill_party(country = "DEU", check = FALSE) +
  scale_y_discrete(labels = label_party("english", country = "DEU")) +
  labs(x = "Share of second votes (percent)", y = NULL,
       title = "Germany, federal election 2025") +
  theme_polsci()
```

![Horizontal bar chart of vote shares in Germany in 2025, each bar in
its party's color, from the CDU and the AfD down to the
SSW.](recipes_files/figure-html/results-1.png)

Here the scale looks for the parties in Germany only, so a short name
that two countries share cannot be mixed up. The shares are second
votes, the votes for party lists. The chart keeps the parties of
`elections_example` that won seats, so the bars do not add up to 100
percent. The readability check is off with `check = FALSE` because the
bars are labeled with party names, so color is not the only cue. With
the check on, the scale says that the Greens and the SPD look alike for
readers with deuteranopia; leave it on in your own work and read what it
says.

## 10. Cross-national family chart

Use party families to compare countries, since party colors only mean
something within one country. Each party is put in one of ParlGov’s
families, and each family has one color.

``` r

e <- subset(elections_example, seats > 0)
e$family <- party_lookup(e$partyfacts_id)$family

fam <- aggregate(seats ~ country + family, data = e, FUN = sum)
unmatched <- aggregate(seats ~ country, data = subset(e, is.na(family)),
                       FUN = sum)
unmatched$family <- NA_character_
fam <- rbind(fam, unmatched[names(fam)])
fam$share <- 100 * fam$seats / ave(fam$seats, fam$country, FUN = sum)
fam$family <- factor(fam$family, levels = party_family_colors$family)
# Axis labels in the table's order, top to bottom, with the uncovered seats last
fam$label <- ifelse(is.na(fam$family), "Not in the table",
                    as.character(fam$family))
fam$label <- factor(fam$label,
                    levels = rev(c(party_family_colors$family, "Not in the table")))

ggplot(fam, aes(share, label, fill = family)) +
  geom_col(show.legend = FALSE) +
  scale_fill_family() +
  scale_y_discrete(drop = TRUE) +
  facet_wrap(~ country,
             labeller = as_labeller(c(DEU = "Germany", GBR = "United Kingdom"))) +
  labs(x = "Share of seats (percent)", y = NULL) +
  theme_polsci()
```

![Bar charts of seat shares by party family, one panel for Germany and
one for the United Kingdom, with families on the vertical axis. Social
democracy has most UK seats; German seats are split among Christian
democracy, right-wing, social democracy, green and left
families.](recipes_files/figure-html/families-1.png)

The bars are shares of seats, one panel per country. Every bar starts at
zero, so each family can be compared across the two countries. A stacked
bar would show the same numbers, but only its first piece sits on a
common baseline, so the middle pieces are hard to compare. The family
names label the bars, so color is not the only cue. The gray bar holds
the seats that the party table does not cover: independents, the Speaker
and the TUV. Seat shares also reflect the electoral system: under first
past the post, Labour won 63 percent of UK seats with 34 percent of the
vote. To compare support, chart vote shares. Families put parties of
different countries together that differ in many ways, and each party
keeps one family for all years, so the chart is a rough guide. The
[party families
guide](https://maljahmi.github.io/ggpolsci/articles/party-families.md)
explains the scheme.

## What this page ran on

| Package         | Version |
|:----------------|:--------|
| ggpolsci        | 1.4.0   |
| ggplot2         | 4.0.5   |
| modelsummary    | 2.6.0   |
| marginaleffects | 1.0.0   |
| fixest          | 0.14.2  |
| ggfixest        | 0.4.0   |
| rdrobust        | 4.1.2   |
| projoint        | 1.1.4   |
| cobalt          | 5.1.0   |
| sandwich        | 3.1.3   |
| patchwork       | 1.3.2   |

R version 4.6.2.
