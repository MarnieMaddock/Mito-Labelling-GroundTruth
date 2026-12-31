# Mitochondrial Morphology Annotation for Ground Truth Dataset Generation

[![DOI](https://zenodo.org/badge/github/1517936404.svg)](https://doi.org/10.5281/zenodo.25820895)

A semi-automated Fiji/ImageJ macro for manual mitochondrial morphology annotation and ground-truth dataset generation from segmented mitochondrial images.

The macro sequentially displays and magnifies individual mitochondrial objects, prompts the annotator to assign a morphology class, and exports annotations alongside quantitative geometric measurements for downstream analysis.

## Features

- Automated mitochondrial object identification.
- Mitochondrial skeletonisation and particle analysis.
- Sequential display and magnification of individual mitochondria.
- Manual morphology classification by user.
- Option to leave ambiguous objects unlabelled.
- Annotator-specific CSV output files.

## Requirements

- [Fiji/ImageJ](https://imagej.net/software/fiji/)
- [Analyze Skeleton (2D/3D)](https://imagej.net/plugins/analyze-skeleton/)
- Segmented 2D binary/thresholded mitochondrial images (white foreground on a black background). This macro does not threshold mitochondria automatically. Use your preferred pre-processing, thresholding/binary steps prior to running.

## Usage

1. Download the `Mito-Labelling-GroundTruth.ijm` macro file.
2. Open a segmented binary mitochondrial image in Fiji.
3. Run the macro via **Plugins > Macros > Run**. Find the downloaded macro and open it.
4. Enter your name or annotator identifier (if multiple annotators will be used).
5. Assign a morphology class to each displayed mitochondrial object.
6. Leave the annotation field blank if the morphology cannot be confidently classified.
7. Select an output directory to save the results.

## Morphology Classes

| Label | Morphology |
|-------|------------|
| `p` | Punctate |
| `s` | Swollen |
| `r` | Rod |
| `n` | Network |
| Blank | Unclassified |

Morphology classes are assigned manually without predefined quantitative thresholds. These categories can be adapted for your own analyses.

## Output

Results are exported as a CSV file containing geometric measurements and manual morphology annotations, using the following naming convention:

`Annotate_Results_<Annotator>_<ImageName>.csv`

Measurements include:

- Area and perimeter
- Centroid and centre of mass
- Bounding rectangle dimensions
- Ellipse fitting parameters
- Circularity, aspect ratio, roundness and solidity
- Feret diameter measurements
- Manually assigned morphology class (`Morphology`)

## Important Notes

- Annotation quality depends on segmentation accuracy and annotator expertise.
- Verify correspondence between displayed mitochondrial objects and exported particle measurements.

## Research Applications

This macro was developed to generate ground-truth mitochondrial morphology datasets from human dermal fibroblasts and stem cell-derived sensory neurons for supervised machine learning-based morphology classification.


## Feedback

Questions, bug reports and suggestions are welcome through GitHub Issues.

## Citation

Image analysis was performed using a custom Fiji/ImageJ macro (Maddock, 2026), with source code and documentation available on GitHub and the archived software available through Zenodo https://doi.org/10.5281/zenodo.25820895
