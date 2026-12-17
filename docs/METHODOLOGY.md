# Methodology

## 1. Study design and analytical scope

This project estimates plot-level above-ground biomass (AGB) from tree-inventory observations and evaluates the spatial consistency and robustness of ecological-zone assignments for 96 one-hectare forest plots in the Western Ghats, India.

The analytical workflow combines tree-inventory preparation, wood-density assignment, height estimation, allometric biomass estimation, Monte Carlo uncertainty propagation, height-model transferability assessment, ecological-zone classification and spatial robustness testing.

The project is a plot-level biomass and spatial-classification assessment. It is not presented as a complete independent validation of a wall-to-wall biomass map.

## 2. Inventory data and preparation

Tree-level inventory records were associated with their corresponding spatial records using plot identifiers. The analytical population comprised 27,712 trees with diameter at breast height (DBH) of at least 10 cm across 96 one-hectare plots.

The DBH threshold follows the Plot-to-Map tutorial workflow. Tree records and their spatial associations were checked before plot-level biomass estimation. The local analytical files are not asserted to be byte-identical to the tutorial repository's example files.

## 3. Wood density and tree-height estimation

Wood density was assigned using the BIOMASS workflow and its global wood-density reference functionality. Where species-level information was insufficient, the package's documented taxonomic and imputation procedures were used as applicable to the available inventory fields.

Tree height was estimated using a height–diameter relationship based on the NouraguesHD reference dataset. The fitted model used a weighted Weibull formulation. The model's residual standard error was retained as part of the height uncertainty treatment.

The height model is transferred from its reference data to the study inventory. This transfer introduces an extrapolation concern for trees whose DBH exceeds the reference dataset's observed range.

## 4. Above-ground biomass estimation and uncertainty

Tree-level AGB and its uncertainty were estimated using the BIOMASS package's Monte Carlo workflow, including the available diameter, height, wood-density and allometric-model uncertainty components.

The local implementation used 1,000 Monte Carlo simulations. Plot-level summaries include the mean, median, standard deviation and empirical central 95% simulation interval, defined by the 2.5th and 97.5th percentiles of the simulated estimates.

These intervals describe Monte Carlo simulation distributions under the implemented model and inputs. They are not Bayesian credible intervals or formal frequentist confidence intervals. They do not represent every possible source of uncertainty, including all uncertainty in reference-sample composition, fitted model parameters or model transferability.

Plot-level estimates are expressed in Mg/ha. Because each plot is one hectare, the numerical value is also the plot's total biomass in Mg.

## 5. Height-model transferability and sensitivity assessment

The NouraguesHD reference model was based on trees with DBH up to 159.2 cm. In the study inventory, 17 of 27,712 trees exceeded that reference maximum. These trees occurred in 11 plots.

A sensitivity assessment examined the consequences of perturbing the expected heights of those extrapolated trees by plus or minus one and two model residual standard errors. The original Monte Carlo residual-error treatment remained active, and trees within the reference DBH range were not subjected to these additional shifts.

The sensitivity scenarios are computational stress tests of the height-extrapolation issue. They are not independent validation of the height model and do not establish transferability beyond the reference data.

The combined biomass values for the 11 affected plots are sums of plot-level estimates. They must not be interpreted as a landscape-wide biomass estimate. The unweighted mean across all 96 plots is descriptive and is not a design-weighted regional estimate.

The empirical simulation intervals are interpreted cautiously. Overlap between baseline and scenario intervals does not demonstrate statistical equivalence or prove that the scenarios have no ecologically meaningful effect.

## 6. Ecological-zone classification

Ecological-zone assignments were examined using the available ecological-zone spatial data and the plot coordinates. The analysis compared inherited inventory labels with classifications derived from spatial overlays.

The FAO ecological-zone assignments comprised 55 tropical rainforest plots, 33 tropical dry forest plots and 8 tropical shrubland plots. The corresponding global ecological-zone classification assigned all 96 plots to the Tropical category.

A total of 41 inherited forest ecological-zone labels differed from the polygon-derived assignments: 33 dry-forest and 8 shrubland cases. Neither classification is treated as independent ground truth. The discrepancy is reported as a difference between data sources and classification procedures.

## 7. Spatial consistency and coordinate perturbation

Spatial classifications were reproduced using geographic and projected coordinate representations. The two representations produced matching classifications for all 96 plots.

A coordinate-perturbation assessment tested 16 directions at displacement distances of 10, 25, 50, 100 and 250 metres. All classifications remained unchanged at 10–100 metres. At 250 metres, three of 1,536 tests changed classification; all three involved plot BSP5.

These tests evaluate local classification sensitivity to imposed coordinate displacement. They do not establish the positional accuracy of the original plot coordinates or validate ecological-zone boundaries against independent field evidence.

## 8. Relationship to the wider Plot-to-Map framework

The project follows relevant elements of the Plot-to-Map workflow, particularly tree-inventory preparation, wood-density assignment, height–diameter modelling, Monte Carlo AGB estimation and ecological-zone assignment.

The wider Plot-to-Map framework also describes temporal adjustment, forest-fraction and deforestation screening, geostatistical sampling uncertainty, inverse-variance weighting and map-level comparison. These procedures are not attributed to the present analysis unless supported by project-specific implementation evidence.

The plot-only random-forest pathway described for SamplePlots.csv is an alternative workflow and is not the source of the 96 tree-derived plot AGB estimates reported here.

## 9. Methodological limitations

The principal limitations are:

- The original custodians and dataset-specific redistribution licences for all example inventory and spatial inputs have not been fully established.
- Byte-level identity between the local inventory files and the tutorial repository examples has not been demonstrated.
- The relationship between the tutorial's SamplePlots.csv and the 96 tree-derived study plots has not been established.
- The NouraguesHD reference data's redistribution conditions require confirmation.
- The height model is transferred beyond its reference DBH range for a small number of trees.
- The sensitivity analysis is a computational stress test, not independent validation.
- The ecological-zone comparisons do not establish which classification is ground truth.
- Coordinate perturbation is not a substitute for independent positional-accuracy assessment.
- The work does not constitute complete map-level accuracy validation or a design-weighted landscape biomass assessment.

## 10. Methodological synthesis

The analysis combines a tree-level biomass-estimation workflow with explicit examination of height-model extrapolation and spatial ecological-zone consistency. Its principal contribution is a reproducible plot-level assessment that documents the implemented procedures, quantifies selected sensitivities and distinguishes observed results from unresolved uncertainty and provenance limitations.