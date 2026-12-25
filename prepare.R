# Accept authorized numeric displacement vectors over standard input only.
source("analysis.R")
out <- commandArgs(TRUE)[1]
stopifnot(!is.na(out),!file.exists(out))
x <- as.matrix(read.csv(file("stdin"),header=FALSE))
stopifnot(identical(dim(x),c(117L,730L)),all(is.finite(x)),all(x[,c(1,366)]==0))
s <- assess(x)
writeLines(trimws(capture.output(dput(s,control="all")),which="right"),out)
