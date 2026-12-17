# Attribution, Originality and Scope of Contribution

## 1. Nature of this project

This repository documents an independent replication and extension of the Plot-to-Map above-ground biomass (AGB) tutorial provided through the EO College *Land in Focus – Forest Ecosystems* course.

The original Plot-to-Map workflow, its instructional materials and associated tutorial datasets are not my original work. They were developed and provided by the respective authors, instructors and data contributors acknowledged below.

I undertook this project as a course-based practical exercise, choosing to reproduce and examine the tutorial's analytical approach independently. This repository should therefore be understood as an educational replication and methodological extension, rather than the original development of an entirely new biomass-validation framework.

## 2. Acknowledgement of the original work

The project acknowledges:

- **EO College** for providing the *Land in Focus – Forest Ecosystems* course and Plot-to-Map tutorial materials.
- **Martin Herold, Alvaro Lau Sarmiento and Arnan Araza**, with assistance from **Sarah Carter**, for their contributions to the course's Biomass Estimation lessons.
- **Arnan Araza, Sytze de Bruin and Martin Herold** for the published Plot-to-Map research framework.
- **Arnan Araza and Sytze de Bruin** for the upstream Plot2Map software repository.
- **The original data providers and custodians** for the datasets and spatial information incorporated into the course materials.
- **The developers and maintainers of the R packages and other software** used in this replication, including the BIOMASS package.

The tutorial data were made available through the EO College-provided University of Jena cloud resource:

https://cloud.uni-jena.de/s/wHR4Mk8ENZeXrDk

The EO College course is available at:

https://eo-college.org/courses/forest-monitoring/

The upstream Plot2Map software repository is available at:

https://github.com/arnanaraza/Plot2Map

## 3. Independent work undertaken in this replication

My contribution consists of independently implementing, executing, documenting and examining the course exercise, including:

- Preparing and processing the tutorial tree-inventory and spatial inputs.
- Reproducing plot-level above-ground biomass estimates for the 96 study plots.
- Examining the transferability of the NouraguesHD height-diameter model to the study-tree diameter distribution.
- Conducting additional height-model sensitivity analyses for trees exceeding the reference model's maximum diameter.
- Examining ecological-zone classification differences between inherited plot labels and polygon-derived classifications.
- Conducting coordinate-perturbation and spatial-classification robustness assessments.
- Reconciling analytical outputs, documenting methodological decisions and recording limitations.

These activities represent my implementation, replication, diagnostics and additional analyses. They do not transfer authorship of the original tutorial, workflow, software or third-party datasets to me.

## 4. Distinction between original and independently produced material

The original course materials, upstream software and third-party datasets remain attributable to their respective authors, developers and custodians.

The scripts developed or adapted for this repository, the execution of the analyses, the resulting project-specific diagnostics and the documentation of the replication represent my work, subject to the attribution and licensing obligations of incorporated third-party material.

This repository does not claim ownership of the original Plot-to-Map framework or the tutorial datasets.

## 5. Licensing and data availability

The presence of a dataset in an educational download resource does not, by itself, establish a licence permitting unrestricted redistribution.

The original software licence must not be assumed to cover third-party datasets, spatial layers or other materials distributed alongside the software.

Third-party materials are attributed to their respective sources. Their redistribution is governed by the applicable dataset-specific terms and licences. Materials for which redistribution permissions have not been established are not republished in this repository.

Users should consult the original EO College course, the tutorial download resource and the upstream software repository when obtaining the original materials.

## 6. Academic integrity

This repository is an independently conducted educational replication of an existing practical workflow. It is not presented as the original development of Plot-to-Map or as an independent invention of the underlying biomass-estimation methodology.

All claims about the project's contribution are limited to the implementation, replication, additional diagnostics and analyses documented in this repository.

## 7. Key references

Araza, A., de Bruin, S., & Herold, M. (2022). Plot-To-Map: an Open-Source R Workflow for Above-Ground Biomass Independent Validation. *IGARSS 2022*, 5575–5577. https://doi.org/10.1109/IGARSS46834.2022.9884831

Araza, A., & de Bruin, S. Plot2Map [R software repository]. https://github.com/arnanaraza/Plot2Map

EO College. Land in Focus – Forest Ecosystems. https://eo-college.org/courses/forest-monitoring/
