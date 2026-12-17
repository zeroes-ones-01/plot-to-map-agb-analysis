# Data Provenance, Licensing and References Register

## 1. Purpose and scope

This register documents the data and software used or identified during the development of the plot-level above-ground biomass (AGB) estimation and spatial validation project.

It distinguishes:

1. Original input datasets.
2. Additional datasets distributed with the upstream Plot2Map source package.
3. Upstream software and methodological documentation.
4. Project-derived data and analytical outputs.
5. Academic references.

A reference to an upstream software repository does not, by itself, establish the original provider, licence or redistribution permissions of the datasets distributed with that software.

Where the original source or applicable terms have not been independently established, the status is recorded as unresolved. No dataset should be described as openly licensed or cleared for redistribution solely because it is present in an openly accessible software repository.

## 2. Upstream software and supplementary materials

| Item | Identified source | Role in this project | Status |
|---|---|---|---|
| Plot-to-Map repository URL supplied for this project | https://github.com/arnanaraza/PlotToMap | Upstream software and supplementary-material reference | Redirects to the current repository location |
| Current upstream repository | https://github.com/arnanaraza/Plot2Map | Software, documentation and methodological context | Public repository; repository identifies the Unlicense |
| Technical documentation | `Plot2Map_TechnicalDocumentation.pdf` in the upstream repository/package | Supplementary workflow documentation | Identified in source package |
| Upstream README | `README.md` in the upstream repository/package | Workflow description and methodological context | Identified in source package |
| Upstream source code | `main.R`, `scripts/` and associated repository files | Reference implementation | Identified in source repository |

The upstream repository is the appropriate software and supplementary-material reference. Its repository-level software licence should not be assumed to cover all third-party datasets bundled with the source package.

## 3. Primary input datasets

The following datasets were identified in the local Plot2Map source package and project data inventory.

| Dataset | Role | Local/source-package evidence | Provenance and licensing status |
|---|---|---|---|
| `SampleTree.csv` | Tree-level inventory records | Present in upstream source package and local project data | Source-package correspondence and file integrity checked; original provider and dataset-specific terms require verification |
| `SampleTreeXY.csv` | Tree coordinate records | Present in upstream source package and local project data | Source-package correspondence and file integrity checked; original provider and dataset-specific terms require verification |
| `SamplePlots.csv` | Plot-level information | Present in upstream source package and local project data | Source-package correspondence and file integrity checked; original provider and dataset-specific terms require verification |
| `eco_zone.shp` and associated shapefile components | Ecological-zone spatial data | Present in source package and multiple local copies | Components compared across copies; original provider, authoritative citation and redistribution terms remain unresolved |
| `world_region.shp` and associated shapefile components | Regional spatial data | Present in source package and multiple local copies | Components compared across copies; definitive source attribution and redistribution terms remain unresolved |

The local file-integrity checks establish correspondence between the compared copies. They do not establish the original data provider, accuracy, completeness, suitability or legal redistribution status.

### 3.1 Ecological-zone metadata

The `eco_zone.shp.xml` metadata file records a processing lineage involving the merging of `eco_zone` and `zz_eco25km_er`, followed by dissolution using `GEZ_TERM`.

The `world_region.shp.xml` metadata records a processing lineage involving buffering, erasing/merging and dissolution using `SUBREGION`.

These metadata records provide evidence of processing history but do not, on their own, conclusively establish the original publisher or applicable data licence.

Machine-specific file paths contained in source metadata should not be reproduced in public documentation.

## 4. Additional datasets identified in the upstream package

| Dataset | Identified role or context | Current project-use assessment | Provenance/licensing status |
|---|---|---|---|
| `GlobBiomass.Rdata` | Bundled biomass-related data | No direct static file reference identified in the inspected R scripts | Original source and terms unresolved |
| `GlobBiomass_25km.tif` | Bundled raster dataset | No direct static file reference identified in the inspected R scripts | Original source and terms unresolved |
| `rf1.RData` | Bundled R data object | No direct static file reference identified in the inspected R scripts | Original source and terms unresolved |
| `GR_Uniques.csv` | Bundled supplementary data | No direct static file reference identified in the inspected R scripts | Original source and terms unresolved |
| `GR_SD.csv` | Bundled supplementary data | No direct static file reference identified in the inspected R scripts | Original source and terms unresolved |
| `sd_plt.csv` | Bundled supplementary data | No direct static file reference identified in the inspected R scripts | Original source and terms unresolved |

The absence of a direct static reference does not prove that a file is unused. Dynamic references, indirect dependencies and interactive use may not be captured by a static text search.

## 5. Reference height–diameter data

The biomass workflow uses `NouraguesHD`, supplied with the R package `BIOMASS`.

| Item | Record |
|---|---|
| Dataset | `NouraguesHD` |
| Package | `BIOMASS` |
| Package version used | 2.2.7.1 |
| Role | Reference height–diameter data for tree-height modelling |
| Study-specific transferability | Not established by diameter-range overlap alone |

The dataset is a package-supplied reference dataset, not a set of locally measured heights from the 96 study plots. Its use and limitations are discussed in the supplementary height-model transferability and sensitivity report.

`NouraguesHD` is supplied by the `BIOMASS` R package and represents height–diameter reference data from two 1-ha forest plots at Nouragues, French Guiana. The underlying study is Réjou-Méchain et al. (2015), cited in Section 7. The package is the immediate source used by this project; the original study provides the underlying research attribution. The dataset-specific licence and any separate redistribution conditions have not been established. Its use here does not establish transferability of the reference relationship to the Western Ghats study plots.

