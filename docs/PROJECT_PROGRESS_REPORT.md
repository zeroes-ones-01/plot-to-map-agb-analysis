# Project Progress Report

**Project:** Plot-Level Above-Ground Biomass Estimation and Spatial Validation of Ecological-Zone Assignments in the Western Ghats, India

**Reporting date:** 15 December 2026

**Project directory:** `C:\Users\MR\Documents\plot-to-map-agb-validation`

## 1. Project overview

The project investigates plot-level above-ground biomass (AGB), uncertainty in biomass estimation, and the spatial consistency of ecological-zone assignments.

The work combines tree-level biomass estimation, plot-level aggregation, spatial alignment diagnostics, and supplementary sensitivity analysis. The current results are based on 96 one-hectare plots.

The project has progressed beyond the initial biomass-estimation workflow. Considerable work has also been completed on spatial diagnostics, reproducibility, uncertainty assessment and documentation.

## 2. Biomass estimation

### 2.1 Tree-data preparation

The original `SampleTree.csv` contains 61,965 tree records.

The preparation workflow retained 27,712 trees with DBH of at least 10 cm. The remaining 34,253 records were excluded by this diameter threshold.

The preparation process included:

- Source-record traceability through unique tree-row identifiers.
- Taxonomic correction using `BIOMASS::correctTaxo()`.
- Wood-density estimation using `BIOMASS::getWoodDensity()`.
- Retention of wood-density means and associated standard deviations.
- Checks for missing or invalid diameter and wood-density values.
- Checks of plot-level consistency in plot area and inventory year.

The prepared tree object is:

`data/interim/plot_trees_with_wood_density.rds`

It contains 27,712 prepared tree records.

Read-only checks established that the retained source fields correspond exactly to their original records. This confirms data traceability, but does not independently validate the accuracy of the original field measurements.

### 2.2 Plot-level biomass estimation

The production workflow used the R package `BIOMASS` version 2.2.7.1.

The height–diameter model was fitted using a weighted Weibull approach:

`BIOMASS::modelHD(D, H, method = "weibull", useWeight = TRUE)`

Tree biomass and plot-level uncertainty were estimated using `BIOMASS::AGBmonteCarlo()` with:

- Chave (2004) diameter-error propagation.
- Wood-density uncertainty.
- Predicted tree heights and propagated height residual error.
- Allometric parameter sampling.
- 1,000 Monte Carlo iterations per plot.
- Random seed 20261214.

The plot-level biomass object is:

`data/interim/plot_level_biomass.rds`

The corresponding CSV is:

`data/interim/plot_level_biomass.csv`

The results contain 96 plot records, all representing one-hectare plots.

The descriptive mean plot AGB is approximately 267.738 Mg/ha, with a median of approximately 265.218 Mg/ha. The observed range is approximately 3.367–1,259.415 Mg/ha.

These are descriptive summaries of the sampled plots, not a landscape-wide biomass estimate in the absence of an appropriate sampling design and associated weights.

### 2.3 Biomass-result integrity checks

Completed checks established that:

- All 96 plot identifiers are represented.
- Tree counts reconcile between the prepared tree data and biomass results.
- All plots have an area of one hectare.
- No duplicate or missing plot identifiers were detected in the biomass results.
- No invalid negative Monte Carlo standard deviations were found.
- Reported lower and upper credibility limits are correctly ordered.
- All 96 estimated means fall within their corresponding reported 95% credibility intervals.

The production estimates remain the principal biomass results.

## 3. Spatial alignment and ecological-zone diagnostics

Spatial alignment work has examined the relationship between plot locations and assigned ecological-zone polygons.

The current diagnostics indicate:

- All 96 plot locations are contained within their assigned polygons.
- 41 of 96 plot records (42.71%) show discrepancies in the Forest Ecological Zone (FEZ) comparison.
- All 96 records match in the Global Ecological Zone (GEZ) comparison.

These results describe spatial and attribute consistency checks. They do not independently establish that every ecological-zone assignment is ecologically correct.

The project also contains diagnostic outputs concerning ecological-zone membership and distances to relevant boundaries.

Previously identified outputs include:

- `results/tables/plot_ecozone_membership_audit.csv`
- `results/tables/ecozone_discrepancy_boundary_distances.csv`
- `results/tables/ecozone_discrepancy_summary.csv`

The comparison workflow includes case and whitespace normalisation. A correction to the comparison script was made, but execution was blocked by its existing-output protection. The existing outputs were not overwritten. The corrected comparison therefore still requires a controlled execution or an independently verified output update before its results can be treated as regenerated.

