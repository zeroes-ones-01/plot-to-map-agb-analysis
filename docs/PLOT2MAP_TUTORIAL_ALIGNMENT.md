# Plot-to-Map tutorial alignment and provenance notes

## Purpose

This document records how the local project relates to the Plot2Map software repository and the EO College Plot-to-Map tutorial. It distinguishes methodological lineage from methods actually implemented in this project.

## Sources

1. Araza, A., & de Bruin, S. (n.d.). *Plot2Map* [R software repository]. GitHub. https://github.com/arnanaraza/Plot2Map
2. Araza, A., & de Bruin, S. (n.d.). *Biomass: Plot To Map Tutorial*. EO College. https://eo-college.org/wp-content/uploads/2021/09/Plot_to_Map_tutorial.html
3. Araza, A., de Bruin, S., & Herold, M. (2022). Plot-To-Map: an Open-Source R Workflow For Above-Ground Biomass Independent Validation. *IGARSS 2022*, 5575–5577. https://doi.org/10.1109/IGARSS46834.2022.9884831
4. Araza, A., et al. (2022). A comprehensive framework for assessing the accuracy and uncertainty of global above-ground biomass maps. *Remote Sensing of Environment, 272*, 112917. https://doi.org/10.1016/j.rse.2022.112917

The tutorial URL contains a 2021 directory path, but that path alone does not establish a formal publication date. The tutorial is therefore cited as undated.

## Methodological elements adopted in the local analysis

The local project uses or adapts the following elements described in the Plot-to-Map materials:

- Tree-inventory preparation and association of tree attributes with plot locations.
- Application of a DBH threshold of at least 10 cm.
- Wood-density assignment using BIOMASS functionality.
- Height prediction using a height–diameter model, including the NouraguesHD reference model.
- Tree-level AGB estimation and Monte Carlo uncertainty propagation.
- Ecological-zone assignment using spatial overlays.

The local implementation and its evidence are documented in `METHODOLOGY.md` and the associated evidence reports.

## Wider framework methods not claimed as completed

The tutorial and repository describe additional procedures, including temporal adjustment, forest-fraction and deforestation screening, geostatistical sampling uncertainty, inverse-variance weighting and map-level comparison.

These methods are not presented as completed local analyses unless supported by project-specific scripts, outputs and validation evidence.

The tutorial's plot-only random-forest pathway using SamplePlots.csv is an alternative input pathway. It is not treated as the source of the local tree-derived AGB estimates for the 96 plots.

## Data identity and licensing qualifications

The tutorial and repository identify example files including SampleTree.csv, SampleTreeXY.csv, SamplePlots.csv, eco_zone.shp and world_region.shp. The presence of similarly named local inputs does not establish byte-level identity, original custodianship or permission to redistribute.

The repository's Unlicense applies to the software repository's own code; it does not automatically license third-party input datasets or spatial layers. Dataset-specific source attribution and redistribution conditions remain to be established for the relevant inputs, including NouraguesHD.

The local project should therefore be published without raw input datasets or derived materials whose redistribution rights have not been confirmed.

## Interpretation

The Plot-to-Map materials provide methodological context and a reproducible workflow lineage. They do not establish independent validation of the local results, prove that all tutorial procedures were implemented, or resolve the provenance and licensing of local input data.