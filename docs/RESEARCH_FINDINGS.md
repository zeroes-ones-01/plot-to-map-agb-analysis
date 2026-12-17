# Research Findings

## 1. Purpose and scope

This document presents the principal aggregate findings from the independent educational replication and extension of the EO College Plot-to-Map above-ground biomass (AGB) workflow.

The analysis uses 96 one-hectare forest plots in the Western Ghats, India, and 27,712 tree records meeting the diameter-at-breast-height (DBH) threshold of at least 10 cm.

The work examines plot-level AGB estimation, the transferability of a height–diameter model, ecological-zone classification consistency, and the sensitivity of plot-to-polygon classification to coordinate perturbation.

This document reports analytical findings. It does not redistribute the tutorial datasets, raw observations, intermediate files, or derived spatial data.

## 2. Above-ground biomass estimates

The prepared analytical dataset contained 27,712 qualifying trees across 96 plots. Plot-level AGB estimates had the following descriptive distribution:

| Statistic | AGB (Mg/ha) |
|---|---:|
| Minimum | 3.367 |
| Median | 265.218 |
| Mean | 267.738 |
| Maximum | 1,259.415 |

These statistics describe the distribution of the 96 plot-level estimates. They should not be interpreted as a landscape-wide biomass estimate or as an area-weighted estimate for the wider region.

The baseline reproduction independently matched the saved plot-level Monte Carlo summaries, including mean, median, standard deviation and interval limits, to within 1 × 10⁻⁸ under the reproduced implementation.

AGB estimation used the BIOMASS R package and a height–diameter model based on the weighted Weibull form of the NouraguesHD reference model. Monte Carlo simulation was used to propagate estimation uncertainty.

The reported central 95% intervals are empirical Monte Carlo simulation intervals, calculated from the 2.5th and 97.5th percentiles of 1,000 simulations. They are not Bayesian credible intervals or formal frequentist confidence intervals.

## 3. Height–diameter model transferability

### 3.1 Extrapolation beyond the reference diameter range

The NouraguesHD reference model had a maximum calibration DBH of 159.2 cm. The maximum DBH in the study dataset was 333.5888 cm.

Seventeen of the 27,712 qualifying trees (0.0613%) exceeded the reference model's maximum DBH. These trees occurred in 11 of the 96 plots.

Their combined basal area was 58.762719 m², equivalent to 2.9237% of the combined basal area of the 27,712 qualifying trees (2,009.853113 m²).

This is a basal-area proportion, not an estimate of their share of total AGB.

### 3.2 Height-model sensitivity analysis

A sensitivity analysis perturbed the expected heights of the 17 extrapolated trees by ±1 and ±2 residual standard errors (RSE) of the fitted height–diameter model. The original Monte Carlo residual-error component remained active.

The following values are sums of the plot-level mean AGB estimates for the 11 affected one-hectare plots:

| Scenario | Sum of plot-level mean AGB (Mg) | Change from baseline |
|---|---:|---:|
| −2 RSE | 5,060.402 | −2.9134% |
| −1 RSE | 5,136.432 | −1.4548% |
| Baseline | 5,212.258 | Reference |
| +1 RSE | 5,287.901 | +1.4513% |
| +2 RSE | 5,363.379 | +2.8993% |

These sums represent the 11 affected plots only. They are not regional totals, landscape-wide biomass estimates, or independent estimates of biomass stock.

Across all 96 plots, the unweighted mean of plot-level mean AGB estimates was:

| Scenario | Unweighted mean (Mg/ha) | Change from baseline |
|---|---:|---:|
| −2 RSE | 266.156 | −0.5908% |
| Baseline | 267.738 | Reference |
| +2 RSE | 269.312 | +0.5880% |

The all-plot values are descriptive unweighted averages. They are not design-weighted or area-weighted regional estimates.

All 11 affected plots had overlapping baseline empirical central 95% Monte Carlo simulation intervals with the corresponding intervals in each of the four sensitivity scenarios (44 pairwise comparisons). Interval overlap alone does not demonstrate equivalence, absence of bias, or absence of a practically meaningful effect.

### 3.3 Interpretation

The sensitivity results indicate that the extrapolated trees have a limited influence on the unweighted mean across all 96 plots, while the affected subset exhibits a larger aggregate response.

The small proportion of trees beyond the reference DBH range does not, by itself, establish that extrapolation is inconsequential. Their combined basal area and the observed sensitivity of affected plots warrant explicit reporting.

The analysis is a targeted sensitivity assessment of expected heights for trees outside the reference diameter range. It does not constitute an independent validation of the NouraguesHD model for those trees.

## 4. Ecological-zone classification

The polygon-derived FAO ecological-zone classification of the 96 plot locations comprised:

