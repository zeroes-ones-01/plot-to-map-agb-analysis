# Claims and Limitations Register

**Project:** Plot-Level Above-Ground Biomass Estimation and Spatial Validation of Ecological-Zone Assignments in the Western Ghats, India

## 1. Supported claims

| Claim | Evidence | Reporting boundary |
|---|---|---|
| The saved biomass baseline is computationally reproducible | Diagnostic reproduction of mean, median, SD and empirical central 95% Monte Carlo simulation interval, defined by the 2.5th and 97.5th percentiles of 1,000 simulations, to within 1e-8 | Does not establish independent model accuracy |
| Seventeen selected trees exceed the height model's reference DBH maximum | Tree-level diagnostic | Report the 11 affected plots as well |
| Height-model sensitivity is limited at the project-wide mean level under tested scenarios | All-plot mean AGB changes of approximately plus/minus 0.59%; combined biomass across the 11 affected plots changes from 5,212.2575 Mg at baseline to 5,060.4021 Mg and 5,363.3785 Mg under the minus-two-RSE and plus-two-RSE scenarios | Scenario-specific; report affected-subset and project-wide responses separately; not a complete uncertainty budget |
| Extrapolated trees have a disproportionate share of inventory basal area relative to tree count | 17 trees; 0.0613% of retained trees and 2.9237% of total basal area | Basal-area contribution must not be interpreted as an equivalent AGB contribution |
| All 96 saved classifications reproduce exactly | Three-field reconciliation | Not independent ecological validation |
| Geographic and projected local classifications agree | Local projected EPSG:32643 test | Same source inputs and classification framework |
| Assignments are stable under tested perturbations up to 100 m | 1,536 unchanged tests at each radius | Not a measurement of actual coordinate accuracy |
| At 250 m, three of 1,536 tests change | Perturbation analysis; BSP5 only | Exploratory displacement scenario |

## 2. Unresolved claims

The following claims should not be made without additional independent evidence:

- The biomass estimates have been independently validated against field reference measurements.
- The ecological-zone classifications are independently accurate.
- Plot coordinates have a known positional accuracy.
- The exact original publisher and release of both spatial layers are verified.
- `SamplePlots.csv` is the matching reference dataset for the 96 selected tree plots.
- All global polygons in the source ecological-zone layer are valid.

## 3. Required limitations

### Biomass estimation

- The height model extrapolates beyond its reference DBH range for 17 selected trees.
- Sensitivity tests quantify selected scenarios, not all sources of model or measurement uncertainty.
- The sensitivity diagnostic uses the internal BIOMASS function `BIOMASS:::predictHeight`, which is package-version dependent.
- Baseline reproduction is not independent validation.

#### Height-model extrapolation: structural contribution

Seventeen retained trees exceed the maximum DBH represented in the reference height model. They constitute 0.0613% of the 27,712 retained trees but account for 58.76 m², or 2.9237%, of total inventory basal area (2,009.85 m²). Tree-count proportion alone therefore understates their structural contribution. This basal-area proportion must not be presented as their proportion of above-ground biomass.

The sensitivity analysis evaluates model-based uncertainty associated with height extrapolation. It does not independently validate the affected trees' heights or biomass estimates.

### Spatial classification
- The classification reproduces the available tutorial procedure and source inputs.
- The global ecological-zone layer contains geometries identified as invalid under GEOS validity testing.
- The locally relevant components tested were valid.
- Geographic and projected agreement does not provide independent ecological ground truth.

### Coordinates
- The source coordinate acquisition method and positional accuracy are unknown.
- Perturbation radii are hypothetical scenarios, not measured coordinate error.
- Boundary distance describes proximity to a classification boundary, not probability of misclassification.

### Provenance
- The spatial metadata provides processing histories but not complete original-source attribution.
- The original providers, exact source releases and applicable licences for `eco_zone.shp` and `world_region.shp` remain unresolved.
- The original providers, data custodians and applicable licences for `SampleTree.csv` and `SampleTreeXY.csv` have not been independently verified.
- The original provider and applicable licence for `SamplePlots.csv` have not been independently verified. Its relationship to the 96 tree-derived plots remains unverified.
- `NouraguesHD` is accessed through the BIOMASS package and is associated with underlying research by Réjou-Méchain et al. (2015). The dataset-specific original custodian and licence remain unresolved.
- The Unlicense applying to the Plot2Map upstream repository does not automatically establish the licensing status of third-party datasets.

## 4. Recommended terminology

Prefer:
- computational reproducibility
- classification reconciliation
- local spatial robustness
- coordinate-perturbation sensitivity
- boundary proximity
- source-data provenance limitation
- independent reference evidence not available

### Monte Carlo interval terminology

Use the following terminology and qualifications when describing the reported intervals:

- `empirical central 95% Monte Carlo simulation interval (2.5th-97.5th percentiles of 1,000 simulations)`
- `simulation-based interval, not a formal frequentist confidence interval or Bayesian credible interval`
- `does not encompass all sources of uncertainty, including fitted height-model parameters and reference-sample uncertainty`
- overlap between empirical central 95% Monte Carlo simulation intervals is descriptive and does not establish statistical equivalence

### Terms to avoid unless independently substantiated

Avoid unsupported use of:
- independently validated biomass estimates
- ground-truth-confirmed ecological zones
- verified coordinate accuracy
- fully authoritative source boundaries

## 5. Suggested project-level statement

The analyses demonstrate computational reproducibility of the plot-level biomass baseline and the 96 ecological-zone assignments, together with local spatial robustness under the specified projected-coordinate and coordinate-perturbation tests. These findings establish internal consistency within the available workflow and data. They do not constitute independent validation against field-measured biomass or field-verified ecological-zone reference data. The original provenance and positional accuracy of some source datasets also remain incompletely documented.

## 6. Review rule

Any future project text that makes a stronger claim than those listed as supported must identify the additional independent evidence that justifies it.

## Final clarification: units, aggregation and interval-comparison scope

The combined biomass values for the 11 affected one-hectare plots are sums of plot-level mean AGB estimates. Their unit is Mg, not Mg/ha. They describe the 11 sampled plots and must not be interpreted as a regional or landscape-wide biomass estimate. The approximate combined Monte Carlo standard deviation assumes independence between plot-level simulation uncertainties and is not a formal joint uncertainty analysis.

Interval overlap was assessed for the 11 affected plots, comparing each plot's baseline empirical central 95% Monte Carlo simulation interval with its corresponding interval under each of the four imposed sensitivity scenarios. All 44 plot-by-scenario comparisons showed overlapping intervals. This descriptive result does not demonstrate statistical equivalence or establish that the sensitivity effects are ecologically unimportant.

The empirical central 95% Monte Carlo simulation interval is bounded by the 2.5th and 97.5th percentiles of 1,000 simulations. It represents only the uncertainty captured by the implemented simulation. It is not a Bayesian credible interval or a formal frequentist confidence interval.
