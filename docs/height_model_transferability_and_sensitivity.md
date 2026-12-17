# Height-Model Transferability and Sensitivity Analysis

## 1. Purpose and scope

This supplementary analysis evaluates the diameter-range compatibility of the reference height–diameter dataset used in the plot-level above-ground biomass (AGB) estimation workflow. It also examines the sensitivity of the existing plot-level biomass estimates to deliberately imposed changes in expected tree heights for the small number of study trees whose diameters exceed the reference dataset's observed range.

The analysis is supplementary. It does not replace, recalibrate, or modify the original production biomass estimates.

The study dataset comprises 27,712 retained tree records from 96 one-hectare plots. The reference height–diameter dataset is `NouraguesHD`, supplied with the R package `BIOMASS`.

The analysis has three objectives:

1. Compare the diameter distributions and observed ranges of the reference and study datasets.
2. Quantify the number and structural contribution of trees beyond the reference diameter range.
3. Assess how imposed changes in expected heights for those trees affect plot-level AGB estimates and their Monte Carlo uncertainty summaries.

This is a diagnostic and sensitivity assessment, not an independent validation of predicted tree heights.

## 2. Data and existing biomass workflow

### 2.1 Study tree data

The analysis used the prepared tree object:

`data/interim/plot_trees_with_wood_density.rds`

It contains 27,712 retained tree records. The production workflow retained trees with diameter at breast height (DBH) of at least 10 cm from the original `SampleTree.csv` input.

The prepared tree data include corrected taxonomic fields and wood-density estimates. The original source values were previously checked against the retained records, and the prepared records were found to preserve the corresponding source fields.

### 2.2 Plot-level biomass data

The existing production results were read from:

`data/interim/plot_level_biomass.rds`

The plot-level object contains 96 records. All plots have an area of one hectare. Consequently, the numerical values expressed as Mg per plot are equivalent to Mg per hectare for these particular plots.

The production estimates were not recalculated or overwritten during the supplementary export.

### 2.3 Reference height–diameter data

The reference dataset was `NouraguesHD` from `BIOMASS` version 2.2.7.1.

It contains 1,051 tree observations, with diameter and height measurements, as well as taxonomic and location fields.

The reference dataset's observed DBH range was 10.0–159.2 cm. Its observed height range was 5–54 m.

The reference dataset is external to the study plots. Similarity in diameter ranges does not establish that the height–diameter relationship is transferable between forest environments.

## 3. Height–diameter model

The production workflow used a weighted Weibull height–diameter model fitted with:

`BIOMASS::modelHD(D, H, method = "weibull", useWeight = TRUE)`

The reconstructed model returned the following coefficients:

| Parameter | Estimate |
|---|---:|
| a | 44.139643 |
| b | 33.884821 |
| c | 0.852753 |

The model residual standard error (RSE) was 4.307951 m.

The weighting procedure assigns weights proportional to D² × H before normalisation.

The fitted Weibull asymptote parameter, a, was approximately 44.14 m. This is a model parameter and should not be interpreted as the maximum observed reference-tree height.

### 3.1 Height uncertainty propagation

In the production Monte Carlo workflow, `predictHeight()` was called with residual error enabled. For the frequentist Weibull model, this propagates normally distributed residual height error using the model RSE.

The fitted Weibull coefficients remain fixed during this process. Their parameter uncertainty and uncertainty associated with the reference-model training sample are therefore not explicitly propagated.

This distinction is important: the production workflow propagates height residual error, but does not fully represent uncertainty in the fitted height–diameter relationship itself.

## 4. Diameter-range transferability diagnostic

### 4.1 Diameter distributions

| Statistic | Reference dataset (cm) | Study dataset (cm) |
|---|---:|---:|
| Minimum | 10.00 | 10.19 |
| First quartile | 12.60 | 13.69 |
| Median | 17.50 | 20.05 |
| Mean | 22.82 | 25.23 |
| Third quartile | 27.95 | 31.19 |
| Maximum | 159.20 | 333.59 |

