# Phase 3–4 Technical Evidence Synthesis

**Project:** Plot-Level Above-Ground Biomass Estimation and Spatial Validation of Ecological-Zone Assignments in the Western Ghats, India  
**Evidence cut-off:** 17 December 2026  
**Reference environment:** R 4.3.1; sf 1.0.20

## 1. Executive summary

The completed diagnostics support the computational reproducibility of the project's saved biomass baseline and ecological-zone classifications. They also demonstrate local spatial robustness under specified coordinate perturbation tests.

They do not establish independent biomass validation, independent ecological ground-truth validation, known plot-coordinate accuracy or complete source-data provenance.

The current analytical baseline should therefore be retained. The principal remaining limitations concern independent reference evidence and source documentation rather than a demonstrated failure of the implementation.

## 2. Biomass estimation

### 2.1 Dataset and baseline

The selected dataset contains 27,712 trees with DBH >= 10 cm across 96 plots.

| Statistic | Result |
|---|---:|
| Trees | 27,712 |
| Plots | 96 |
| Minimum plot AGB | 3.367 Mg/ha |
| Median plot AGB | 265.218 Mg/ha |
| Mean plot AGB | 267.738 Mg/ha |
| Maximum plot AGB | 1,259.415 Mg/ha |

A separate diagnostic implementation reproduced the saved baseline mean, median, standard deviation and empirical central 95% Monte Carlo simulation interval, defined by the 2.5th and 97.5th percentiles of 1,000 simulations, to within 1e-8.

This supports computational reproducibility of the saved baseline. It does not independently validate the allometric model, wood-density assignments, height predictions or field measurements.

### 2.2 Height-model sensitivity

The workflow uses the BIOMASS package and the NouraguesHD Weibull height-diameter model with `useWeight = TRUE`.

The reference model maximum DBH is 159.2 cm. Seventeen of 27,712 trees exceed this value and occur in 11 plots.

Sensitivity diagnostics used the model residual standard error of 4.307951 m and tested scenarios at plus or minus one and two residual standard errors.

Findings:

- The 85 plots without extrapolated trees remained unchanged across the tested scenarios.
- Across the 11 affected plots, combined biomass was 5,212.2575 Mg at baseline, 5,060.4021 Mg under the minus-two-RSE scenario and 5,363.3785 Mg under the plus-two-RSE scenario. These represent changes of approximately -2.9% and +2.9%, respectively.
- Mean AGB across all 96 plots changed by approximately plus or minus 0.59%.
- Under the tested height-model sensitivity scenarios, no affected plot's change in mean AGB exceeded its baseline standard deviation.
- The empirical central 95% Monte Carlo simulation intervals overlapped in all 44 plot-by-scenario comparisons involving the 11 affected plots and the four imposed sensitivity scenarios. This is a descriptive observation; interval overlap does not establish statistical equivalence or demonstrate the absence of a meaningful difference.

These results indicate a limited but reportable sensitivity to height-model extrapolation. They do not establish that the height model is independently accurate.

The diagnostic implementation uses the internal function `BIOMASS:::predictHeight`, creating a dependency on package implementation and version. This should be disclosed in reproducibility documentation.

#### Structural contribution of height-model extrapolated trees

The 17 trees exceeding the reference height-model DBH range represent 0.0613% of the 27,712 retained trees but contribute 58.76 m² of the 2,009.85 m² total basal area (2.9237%). Their small share of tree count therefore understates their structural contribution to the inventory. This basal-area proportion must not be interpreted as an equivalent share of above-ground biomass.

The associated sensitivity analysis evaluates the effect of alternative height-model error assumptions on the existing biomass estimates. It provides computational sensitivity evidence, not independent biomass validation.

## 3. Ecological-zone classification

### 3.1 Reproducibility

The saved classification contains 96 unique plot identifiers. The original spatial function was reproduced in memory.

All three output fields agreed exactly with the saved classifications:

| Field | Agreement |
|---|---:|
| ZONE | 96/96 |
| FAO.ecozone | 96/96 |
| GEZ | 96/96 |

The resulting distributions were:

- ZONE: Asia, 96 plots.
- FAO.ecozone: Tropical rainforest, 55; Tropical dry forest, 33; Tropical shrubland, 8.
- GEZ: Tropical, 96 plots.

The 288 field comparisons represent three attributes for the same 96 plots, not 288 independent spatial observations.

### 3.2 Geometry and local projected tests

The global ecological-zone layer contains invalid geometries under the GEOS validity test. The global Tropical rainforest feature is invalid, but its locally relevant component was valid in the local diagnostic.

The locally relevant components for tropical dry forest, tropical rainforest and tropical shrubland were valid. The relevant Southern Asia component was also valid.

The local geographic and projected classification tests agreed for all 96 plots. The projected test used EPSG:32643 and reproduced the saved FAO ecological-zone classifications.

These results support local reproducibility and robustness. They do not prove the validity of every geometry in the global source layer or independent ecological accuracy.

### 3.3 Boundary proximity

Unclipped local-boundary distances were used for reporting because clipping can artificially reduce distances for some plots.

| Percentile | Distance |
|---:|---:|
| Minimum | 214.62 m |
| 5th | 1,573.67 m |
| 10th | 2,316.04 m |
| 25th | 5,553.91 m |
| Median | 11,543.53 m |
| 75th | 31,082.57 m |
| 90th | 38,306.14 m |
| 95th | 42,511.67 m |
| Maximum | 47,397.79 m |