## 6. Project-derived data and analytical outputs

The following outputs are derived within this project and should be distinguished from original source data.

| Output | Location | Description |
|---|---|---|
| Prepared tree data | `data/interim/plot_trees_with_wood_density.rds` | Retained tree records with taxonomic and wood-density processing |
| Plot-level biomass estimates | `data/interim/plot_level_biomass.rds` | Plot-level AGB estimates and Monte Carlo uncertainty summaries |
| Ecological-zone membership audit | `results/tables/plot_ecozone_membership_audit.csv` | Plot-to-polygon membership diagnostics |
| Ecological-zone boundary distances | `results/tables/ecozone_discrepancy_boundary_distances.csv` | Boundary-distance diagnostics for discrepancies |
| Ecological-zone discrepancy summary | `results/tables/ecozone_discrepancy_summary.csv` | Summary of ecological-zone comparison results |
| Height-model sensitivity outputs | `results/tables/height_model_sensitivity/` | Supplementary sensitivity tables |
| Height-model sensitivity report | `docs/height_model_transferability_and_sensitivity.md` | Methods, results and limitations of the supplementary analysis |
| Project progress report | `docs/PROJECT_PROGRESS_REPORT.md` | Project status and analytical record |

Derived outputs inherit relevant obligations from their source data and methods. Their creation within this project does not automatically remove restrictions applying to the original inputs.

## 7. Academic and methodological references

### 7.1 Plot-to-Map workflow

Araza, A., de Bruin, S., & Herold, M. (2022). Plot-To-Map: an Open-Source R Workflow For Above-Ground Biomass Independent Validation. In *IGARSS 2022 – 2022 IEEE International Geoscience and Remote Sensing Symposium* (pp. 5575–5577). IEEE.

https://doi.org/10.1109/IGARSS46834.2022.9884831

### 7.2 Above-ground biomass accuracy and uncertainty framework

Araza, A., et al. (2022). A comprehensive framework for assessing the accuracy and uncertainty of global above-ground biomass maps. *Remote Sensing of Environment, 272*, 112917.

https://doi.org/10.1016/j.rse.2022.112917


### 7.3 Nouragues height–diameter reference data

Réjou-Méchain, M., Tymen, B., Blanc, L., Fauset, S., Feldpausch, T. R., Monteagudo, A., Phillips, O. L., Richard, H., & Chave, J. (2015). Using repeated small-footprint LiDAR acquisitions to infer spatial and temporal variations of a high-biomass Neotropical forest. *Remote Sensing of Environment, 169*, 93–101.

https://doi.org/10.1016/j.rse.2015.08.001


## 8. Provenance and licensing limitations

The following matters remain unresolved:

1. Original provider, publication and dataset-specific terms for `SampleTree.csv`, `SampleTreeXY.csv` and `SamplePlots.csv`.
2. Original provider and redistribution terms for `eco_zone.shp` and its associated components.
3. Definitive source attribution and terms for `world_region.shp`.
4. Original providers and licences for the additional bundled biomass and supplementary datasets.
5. Whether any source-package redistribution terms apply separately to individual third-party datasets.
6. Complete acquisition records, including original download locations, acquisition dates and applicable licence versions.

The local acquisition record documents copied files but does not provide a complete original-provider and licence register.

## 9. Publication and redistribution guidance

Until the outstanding provenance questions have been resolved:

- Cite the Plot2Map software repository and relevant academic publications when describing the upstream workflow.
- Attribute the upstream software separately from the individual datasets.
- Do not state that all bundled data are covered by the upstream Unlicense.
- Do not redistribute ecological-zone datasets or other third-party inputs on the basis of the software licence alone.
- Do not publish machine-specific metadata paths, local directory structures or incidental debugging files.
- Clearly distinguish original inputs, processed data, derived results and supplementary analytical outputs.
- Retain the source package and local datasets for research continuity while their provenance and terms are investigated.

## 10. Recommended outstanding actions

- [ ] Identify the original provider and citation for each primary inventory dataset.
- [ ] Establish the original source and licence for the ecological-zone datasets.
- [ ] Verify the source and terms of `world_region`.
- [ ] Identify the original providers of the additional bundled datasets.
- [x] Verified the BIOMASS package documentation and underlying Réjou-Méchain et al. (2015) attribution. Dataset-specific licensing and redistribution terms remain unresolved.
- [ ] Record acquisition dates, source URLs and licence versions where available.
- [ ] Decide which data and derived outputs can lawfully be included in public supplementary materials.
- [ ] Review the final bibliography against publisher and package records.

## EO College tutorial data access and attribution

The Plot-to-Map tutorial materials used in this project were accessed through the EO College *Land in Focus – Forest Ecosystems* course.

Course page:
https://eo-college.org/courses/forest-monitoring/

EO College-provided University of Jena data resource:
https://cloud.uni-jena.de/s/wHR4Mk8ENZeXrDk

The course identifies Martin Herold, Alvaro Lau Sarmiento and Arnan Araza, with assistance from Sarah Carter, as contributors to the Biomass Estimation lessons.

This resource is recorded as the tutorial-data access location. It does not independently establish the original custodian, dataset-specific licence, or redistribution permissions for every file. File-level provenance and licensing should be established before redistributing the corresponding materials.

The project is an independent educational replication and extension of the tutorial, not the original development of the Plot-to-Map workflow or its supplied datasets. See `docs/ATTRIBUTION_AND_ORIGINALITY.md`.
