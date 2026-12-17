# Source-Data Provenance Register

**Evidence cut-off:** 17 December 2026

## 1. Purpose

This register distinguishes documented source information from inferred associations and unresolved provenance. A processing history is not equivalent to original-source attribution.

## 2. Dataset register

| Dataset | Known information | Unresolved information |
|---|---|---|
| `SampleTree.csv` | Tutorial tree-level dataset; 61,965 records; selected analysis uses DBH >= 10 cm | Original custodian, survey protocol, field measurement accuracy and complete publication citation |
| `SampleTreeXY.csv` | 61,965 records; coordinates joined to tree records using `id`; tutorial identifies Indian research plots | Coordinate acquisition method, positional accuracy, independent location verification and original custodian |
| `SamplePlots.csv` | Separate plot-level dataset used in the tutorial's validation demonstration | Whether it corresponds to the 96 tree-derived plots |
| `eco_zone.shp` | WGS84; metadata records merge and dissolve processing on 9 April 2020; dissolve field `GEZ_TERM` | Original publisher, exact input datasets and releases, licence and complete lineage |
| `world_region.shp` | WGS84; metadata records buffer, erase, merge and dissolve processing on 9 April 2020; dissolve field `SUBREGION` | Original publisher, exact input dataset and release, licence and complete lineage |

## 3. Ecological-zone layer processing history

The metadata for `eco_zone.shp` records:

1. ArcGIS Desktop 10.1 Merge of `eco_zone` and `zz_eco25km_er` into `eco_zone1`.
2. Dissolve of `eco_zone1` by `GEZ_TERM` into `eco_zone2`.
3. Metadata item name `eco_zone2`.
4. Original recorded network path: `\\DESKTOP-9SMJKBE\D$\BiomassCCI_2019\data\eco_zone2.shp`.
5. Coordinate reference system: GCS_WGS_1984 / EPSG:4326.

The `GEZ_TERM` terminology is consistent with the FAO Global Ecological Zone framework. This association does not identify the exact original geometry source or release.

## 4. World-region layer processing history

The metadata for `world_region.shp` records:

1. An outward-only buffer of 0.25 decimal degrees.
2. Erase of the original `world_region` from the buffered layer.
3. Merge of the buffer remainder with the original layer.
4. Dissolve by `SUBREGION`.
5. Metadata item name `world_region2`.
6. Original recorded network path: `\\DESKTOP-9SMJKBE\D$\BiomassCCI_2019\data\world_region2.shp`.
7. Coordinate reference system: GCS_WGS_1984 / EPSG:4326.

The layer must be described as derived through the documented processing chain. Its original publisher should not be asserted without independent evidence.

## 5. Literature references

The relevant peer-reviewed publication is:

Araza, A., de Bruin, S., Herold, M., et al. (2022). A comprehensive framework for assessing the accuracy and uncertainty of global above-ground biomass maps. *Remote Sensing of Environment*, 272, 112917. https://doi.org/10.1016/j.rse.2022.112917

A related Plot-to-Map conference publication is:

Araza, A., de Bruin, S., and Herold, M. (2022). Plot-To-Map: an Open-Source R Workflow For Above-Ground Biomass Independent Validation. *IGARSS 2022*, 5575–5577. https://doi.org/10.1109/IGARSS46834.2022.9884831

These publications provide scholarly context for the workflow. They do not, by themselves, establish the provenance of the particular spatial files distributed with the tutorial.

## 6. Provenance reporting rules

- Describe documented processing operations as metadata-derived facts.
- Describe FAO terminology as framework consistency, not proof of exact source release.
- Do not attribute `world_region.shp` to a specific publisher without evidence.
- Do not infer plot-coordinate accuracy from decimal precision.
- Do not assume `SamplePlots.csv` matches the selected 96 tree-derived plots.
- Record missing licence and attribution information as unresolved.
- Preserve original source files and metadata unchanged.

## 7. Recommended future evidence

If source attribution becomes necessary, seek the original tutorial authors' dataset references, original data-provider records, archived source packages or an authoritative data custodian statement. Do not replace the current datasets merely because their provenance documentation is incomplete.
## EO College tutorial data access and attribution

The Plot-to-Map tutorial materials used in this project were accessed through the EO College Land in Focus – Forest Ecosystems course.

Course page:
https://eo-college.org/courses/forest-monitoring/

EO College-provided University of Jena data resource:
https://cloud.uni-jena.de/s/wHR4Mk8ENZeXrDk

The course identifies Martin Herold, Alvaro Lau Sarmiento and Arnan Araza, with assistance from Sarah Carter, as contributors to the Biomass Estimation lessons.

This resource is recorded as the tutorial-data access location. It does not independently establish the original custodian, dataset-specific licence, or redistribution permissions for every file. File-level provenance and licensing should be established before redistributing the corresponding materials.

This project is an independent educational replication and extension of the tutorial, not the original development of the Plot-to-Map workflow or its supplied datasets. See `docs/ATTRIBUTION_AND_ORIGINALITY.md`.
