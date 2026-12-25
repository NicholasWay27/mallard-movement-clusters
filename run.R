source("analysis.R")
source("figure.R")
s <- dget("summary.R")
a <- s$fits$Raw
b <- s$fits$Normalized
vals <- data.frame(k=2:8,raw=a$scores,normalized=b$scores)
writeLines(c("# Movement sensitivity","", "```",capture.output(print(vals,digits=5,row.names=FALSE)),
             "Adjusted Rand index at fixed k=2", sprintf("%.4f",s$common_k2),
             "Refit agreement at selected k (10th, median and 90th percentiles)",
             paste("Raw",paste(round(a$stability,3),collapse=" ")),
             paste("Normalized",paste(round(b$stability,3),collapse=" ")), "```"), "results.md")
chart("Both views favor two groups, but membership shifts",
      "Mean silhouette by cluster count. Larger values indicate better separation.", {
  y <- function(v) 346-550*v
  for(t in seq(0,.4,.1)){
    seg(98,y(t),749,y(t))
    lab(77,y(t)+5,sprintf("%.1f",t),17,grey,"end")
  }
  xx <- 113+103*(0:6)
  for(i in 1:7) lab(xx[i],380,i+1,17,ink,"middle")
  for(j in 1:2){
    yy <- y(vals[[j+1]])
    col <- c(teal,rust)[j]
    for(i in 1:6) seg(xx[i],yy[i],xx[i+1],yy[i+1],col,3)
    for(i in 1:7) dot(xx[i],yy[i],col)
    lab(752,yy[7]+6,c("Raw","Normalized")[j],18,col,bold=TRUE)
  }
}, "117 birds. The adjusted Rand index between the two selected partitions is 0.084.")