The spatial diagnostics should be reported with their methodological limitations clearly stated.

## 4. Height-model transferability assessment

A supplementary investigation was undertaken to assess the diameter-range compatibility of the reference height–diameter dataset used in the biomass workflow.

The reference dataset was `NouraguesHD`, supplied with `BIOMASS` version 2.2.7.1.

It contains 1,051 tree observations and has an observed DBH range of 10.0–159.2 cm.

The study dataset contains 27,712 retained trees, with a DBH range of approximately 10.19–333.59 cm.

The comparison identified:

| Diameter category | Trees | Percentage |
|---|---:|---:|
| Below reference range | 0 | 0.000% |
| Within reference range | 27,695 | 99.939% |
| Above reference range | 17 | 0.061% |

The 17 extrapolated trees occur in 11 plots.

Their predicted heights range from approximately 43.12 to 44.10 m, close to the fitted Weibull asymptote of approximately 44.14 m.

The assessment distinguishes diameter-range overlap from actual model transferability. The reference dataset is not a local height-validation dataset for the study plots.

The reconstructed Weibull model had the following coefficients:

| Parameter | Estimate |
|---|---:|
| a | 44.139643 |
| b | 33.884821 |
| c | 0.852753 |

The model residual standard error was approximately 4.307951 m.

The analysis also established that residual height error is propagated in the production Monte Carlo workflow, whereas uncertainty in the fitted frequentist Weibull coefficients and reference-model training sample is not explicitly propagated.

## 5. Structural contribution of extrapolated trees

A read-only basal-area diagnostic quantified the structural contribution of the 17 trees beyond the reference DBH range.

| Metric | Result |
|---|---:|
| Total retained trees | 27,712 |
| Extrapolated trees | 17 |
| Total study basal area | 2,009.853 m² |
| Extrapolated-tree basal area | 58.763 m² |
| Extrapolated-tree share of total basal area | 2.924% |
| Affected plots | 11 |

The extrapolated trees account for a disproportionately large share of basal area relative to their record count.

The largest plot-level basal-area shares occur in BSP104, BSP52, BSP36 and BSP65.

Basal area is used here as a structural indicator. It is not interpreted as the direct proportion of AGB contributed by these trees.

## 6. Targeted height-model sensitivity analysis

A targeted sensitivity analysis examined the effects of alternative expected heights for the 17 extrapolated trees.

Four scenarios were compared with the original production baseline:

- Minus one height-model RSE.
- Plus one height-model RSE.
- Minus two height-model RSEs.
- Plus two height-model RSEs.

The shifts were applied only to the 17 extrapolated trees. The original Monte Carlo height residual error and other production uncertainty settings were retained.

### 6.1 Baseline reproduction

The supplementary in-memory implementation reproduced all five saved production statistics exactly across all 96 plots:

- Mean AGB.
- Median AGB.
- Monte Carlo standard deviation.
- Lower 95% credibility limit.
- Upper 95% credibility limit.

The maximum absolute difference for each statistic was zero.

### 6.2 Affected-plot sensitivity

The largest responses occurred in BSP104, BSP65, BSP36 and BSP94.

For BSP104:

| Scenario | Mean AGB (Mg/ha) |
|---|---:|
| Baseline | 753.716 |
| −2 RSE | 709.230 |
| −1 RSE | 731.503 |
| +1 RSE | 775.877 |
| +2 RSE | 797.989 |

The largest relative mean response under the two-RSE scenarios was approximately 5.9%.

Across the 11 affected plots, mean absolute changes were approximately:

| Scenario | Mean absolute change (Mg/ha) |
|---|---:|
| −2 RSE | 13.805 |
| −1 RSE | 6.893 |
| +1 RSE | 6.877 |
| +2 RSE | 13.738 |

The scenarios also changed the Monte Carlo standard deviations and credibility-interval widths.

### 6.3 Combined and all-plot summaries

The combined sum of plot-level mean AGB across the 11 affected one-hectare plots was approximately 5,212.26 Mg at baseline.

Under the two-RSE scenarios, the combined sum changed by approximately −2.91% and +2.90%.

Across all 96 plots, the unweighted descriptive mean changed by less than 0.6% under the two-RSE scenarios because 85 plots were unaffected.

These summaries are not regional or landscape-wide biomass estimates.

### 6.4 Interpretation

