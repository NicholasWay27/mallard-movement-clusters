# Do movement clusters survive a change in scale?

If total movement varies across birds, does clustering capture how far they move or the shape of their annual paths?

**Both representations favor two clusters, but they group the birds differently.** Group sizes shift from 57 and 60 to 22 and 95. The adjusted Rand index between the two partitions is only **0.084**. I would define whether overall movement magnitude matters before assigning biological meaning to these labels.

![Silhouette peaks at two clusters with values 0.312 using raw displacement and 0.358 after normalization.](figure.svg)

| Representation | Mean silhouette at k = 2 | Groups | Median refit agreement | 10th percentile |
|---|---:|---:|---:|---:|
| Original displacement | 0.312 | 57 / 60 | 1.000 | 0.834 |
| Unit-length vector | 0.358 | 22 / 95 | 1.000 | 0.948 |

## Two distinct stability questions

Each observation is one bird with 365 daily X displacements followed by 365 daily Y displacements. The 117 complete vectors begin at zero. The raw analysis reproduces the course summary. The second divides each entire vector by its Euclidean norm. This removes differences in overall scale and preserves relative shape, direction and timing. It does not align shifted seasons.

Within each representation I tested k-means with 2–8 clusters, 50 starts per k and seed 580. A full Euclidean embedding reduces the dimension for refitting. The code checks that all pairwise distances are preserved. The highest average silhouette selects k separately in each view.

To check stability within a view, refit the selected k on 100 random subsets of 93 birds without replacement, using ten starts. Compare assignments on shared birds by adjusted Rand index, which ignores arbitrary label permutations. The same subsets are used for both views. An index near one means nearly identical memberships. Zero corresponds to expected agreement under random labeling with fixed group sizes.

The high median agreement within views contrasts with little agreement between views. These are descriptive checks conditional on the chosen k. The separation is modest, and uneven group sizes, calendar alignment and dependence between birds may influence results. The analysis cannot establish distinct biological populations.

## Reproduce

Run `Rscript --vanilla run.R` followed by `Rscript --vanilla tests.R` from the repository root. Tested with R 4.5.3. Only standard R packages are used. The local renv lockfile records the environment. The build runs offline and regenerates the chart and numerical report.

[summary.R](summary.R) contains aggregate diagnostics only. The public build verifies the selection and regenerates the comparison. Tests also run the full clustering procedure on synthetic data. Only an authorized analyst can reproduce individual fits. For that audit, stream a headerless 117 by 730 numeric CSV into `Rscript --vanilla prepare.R check.R` outside version control. The output is limited to aggregate statistics. Never commit telemetry, individual assignments or coordinates.

## Source and contribution

This AI-assisted reconstruction extends my Penn State STAT 580 clustering coursework. The original course object was labeled mallardXY. The scale comparison and subsampling analysis are new. The source study, field dates and telemetry reuse rights remain unverified. Only aggregate summaries are proposed for sharing.