The study dataset has a somewhat larger diameter distribution, particularly in its upper tail.

### 4.2 Extrapolation counts

| Diameter category | Trees | Percentage |
|---|---:|---:|
| Below reference range | 0 | 0.000% |
| Within reference range | 27,695 | 99.939% |
| Above reference range | 17 | 0.061% |
| **Total** | **27,712** | **100.000%** |

Only 17 study trees exceed the maximum observed reference DBH of 159.2 cm. No study trees fall below the reference minimum.

The diameter overlap is therefore very high. Nevertheless, this is a support-range comparison only. It does not establish that the reference height–diameter relationship is unbiased or otherwise valid for the study forests.

### 4.3 Predicted heights of extrapolated trees

The 17 trees above the reference DBH maximum received predicted heights between approximately 43.12 and 44.10 m.

These predictions are close to the fitted Weibull asymptote of approximately 44.14 m. This is an expected mathematical property of the fitted curve at large diameters; it is not evidence that the actual trees have those heights.

The 17 records occur in 11 plots. Their small proportion of the retained tree records therefore needs to be considered alongside their structural contribution.

## 5. Basal-area contribution of extrapolated trees

Basal area was calculated from tree DBH and summarised for the full study dataset and the 17 extrapolated trees.

| Metric | Result |
|---|---:|
| Total retained trees | 27,712 |
| Extrapolated trees | 17 |
| Total study basal area | 2,009.853 m² |
| Extrapolated-tree basal area | 58.763 m² |
| Extrapolated-tree share of total basal area | 2.924% |
| Affected plots | 11 |
| Affected plots with matching biomass records | 11 |

Although the extrapolated trees represent only 0.061% of retained records, they account for approximately 2.924% of total study basal area.

Their influence is concentrated in 11 plots. The largest plot-level basal-area shares occur in BSP104 (26.94%), BSP52 (23.42%), BSP36 (21.93%), and BSP65 (18.73%).

Basal area is a structural indicator. It is not a direct estimate of the proportion of plot AGB contributed by the extrapolated trees. The two quantities should not be treated as interchangeable.

## 6. Targeted height-model sensitivity analysis

### 6.1 Rationale

The diameter-range diagnostic identified 17 trees beyond the reference dataset's observed maximum DBH. A targeted sensitivity analysis was therefore undertaken to examine the effect of alternative expected heights for these trees on the existing plot-level AGB estimates.

The analysis retained the original production estimates as the baseline and introduced four alternative scenarios.

### 6.2 Scenario design

The scenarios imposed shifts of one or two model residual standard errors on the expected heights of the 17 extrapolated trees:

| Scenario | Imposed expected-height shift |
|---|---:|
| Baseline | 0 m |
| −1 RSE | −4.307951 m |
| +1 RSE | +4.307951 m |
| −2 RSE | −8.615901 m |
| +2 RSE | +8.615901 m |

The shifts were applied only to the 17 identified extrapolated trees. All other study trees retained their baseline expected-height treatment.

The original Monte Carlo height residual error remained active in every scenario.

These scenarios are deliberately imposed stress tests. They are not estimated height corrections, probabilistic height intervals, or claims about the actual height errors of the 17 trees.

### 6.3 Reproduction of the production calculation

The supplementary analysis implemented an in-memory reproduction of the production Monte Carlo calculation. It retained the production settings for diameter-error propagation, wood-density uncertainty, height residual error, allometric parameter sampling, and residual variation.

The principal settings were:

- Random seed: `20261214`
- Monte Carlo iterations per plot: `1000`
- Diameter-error propagation: `Dpropag = "chave2004"`
- Height model: weighted Weibull
- Height residual standard error: 4.307951 m
- Reference maximum DBH: 159.2 cm

All plots were processed in the same sequence as the production calculation. The sensitivity analysis did not write to or replace the production biomass objects.

### 6.4 Exact baseline validation

The reproduced baseline was compared with the saved production results for all 96 plots.