For every affected plot, the absolute change in mean AGB was smaller than its baseline within-plot Monte Carlo standard deviation.

All baseline and scenario credibility intervals overlapped. This does not establish that transferability effects are unimportant.

The sensitivity analysis is a supplementary stress test, not a correction to the production estimates or an independent validation of actual tree heights.

The original production estimates remain the principal results.

## 7. Supplementary reproducibility package

A supplementary package has been created within the project.

### 7.1 Diagnostic scripts

Location:

`scripts/03_uncertainty/height_model_sensitivity/`

The directory contains:

- `run_agb_height_sensitivity.R`
- `complete_remaining_biomass_sensitivity_diagnostics.R`
- `audit_height_model_transferability.R`
- `final_extrapolated_tree_basal_area.R`
- `export_height_model_sensitivity.R`

The four diagnostic scripts were copied from temporary working versions and checked using SHA-256 hashes. The copies were identical to their temporary source files.

The exporter runs the diagnostic scripts in separate R environments, validates expected objects and results, and exports supplementary tables and a log.

### 7.2 Supplementary tables

Location:

`results/tables/height_model_sensitivity/`

Twelve CSV files were created:

1. `height_model_transferability_summary.csv`
2. `height_model_diameter_quantiles.csv`
3. `height_model_coefficients.csv`
4. `height_model_extrapolated_plot_basal_area.csv`
5. `height_model_basal_area_overall.csv`
6. `height_model_sensitivity_by_plot.csv`
7. `height_model_sensitivity_combined_11_plots.csv`
8. `height_model_sensitivity_all_96_plots.csv`
9. `height_model_sensitivity_uncertainty_summary.csv`
10. `height_model_sensitivity_baseline_validation.csv`
11. `height_model_sensitivity_unaffected_plot_validation.csv`
12. `height_model_sensitivity_run_metadata.csv`

### 7.3 Execution log

Location:

`results/logs/height_model_sensitivity/height_model_sensitivity_export_log.txt`

The log records:

- Baseline validation: PASS.
- Unaffected-plot validation: PASS.
- All five scenarios contain 96 plots: PASS.
- Sensitivity table contains 44 affected-plot scenario records.
- Eleven affected plots.
- Seventeen extrapolated trees.
- CSV export validation: PASS.
- Production files modified: NONE.
- Original diagnostic scripts modified: NONE.
- Twelve supplementary CSV outputs created.

### 7.4 Supplementary methodology report

The report is:

`docs/height_model_transferability_and_sensitivity.md`

It documents the reference model, diameter-range comparison, extrapolated trees, basal-area contribution, sensitivity methodology, results, limitations, reproducibility settings and reporting recommendations.

The report was created successfully and its file hash was recorded. The two editorial corrections have been completed:

- Capitalised the opening words of objectives 2 and 3 in Section 1.
- Confirmed that the production baseline was reproduced in memory for validation; the saved production biomass object and production workflow files were not overwritten or modified.

## 8. Data integrity and protection of production outputs

The supplementary work was designed to preserve the existing production results.

The diagnostic calculations were performed in memory. Temporary scripts were used during development, and the supplementary exporter created new outputs in dedicated directories.

The export log explicitly records that production files and original diagnostic scripts were not modified.

SHA-256 hashes were recorded for the principal input files:

| Input file | SHA-256 |
|---|---|
| `data/interim/plot_trees_with_wood_density.rds` | `BBFFA5D0ACADFF2FDE4E440EAC08A2FF686C23773FBB0423D602EE883C8A46EA` |
| `data/interim/plot_level_biomass.rds` | `BF70A8FE6A2ED93E390A52EB5F88AD26548E280FADAA21AA228243E3FCB51B20` |

These hashes identify the input versions used for the supplementary export.

## 9. Work remaining before GitHub publication

The analytical work described above has been completed to the extent recorded in the project outputs. The following tasks remain before the project is ready for publication.

### 9.1 Supplementary CSV quality assurance

- [x] Inspect all 12 CSV headers and expected data types.
- [x] Confirm expected row counts.
- [x] Check for missing and non-finite values.
- [x] Reconcile exported values with the supplementary report.
- [x] Verify plot identifiers and scenario labels.
- [x] Confirm that the validation tables agree with the execution log.

### 9.2 Report corrections

- [x] Correct the two minor editorial issues in `height_model_transferability_and_sensitivity.md`.
- [x] Recheck the revised document and record its final SHA-256 hash.

### 9.3 Reproducibility review