BSP5, classified as Tropical dry forest, was the closest plot to a relevant boundary at approximately 214.62 m.

### 3.4 Coordinate perturbation

Sixteen directions were tested at each of five displacement radii.

| Radius | Unchanged tests | Changed tests |
|---:|---:|---:|
| 10 m | 1,536/1,536 | 0 |
| 25 m | 1,536/1,536 | 0 |
| 50 m | 1,536/1,536 | 0 |
| 100 m | 1,536/1,536 | 0 |
| 250 m | 1,533/1,536 | 3 |

At 250 m, BSP5 was the only plot with changed assignments, in three directions. Preservation was 99.80469%.

The displacement radii are exploratory scenarios, not estimates of actual coordinate error. The results therefore describe robustness under hypothetical perturbations rather than positional confidence.

## 4. Source-data provenance

The spatial metadata documents processing histories but does not establish complete original-source attribution.

### Biomass model and reference data

The height-diameter model is supplied through the `NouraguesHD` dataset distributed with the BIOMASS package. The immediate software and dataset access pathway is therefore the BIOMASS package. The underlying research is associated with Réjou-Méchain et al. (2015). The dataset-specific original data custodian and applicable licence have not been independently established. The package source should not be treated as proof that every bundled dataset has the same licence as the package.

The Plot2Map upstream repository is distributed under the Unlicense. That repository-level licence does not automatically establish the licensing status or redistribution rights of third-party datasets bundled with or accessed through the tutorial.

### Ecological-zone layer

The metadata for `eco_zone.shp` records a 9 April 2020 ArcGIS workflow:
1. Merge `eco_zone` and `zz_eco25km_er`.
2. Produce `eco_zone1`.
3. Dissolve by `GEZ_TERM` to produce `eco_zone2`.

The terminology is consistent with the FAO Global Ecological Zone framework. The exact source release, publisher, input versions and licence remain unverified.

### World-region layer

The metadata for `world_region.shp` records:
1. An outward buffer of 0.25 decimal degrees.
2. Erasure of the original layer from the buffer.
3. Merge of the buffer remainder and original layer.
4. Dissolve by `SUBREGION`.

It must therefore be described as a derived layer, not an untouched administrative-boundary dataset. Its original publisher and exact source release remain unverified.

### Tree and coordinate data

The tutorial describes the tree data as originating from Indian research plots and joins tree records to coordinates by `id`.

The original providers, data custodians, acquisition documentation and applicable licences for `SampleTree.csv` and `SampleTreeXY.csv` have not been independently verified. The tutorial description provides context for the data but is not sufficient to establish complete original-source attribution.

The acquisition method and positional accuracy of the plot coordinates, and independent verification of the plot locations, remain unknown.

`SamplePlots.csv` is used separately in the tutorial's plot-level validation demonstration. Its original provider and applicable licence have not been independently verified. Its correspondence with the 96 tree-derived plots has not been established.

## 5. Interpretation

The evidence supports the following:

- The saved biomass baseline is computationally reproducible.
- Height-model extrapolation affects a small subset of the selected trees and plots.
- The saved ecological-zone classifications are reproducible from the available inputs and classification logic.
- Local assignments are stable under the tested geographic/projected and coordinate perturbation diagnostics.
- Source-data provenance and independent reference evidence remain incomplete.

The evidence does not support claims of independent field validation of biomass estimates, independent ecological ground-truth validation or known positional accuracy of plot coordinates.

## 6. Recommended methodological statement

Spatial validation is undertaken through reproducibility checks, comparison of geographic and projected spatial assignments, boundary-proximity analysis and coordinate-perturbation testing. These procedures assess the internal consistency and spatial robustness of the classifications; they do not constitute independent validation against field-verified ecological-zone reference data.

## 7. Overall conclusion

The current analytical baseline should be retained. The completed diagnostics do not justify changing production scripts, repairing geometries, rerunning classification or regenerating analytical outputs.

Further work should focus on accurate documentation of source lineage and on obtaining independent reference evidence only if it is necessary and feasible for the project's intended claims.

## Final clarification: sensitivity aggregation and interval scope

The combined biomass values for the 11 affected one-hectare plots represent the sum of their plot-level mean AGB estimates. They are expressed in Mg, rather than Mg/ha, and describe these sampled plots only. They are not a regional or landscape-wide biomass estimate. The approximate combined Monte Carlo standard deviation assumes independence between plot-level simulation uncertainties and is not a formal joint uncertainty analysis.

The interval-overlap comparison concerns the 11 affected plots only. For each of the four imposed sensitivity scenarios (minus one RSE, minus two RSE, plus one RSE and plus two RSE), the baseline empirical central 95% Monte Carlo simulation interval was compared with the corresponding scenario interval for each affected plot. The intervals overlapped in all 44 plot-by-scenario comparisons. This is descriptive evidence and does not establish statistical equivalence or the absence of ecologically meaningful effects.

The empirical central 95% Monte Carlo simulation intervals are defined by the 2.5th and 97.5th percentiles of the 1,000 simulated values. They describe uncertainty represented in the implemented simulation and do not encompass all sources of model, measurement, sampling or transferability uncertainty.