| Statistic | Maximum absolute difference |
|---|---:|
| Mean AGB | 0 |
| Median AGB | 0 |
| Monte Carlo SD | 0 |
| empirical central 95% Monte Carlo simulation interval lower limit | 0 |
| empirical central 95% Monte Carlo simulation interval upper limit | 0 |

All five statistics were reproduced exactly. This provides a strong computational check that the in-memory implementation reproduces the saved production baseline before scenario changes are introduced.

### 6.5 Affected-plot mean AGB results

The following table reports mean AGB for the 11 affected one-hectare plots.

Values are in Mg/ha.

| Plot | Baseline | −2 RSE | −1 RSE | +1 RSE | +2 RSE |
|---|---:|---:|---:|---:|---:|
| BSP101 | 310.287 | 305.505 | 307.899 | 312.670 | 315.047 |
| BSP102 | 488.466 | 484.704 | 486.588 | 490.340 | 492.210 |
| BSP104 | 753.716 | 709.230 | 731.503 | 775.877 | 797.989 |
| BSP35 | 430.953 | 425.761 | 428.360 | 433.539 | 436.120 |
| BSP36 | 487.257 | 471.935 | 479.606 | 494.890 | 502.506 |
| BSP52 | 154.644 | 150.583 | 152.616 | 156.667 | 158.685 |
| BSP65 | 768.053 | 733.517 | 750.808 | 785.255 | 802.420 |
| BSP69 | 483.193 | 470.086 | 476.648 | 489.722 | 496.236 |
| BSP82 | 338.176 | 331.859 | 335.022 | 341.323 | 344.463 |
| BSP94 | 406.369 | 392.601 | 399.495 | 413.227 | 420.070 |
| BSP99 | 591.143 | 584.620 | 587.886 | 594.392 | 597.633 |

### 6.6 Summary of changes across affected plots

| Scenario | Mean absolute change (Mg/ha) | Maximum absolute change (Mg/ha) | Mean percentage change |
|---|---:|---:|---:|
| −2 RSE | 13.805 | 44.487 | −2.614% |
| −1 RSE | 6.893 | 22.214 | −1.305% |
| +1 RSE | 6.877 | 22.161 | +1.302% |
| +2 RSE | 13.738 | 44.273 | +2.602% |

The largest individual responses occurred in BSP104, BSP65, BSP36, and BSP94.

BSP104 showed the largest absolute mean AGB response:

- Baseline: 753.716 Mg/ha
- −2 RSE: 709.230 Mg/ha
- +2 RSE: 797.989 Mg/ha

These correspond to changes of approximately −5.90% and +5.87% relative to the baseline.

### 6.7 Changes in Monte Carlo uncertainty summaries

The scenario shifts also affected the within-plot Monte Carlo standard deviations and the widths of the empirical central 95% Monte Carlo simulation intervals.

| Scenario | Mean change in Monte Carlo SD | Mean change in Monte Carlo simulation interval width |
|---|---:|---:|
| −2 RSE | −7.69% | −7.40% |
| −1 RSE | −3.94% | −3.82% |
| +1 RSE | +4.11% | +4.06% |
| +2 RSE | +8.37% | +8.14% |

For BSP104, the baseline Monte Carlo SD was approximately 62.306 Mg/ha and the baseline Monte Carlo simulation interval width was approximately 243.989 Mg/ha.

Under the −2 RSE scenario, its Monte Carlo SD decreased by approximately 14.73%, and its interval width decreased by approximately 16.06%.

Under the +2 RSE scenario, its Monte Carlo SD increased by approximately 15.27%, and its interval width increased by approximately 15.88%.

The scenario effects therefore influence not only the estimated central values but also the spread of the simulated biomass distributions.

### 6.8 Combined biomass across the 11 affected plots

| Scenario | Sum of plot mean AGB (Mg) | Change (Mg) | Change (%) |
|---|---:|---:|---:|
| Baseline | 5,212.26 | — | — |
| −2 RSE | 5,060.40 | −151.86 | −2.913% |
| −1 RSE | 5,136.43 | −75.83 | −1.455% |
| +1 RSE | 5,287.90 | +75.64 | +1.451% |
| +2 RSE | 5,363.38 | +151.12 | +2.899% |