- [ ] Review all five supplementary scripts.
- [ ] Check project-relative paths and execution instructions.
- [ ] Document required R packages and versions.
- [ ] Confirm the exporter’s overwrite protections.
- [ ] Establish a clear sequence for reproducing the supplementary tables.

### 9.4 Project documentation

- [x] Review and update the project README.
- [x] Document data sources, provenance, licensing and redistribution restrictions.
- [ ] Distinguish completed analyses from incomplete or planned work.
- [ ] Consolidate output-to-script traceability.
- [ ] Document known limitations and implementation issues.

### 9.5 Repository hygiene

- [ ] Review `.gitignore`.
- [ ] Identify large or unnecessary intermediate files.
- [ ] Exclude temporary files, local caches and machine-specific artefacts.
- [ ] Check data redistribution permissions.
- [ ] Check for credentials or sensitive information.
- [ ] Confirm that the intended supplementary scripts, tables and reports are included.

### 9.6 Git preparation and publication

- [ ] Inspect the current branch and working-tree status.
- [ ] Review existing commits and untracked files.
- [ ] Review the proposed staging list.
- [ ] Inspect the staged diff.
- [ ] Confirm that no production inputs or results have been unintentionally changed.
- [ ] Create a descriptive commit.
- [ ] Push to the intended GitHub branch.
- [ ] Verify the published repository and its documentation.

No Git commit or push is recorded as completed in this reporting period.

## 10. Current project status

The project has completed its principal plot-level biomass estimation workflow and a substantial set of supporting diagnostics.

The supplementary height-model transferability and sensitivity package has been exported and its principal computational validation checks passed.

The remaining work is focused on quality assurance, documentation, reproducibility, data-publication eligibility and GitHub preparation.

The project should not be described as fully publication-ready until these remaining checks have been completed.

## 11. Immediate next task

The next task is a consolidated, read-only reproducibility review of the five supplementary scripts and their dependencies.

The review will examine execution order, dependency relationships, inputs and outputs, project-relative paths, package requirements, random seeds, simulation settings and exporter protections.

No supplementary scripts will be rerun and no project files will be modified during this read-only review. Production calculations, inputs and outputs will remain unchanged.

<!-- UPSTREAM_PROVENANCE_AND_ATTRIBUTION -->

## 12. Upstream workflow attribution and data-provenance documentation

The upstream Plot-to-Map repository was identified and incorporated into the project's documentation references:

- Repository URL supplied for this project: https://github.com/arnanaraza/PlotToMap
- Current repository location: https://github.com/arnanaraza/Plot2Map
- Associated conference paper: Araza, A., de Bruin, S., and Herold, M. (2022), *Plot-To-Map: an Open-Source R Workflow For Above-Ground Biomass Independent Validation*, IGARSS 2022. https://doi.org/10.1109/IGARSS46834.2022.9884831
- Broader methodological framework: Araza et al. (2022), *A comprehensive framework for assessing the accuracy and uncertainty of global above-ground biomass maps*, Remote Sensing of Environment, 272, 112917. https://doi.org/10.1016/j.rse.2022.112917

The upstream repository is recorded as a software and supplementary-methodology reference. Its repository-level Unlicense is not treated as evidence that all bundled third-party datasets are openly licensed or may be redistributed.

A separate register has been created at:

`docs/DATA_PROVENANCE_AND_REFERENCES.md`

The register distinguishes primary inventory data, ecological-zone data, additional bundled datasets, package-supplied reference data, upstream software and project-derived outputs.

### 12.1 Provenance findings and limitations

Local integrity checks previously established byte-for-byte correspondence between the inspected source-package and working copies of the principal inventory CSV files. The inspected ecological-zone shapefile components were also byte-identical across the compared copies.

These findings establish local copy consistency only. They do not establish original provider attribution, dataset accuracy, completeness or redistribution rights.

The source metadata XML files provide partial processing histories for `eco_zone` and `world_region`, but do not conclusively establish their original publishers or licences.

The original acquisition record does not contain a complete provider, URL, acquisition-date and licence register. These items remain outstanding.

### 12.2 Publication implications

The upstream software and its academic references should be cited separately from the datasets. The licence identified for the upstream software must not be extended by assumption to bundled third-party data.

Ecological-zone datasets and other inputs with unresolved rights should not be redistributed until their original sources and applicable terms have been verified.

The provenance investigation is documented; it does not yet constitute full clearance of the source datasets for public redistribution.
