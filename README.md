# Plot-Level Above-Ground Biomass Estimation and Spatial Validation of Ecological-Zone Assignments in the Western Ghats, India

## Project overview

This project investigates plot-level above-ground biomass (AGB) estimation and the spatial consistency of ecological-zone assignments using forest inventory and spatial data from the Western Ghats, India.

The analytical workflow includes:

- Tree-level data preparation and taxonomic correction.
- Wood-density assignment.
- Tree-height estimation using a reference height–diameter dataset.
- Plot-level AGB estimation and Monte Carlo uncertainty propagation.
- Spatial comparison of plot locations and ecological-zone assignments.
- Targeted sensitivity analysis of height-model extrapolation.

The current biomass analysis uses 27,712 retained tree records from 96 one-hectare plots. The spatial assessment examines the consistency of plot locations and ecological-zone attributes. These analyses are complementary and should not be interpreted as independent validation of all underlying field measurements or ecological classifications.

## Upstream workflow and supplementary materials

This project draws on the open-source Plot-to-Map workflow and its associated methodological materials.

- Repository supplied as the upstream reference: https://github.com/arnanaraza/PlotToMap
- Current repository location: https://github.com/arnanaraza/Plot2Map

The upstream repository provides the software and supplementary methodological context for plot-to-map biomass comparison. Its workflow informs the methodological context of this project; the present project has its own implementation, data preparation, analyses and supplementary diagnostics.

The upstream software repository's licence must not be interpreted as establishing the provenance, licence or redistribution rights of every dataset distributed with the source package. Dataset-specific attribution and rights are documented separately in `docs/DATA_PROVENANCE_AND_REFERENCES.md`.

## Project documentation

| Document | Description |
|---|---|
| `docs/PROJECT_PROGRESS_REPORT.md` | Project status, completed analyses, validation findings and outstanding work |
| `docs/DATA_PROVENANCE_AND_REFERENCES.md` | Dataset inventory, source attribution, licensing status and references |
| `docs/height_model_transferability_and_sensitivity.md` | Supplementary height-model transferability and AGB sensitivity analysis |

## Important interpretation limits

- The unweighted mean of the 96 plot estimates is a descriptive plot-level statistic, not automatically a landscape-wide biomass estimate.
- Diameter-range overlap does not establish transferability of the reference height–diameter relationship to the study forests.
- The targeted sensitivity analysis does not independently validate the actual heights of the affected trees.
- Spatial agreement between plot coordinates and assigned polygons does not establish the ecological correctness of the underlying zone classification.
- Dataset provenance and redistribution permissions remain subject to the qualifications in the provenance register.

## Principal methodological references

Araza, A., de Bruin, S., & Herold, M. (2022). Plot-To-Map: an Open-Source R Workflow For Above-Ground Biomass Independent Validation. In *IGARSS 2022 – 2022 IEEE International Geoscience and Remote Sensing Symposium* (pp. 5575–5577). IEEE. https://doi.org/10.1109/IGARSS46834.2022.9884831

Araza, A., et al. (2022). A comprehensive framework for assessing the accuracy and uncertainty of global above-ground biomass maps. *Remote Sensing of Environment, 272*, 112917. https://doi.org/10.1016/j.rse.2022.112917

See the provenance register for the distinction between methodological references, upstream software and individual datasets.

<!-- PLOT_TO_MAP_DOCUMENTATION_LINKS -->
## Methodology and evidence documentation

- [Integrated methodology](docs/METHODOLOGY.md)
- [Plot-to-Map tutorial alignment and provenance notes](docs/PLOT2MAP_TUTORIAL_ALIGNMENT.md)
- [Data provenance and references](docs/DATA_PROVENANCE_AND_REFERENCES.md)
- [Phase 3–4 evidence synthesis](docs/phase5_evidence_consolidation/PHASE3_4_EVIDENCE_SYNTHESIS.md)
- [Claims and limitations register](docs/phase5_evidence_consolidation/CLAIMS_AND_LIMITATIONS_REGISTER.md)
- [Height-model transferability and sensitivity](docs/height_model_transferability_and_sensitivity.md)
- [Research findings](docs/RESEARCH_FINDINGS.md)

## Attribution and originality

This repository documents an independent educational replication and extension of the EO College Plot-to-Map tutorial. Original authors, instructors, software developers, data sources and the scope of independent contributions are acknowledged in [Attribution, Originality and Scope of Contribution](docs/ATTRIBUTION_AND_ORIGINALITY.md).