These values are sums of plot-level mean estimates for the 11 sampled one-hectare plots. They are not a regional or landscape-level biomass estimate.

An approximate combined Monte Carlo SD was calculated under an assumption of independent plot-level simulation uncertainty. This is a descriptive approximation, not a formal joint uncertainty analysis.

### 6.9 Descriptive mean across all 96 plots

The 85 unaffected plots were held at their baseline values in each scenario.

| Scenario | Mean AGB across 96 plots (Mg/ha) | Change (Mg/ha) | Change (%) |
|---|---:|---:|---:|
| Baseline | 267.738 | — | — |
| −2 RSE | 266.156 | −1.582 | −0.591% |
| −1 RSE | 266.948 | −0.790 | −0.295% |
| +1 RSE | 268.526 | +0.788 | +0.294% |
| +2 RSE | 269.312 | +1.574 | +0.588% |

This is an unweighted descriptive mean across the 96 sampled plots. It should not be interpreted as a landscape-wide estimate in the absence of a suitable sampling design and associated weights.

### 6.10 Comparison with original Monte Carlo uncertainty

For every affected plot, the absolute change in mean AGB under all four sensitivity scenarios was smaller than that plot's baseline Monte Carlo SD.

The largest change was approximately 0.714 times the baseline Monte Carlo SD, observed in BSP104 under the −2 RSE scenario.

No affected plot's mean change exceeded half its baseline empirical central 95% Monte Carlo simulation interval width. All baseline and scenario empirical central 95% Monte Carlo simulation intervals overlapped.

These comparisons indicate that the imposed sensitivity effects were smaller than the original within-plot Monte Carlo uncertainty summaries. However, they were not necessarily negligible at the individual-plot level. The changes in interval widths, particularly for BSP104, demonstrate that the sensitivity scenarios also affect the uncertainty distributions.

Overlap between intervals should not be interpreted as proof that height-model transferability is unimportant.

## 7. Interpretation

The diameter-range comparison indicates that extrapolation beyond the reference DBH support is limited in terms of tree count. Only 17 of 27,712 retained trees (0.061%) exceed the reference maximum DBH.

However, these trees account for approximately 2.924% of total study basal area and occur in 11 plots. Their structural contribution is therefore disproportionate to their record count.

The targeted sensitivity analysis demonstrates that alternative expected heights for these 17 trees can influence plot-level AGB estimates, particularly in plots where their basal-area contribution is high. The largest relative mean response under the ±2 RSE scenarios was approximately 5.9%.

At the same time, the sensitivity effects were smaller than the baseline within-plot Monte Carlo SD for every affected plot. The descriptive mean across all 96 plots changed by less than 0.6% under the ±2 RSE scenarios because 85 plots were unaffected.

These findings support retaining the original production estimates while reporting the targeted sensitivity analysis as a supplementary robustness assessment.

## 8. Limitations

The following limitations should be made explicit when interpreting or reporting the results.

1. **Reference-model transferability:** The height–diameter model was fitted using the `NouraguesHD` reference dataset, not local height measurements from the study plots. Diameter-range overlap does not validate transferability to the study forests.

2. **Limited extrapolation diagnostic:** The 17 trees above the reference DBH maximum represent a small proportion of records, but their structural contribution is greater. Their actual heights have not been independently verified here.

3. **Fixed model coefficients:** The frequentist Weibull model coefficients are fixed in the Monte Carlo height prediction. Parameter uncertainty and reference-model training-sample uncertainty are not explicitly propagated.

4. **Scenario interpretation:** The imposed ±1 and ±2 RSE shifts are stress-test scenarios. They are not probabilistic bounds, estimated corrections, or observations of actual height errors.

5. **Basal area is not biomass:** Basal-area contribution provides structural context but is not equivalent to the extrapolated trees' share of AGB.

