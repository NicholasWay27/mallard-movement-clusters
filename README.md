# Two clusters, different birds

Clustering 117 mallards by annual movement gave me two groups. After I rescaled the paths, the best fit still had two groups. **The memberships barely agreed.** The adjusted Rand index was 0.084, and a nearly even split of 57 and 60 became a split of 22 and 95.

![Silhouette peaks at two clusters with values 0.312 using raw displacement and 0.358 after normalization.](figure.svg)

| Representation | Mean silhouette at k = 2 | Groups | Median refit agreement | 10th percentile |
|---|---:|---:|---:|---:|
| Original displacement | 0.312 | 57 / 60 | 1.000 | 0.834 |
| Unit-length vector | 0.358 | 22 / 95 | 1.000 | 0.948 |

## What counts as a similar path?

In my Penn State STAT 580 analysis I clustered displacement paths. In this extension I compared two ways of defining similarity. Each bird contributes 365 daily X displacements followed by 365 daily Y displacements, starting at zero.

- **Original units** keep magnitude in the distance calculation. Two birds following similarly shaped paths can end up far apart.
- **Unit length** divides all 730 values for a bird by a single Euclidean norm. This preserves relative shape, direction and timing while removing overall scale. A seasonal shift can still separate two otherwise similar paths.

I tried 2–8 groups with k-means and 50 starts per candidate (seed 580). I chose the highest average silhouette for each representation. For faster refits, the code uses a lower-dimensional embedding and checks that pairwise distances agree with the original representation.

## A repeatable split can depend on a modeling choice

I drew 100 subsets of 93 birds without replacement and used the same subsets for both representations. For each subset I refitted the chosen number of clusters with ten starts and compared labels on the shared birds. The adjusted Rand index accounts for chance agreement and ignores label names.

The median agreement of 1.000 across refits within each representation tells me the split is repeatable **given the chosen scale and cluster count**. The cross-scale agreement of 0.084 answers a different question. Before interpreting these groups biologically, I’d decide whether the study cares about movement magnitude. Modest separation, unequal group sizes, time alignment and dependence between birds also matter.

## Reproduce

Tested offline with R 4.5.3 and standard R packages. The renv lockfile records the environment. Run both commands from the repository root to regenerate the chart and report and run the tests.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests.R
```

[summary.R](summary.R) contains aggregate diagnostics only. The public build verifies the selection and regenerates the comparison. Tests also run the full clustering procedure on synthetic data. Only an authorized analyst can reproduce individual fits. For that audit, stream a headerless 117 by 730 numeric CSV into `Rscript --vanilla prepare.R check.R` outside version control. The output is limited to aggregate statistics. Never commit telemetry, individual assignments or coordinates.

## Data and role

The course object was labeled `mallardXY`. I extended the clustering study with the scale comparison and refit checks, using AI assistance for the R implementation. The original study, field dates and telemetry terms are unverified. The public files contain aggregate results and synthetic tests.