| Ecological zone | Number of plots |
|---|---:|
| Tropical rainforest | 55 |
| Tropical dry forest | 33 |
| Tropical shrubland | 8 |
| **Total** | **96** |

The inherited forest ecological-zone (FEZ) labels differed from the polygon-derived FEZ classification for 41 plots:

- 33 plots were associated with a Tropical dry forest discrepancy.
- 8 plots were associated with a Tropical shrubland discrepancy.
- 55 plots were classified as matching.

The Global Ecological Zones (GEZ) classification was Tropical for all 96 plots. The broader zone classification was Asia for all 96 plots.

The inherited FEZ labels and polygon-derived classifications should not be treated as independent ground truth. The comparison identifies inconsistencies between classification sources; it does not establish which source is ecologically correct at each plot.

Geographic-coordinate and projected-coordinate classification results agreed for all 96 plots.

## 5. Coordinate-perturbation robustness

A coordinate-perturbation assessment tested 16 directions at displacement distances of 10, 25, 50, 100 and 250 metres.

The results were:

| Perturbation distance | Tests | Unchanged classifications | Changed classifications |
|---|---:|---:|---:|
| 10 m | 1,536 | 1,536 | 0 |
| 25 m | 1,536 | 1,536 | 0 |
| 50 m | 1,536 | 1,536 | 0 |
| 100 m | 1,536 | 1,536 | 0 |
| 250 m | 1,536 | 1,533 | 3 |

All three changed classifications at 250 m occurred at plot BSP5. The nearest plot-to-boundary distance identified for BSP5 was 214.6219 m.

The results indicate that the tested classifications were unchanged under the tested perturbations up to 100 m. At 250 m, three directional tests for one plot produced a different classification.

This is a local robustness assessment under specified coordinate perturbations. It does not establish positional accuracy, boundary accuracy, ecological ground truth, or robustness to all possible spatial errors.

## 6. Data, methods and reproducibility

The analysis was undertaken as an independent educational replication and extension of the EO College Plot-to-Map course exercise.

The project uses the BIOMASS R package and tutorial-related data and methods. The original Plot-to-Map workflow, course materials and supplied datasets are not claimed as original work by the project author.

The public repository contains project documentation and analytical scripts. Raw tutorial data, working copies, intermediate datasets and derived outputs have not been included in this release because file-level provenance and redistribution permissions have not been established for all materials.

Relevant methodological descriptions, tutorial alignment, data provenance and attribution are provided in:

- `docs/METHODOLOGY.md`
- `docs/PLOT2MAP_TUTORIAL_ALIGNMENT.md`
- `docs/DATA_PROVENANCE_AND_REFERENCES.md`
- `docs/ATTRIBUTION_AND_ORIGINALITY.md`
- `docs/height_model_transferability_and_sensitivity.md`
- `docs/phase5_evidence_consolidation/CLAIMS_AND_LIMITATIONS_REGISTER.md`
- `docs/phase5_evidence_consolidation/SOURCE_DATA_PROVENANCE_REGISTER.md`

## 7. Limitations

The findings should be interpreted within the following limitations:

1. The analysis concerns 96 one-hectare plots and does not, without an appropriate sampling design and weighting framework, support extrapolation to a wider landscape or region.
2. The height–diameter model is extrapolated for 17 trees beyond its reference maximum DBH. The sensitivity analysis explores this issue but does not independently validate extrapolated heights.
3. Monte Carlo simulation intervals quantify uncertainty represented by the implemented simulation procedure. They do not necessarily capture all sources of model, measurement, sampling or structural uncertainty.
4. Overlap between empirical simulation intervals is not a formal test of equivalence or statistical significance.
5. Ecological-zone comparisons reveal classification discrepancies but do not provide independent ecological validation.
6. Coordinate perturbations assess robustness only for the specified plots, directions and displacement distances.
7. The provenance and redistribution licences of all tutorial datasets and spatial inputs have not been independently established. Their omission from the public repository is deliberate.
8. The results depend on the supplied tutorial data, selected model configuration, data-preparation decisions and documented analytical implementation.

## 8. Overall conclusion

The project successfully reproduced the baseline plot-level AGB summaries and extended the tutorial exercise through targeted assessments of height-model transferability, ecological classification consistency and coordinate-perturbation robustness.

The height-model sensitivity analysis shows a modest change in the unweighted mean across all 96 plots, alongside a more pronounced response within the 11 plots containing trees beyond the reference DBH range. The ecological classification assessment identifies 41 inherited FEZ discrepancies, while the coordinate-perturbation analysis indicates stability up to 100 m under the tested conditions and limited sensitivity at 250 m, confined to BSP5.

These findings provide a transparent account of the replication and its extensions. They should be interpreted as plot-level analytical results rather than as a regional biomass assessment or independent validation of every source dataset and model assumption.