6. **Monte Carlo uncertainty:** The within-plot Monte Carlo SD and empirical central 95% Monte Carlo simulation intervals reflect the uncertainty represented in the implemented simulation. They do not capture every source of model, measurement, sampling, or transferability uncertainty.

7. **Interval overlap:** Overlapping baseline and scenario empirical central 95% Monte Carlo simulation intervals do not establish that the scenario effects are statistically or ecologically unimportant.

8. **Descriptive plot summaries:** The 96-plot mean and the sum across the 11 affected plots are descriptive summaries of the sampled plots. Neither should be presented as a regional biomass estimate without a defensible sampling design and appropriate weights.

9. **Field verification:** The large DBH observations have not been independently checked against field sheets or measurement records in this supplementary analysis. They should not be labelled erroneous solely because they are large or influential.

## 9. Reporting recommendations

- Retain the original production AGB estimates as the principal results.
- Present the transferability diagnostic and targeted sensitivity analysis as supplementary evidence.
- Identify the 17 extrapolated trees and their 11 affected plots.
- Report the 2.924% basal-area contribution alongside the 0.061% tree-record proportion.
- Describe the sensitivity scenarios as imposed expected-height shifts, not probabilistic corrections.
- Use the term empirical central 95% Monte Carlo simulation intervals, defined by the 2.5th and 97.5th percentiles of 1,000 simulations. These are not Bayesian credible intervals or formal frequentist confidence intervals.
- State explicitly that the sensitivity analysis does not resolve broader transferability of the reference height–diameter model.
- Avoid interpreting the unweighted 96-plot mean or the 11-plot sum as a landscape-wide estimate.
- Do not substitute sensitivity-scenario estimates for the original production estimates.

## 10. Reproducibility and supplementary files

### 10.1 Software and execution settings

| Item | Value |
|---|---|
| R version | 4.3.1 (2023-06-16 ucrt) |
| BIOMASS version | 2.2.7.1 |
| Random seed | 20261214 |
| Monte Carlo iterations per plot | 1,000 |
| Height model | Weighted Weibull |
| Height model RSE | 4.3079505957 m |
| Reference maximum DBH | 159.2 cm |
| Extrapolated trees | 17 |
| Affected plots | 11 |
| Export execution timestamp | 2026-12-15 03:52:03 SAST |

### 10.2 Input file integrity

The following SHA-256 hashes were recorded during the supplementary export.

| Input file | SHA-256 |
|---|---|
| `data/interim/plot_trees_with_wood_density.rds` | `BBFFA5D0ACADFF2FDE4E440EAC08A2FF686C23773FBB0423D602EE883C8A46EA` |
| `data/interim/plot_level_biomass.rds` | `BF70A8FE6A2ED93E390A52EB5F88AD26548E280FADAA21AA228243E3FCB51B20` |

These hashes identify the input versions used for the supplementary export.

### 10.3 Diagnostic scripts

The following read-only diagnostic scripts are retained in:

`scripts/03_uncertainty/height_model_sensitivity/`

- `run_agb_height_sensitivity.R`
- `complete_remaining_biomass_sensitivity_diagnostics.R`
- `audit_height_model_transferability.R`
- `final_extrapolated_tree_basal_area.R`

The export script is:

- `export_height_model_sensitivity.R`

The diagnostic scripts were copied into the supplementary directory and checked against their temporary source copies. The production scripts were not modified.

### 10.4 Exported tables

The 12 supplementary CSV files are stored in:

`results/tables/height_model_sensitivity/`

| File | Contents |
|---|---|
| `height_model_transferability_summary.csv` | Reference and study diameter ranges and extrapolation counts |
| `height_model_diameter_quantiles.csv` | Diameter distribution quantiles |
| `height_model_coefficients.csv` | Reconstructed Weibull model coefficients |
| `height_model_extrapolated_plot_basal_area.csv` | Basal-area contribution by affected plot |
| `height_model_basal_area_overall.csv` | Overall basal-area contribution summary |
| `height_model_sensitivity_by_plot.csv` | Plot-level sensitivity results |
| `height_model_sensitivity_combined_11_plots.csv` | Combined results for the 11 affected plots |
| `height_model_sensitivity_all_96_plots.csv` | Descriptive results across all 96 plots |
| `height_model_sensitivity_uncertainty_summary.csv` | Comparison with baseline Monte Carlo uncertainty |
| `height_model_sensitivity_baseline_validation.csv` | Baseline reproduction checks |
| `height_model_sensitivity_unaffected_plot_validation.csv` | Checks for the 85 unaffected plots |
| `height_model_sensitivity_run_metadata.csv` | Software, execution settings, hashes, and validation status |

