# One row per individual. First half contains X, second half Y.
shape_only <- function(x) {
  norm <- sqrt(rowSums(x^2))
  stopifnot(all(is.finite(norm)), all(norm>0))
  x/norm
}

silhouette_mean <- function(d,group) {
  k <- max(group)
  counts <- tabulate(group,k)
  s <- vapply(1:k,function(j) rowSums(d[,group==j,drop=FALSE]),numeric(nrow(d)))
  i <- cbind(seq_along(group),group)
  own <- s[i]/pmax(1,counts[group]-1)
  s[i] <- Inf
  other <- apply(sweep(s,2,counts,"/"),1,min)
  mean(ifelse(counts[group]==1 | pmax(own,other)==0,0,
              (other-own)/pmax(own,other)))
}

adjusted_rand <- function(a,b) {
  m <- table(a,b)
  pairs <- function(z) sum(z*(z-1)/2)
  r <- pairs(rowSums(m))
  c0 <- pairs(colSums(m))
  expected <- r*c0/choose(sum(m),2)
  denom <- (r+c0)/2-expected
  if(denom==0) return(1)
  (pairs(m)-expected)/denom
}

assess <- function(x, repeats=100L, starts=50L) {
  stopifnot(ncol(x)%%2==0, all(is.finite(x)), nrow(x)>15)
  views <- list(Raw=x,Normalized=shape_only(x))
  set.seed(580)
  subsets <- replicate(repeats,sort(sample.int(nrow(x),floor(.8*nrow(x)))),simplify=FALSE)
  k <- 2:8
  labels <- list()
  fits <- list()
  for(name in names(views)) {
    v <- views[[name]]
    # Retain all nonzero dimensions of centered data via a Euclidean embedding.
    centered <- scale(v,center=TRUE,scale=FALSE)
    g <- eigen(tcrossprod(centered),symmetric=TRUE)
    coords <- sweep(g$vectors,2,sqrt(pmax(0,g$values)),"*")
    d <- as.matrix(dist(v))
    stopifnot(max(abs(as.matrix(dist(coords))-d)) < max(d)*1e-6)
    groups <- lapply(k,function(j) kmeans(coords,j,nstart=starts,iter.max=100)$cluster)
    sil <- vapply(groups,function(a) silhouette_mean(d,a),0)
    i <- which.max(sil)
    label <- groups[[i]]
    labels[[name]] <- label
    stability <- vapply(subsets,function(idx) {
      refit <- kmeans(coords[idx,],k[i],nstart=10,iter.max=100)
      adjusted_rand(label[idx],refit$cluster)
    },0)
    fits[[name]] <- list(scores=sil,k=k[i],sizes=sort(as.numeric(table(label))),
                         stability=unname(quantile(stability,c(.1,.5,.9))),
                         at_two=sort(as.numeric(table(groups[[1]]))))
    labels[[paste0(name,"2")]] <- groups[[1]]
  }
  list(n=nrow(x),days=ncol(x)/2,fits=fits,
       agreement=adjusted_rand(labels$Raw,labels$Normalized),
       common_k2=adjusted_rand(labels$Raw2,labels$Normalized2))
}