The execution log is stored in:

`results/logs/height_model_sensitivity/height_model_sensitivity_export_log.txt`

### 10.5 Validation status

The supplementary export completed successfully.

- Baseline reproduction: PASS.
- Unaffected-plot validation: PASS.
- All five scenarios contain 96 plots: PASS.
- Sensitivity table contains 44 affected-plot scenario records: PASS.
- Affected plots: 11.
- Extrapolated trees: 17.
- CSV export validation: PASS.

The export log records that no production files or original diagnostic scripts were modified.

## 11. Overall conclusion

The reference and study datasets have substantial overlap in their observed DBH ranges, with only 17 study trees requiring height prediction beyond the reference maximum. Despite their small number, these trees account for approximately 2.924% of total study basal area and are concentrated in 11 plots.

The targeted sensitivity analysis indicates that imposed changes in their expected heights can alter individual plot AGB estimates and Monte Carlo uncertainty summaries. The largest mean AGB response under the ±2 RSE scenarios was approximately 5.9%, while the unweighted mean across all 96 plots changed by less than 0.6%.

The analysis provides a reproducible assessment of the influence of diameter extrapolation on the existing plot-level estimates. It does not establish the broader transferability of the reference height–diameter model to the study forests. The original production estimates should therefore remain the principal results, with the sensitivity analysis reported as a supplementary robustness assessment.

<!-- UPSTREAM_METHODOLOGICAL_REFERENCE -->

## 12. Upstream workflow reference and methodological attribution

The plot-to-map methodological context for this project is documented in the upstream Plot2Map repository:

- Repository URL supplied for this project: https://github.com/arnanaraza/PlotToMap
- Current repository location: https://github.com/arnanaraza/Plot2Map
- Technical and supplementary materials are available through the upstream repository.

The relevant conference reference is:

Araza, A., de Bruin, S., & Herold, M. (2022). Plot-To-Map: an Open-Source R Workflow For Above-Ground Biomass Independent Validation. In *IGARSS 2022 – 2022 IEEE International Geoscience and Remote Sensing Symposium* (pp. 5575–5577). IEEE. https://doi.org/10.1109/IGARSS46834.2022.9884831

The broader framework reference is:

Araza, A., et al. (2022). A comprehensive framework for assessing the accuracy and uncertainty of global above-ground biomass maps. *Remote Sensing of Environment, 272*, 112917. https://doi.org/10.1016/j.rse.2022.112917

These references provide methodological context and software attribution. They do not imply that the present project's implementation, inputs or results are identical to those of the upstream workflow.

The `NouraguesHD` height–diameter reference data are supplied by the `BIOMASS` R package. The underlying study is Réjou-Méchain, M., Tymen, B., Blanc, L., Fauset, S., Feldpausch, T. R., Monteagudo, A., Phillips, O. L., Richard, H., & Chave, J. (2015), “Using repeated small-footprint LiDAR acquisitions to infer spatial and temporal variations of a high-biomass Neotropical forest”, *Remote Sensing of Environment*, 169, 93–101 (https://doi.org/10.1016/j.rse.2015.08.001). This attribution identifies the underlying study; it does not establish a separate licence or redistribution permission for the package-supplied dataset.

The upstream software licence should not be interpreted as establishing redistribution rights for third-party datasets included in its source package. The project's dataset-specific provenance and licensing qualifications are recorded separately in `docs/DATA_PROVENANCE_AND_REFERENCES.md`.
