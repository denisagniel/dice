set.seed(20261203); cs<-c(1.5,1,.5); coh<-c(5,7,9); sig<-2.5
pInf<-function(a) 1/(1+rowSums(exp(outer(a,cs))))
psiFun<-function(sig,L){ag<-seq(-12*sig-5,12*sig+5,length.out=6001);pr<-dnorm(ag/sig)*pInf(ag);mg<-seq(-25,25,by=.01)
 lw<-outer(mg,ag,function(m,a)-L*(m-a)^2/2);lw<-lw-apply(lw,1,max);W<-exp(lw)*rep(pr,each=length(mg))
 approxfun(mg,drop(W%*%ag)/rowSums(W),rule=2)}
ps<-list(psiFun(sig,1),psiFun(sig,2)); acc<-list()
for(r in 1:8){n<-2e6;a<-rnorm(n,0,sig);P<-cbind(exp(outer(a,cs)),1);P<-P/rowSums(P);u<-runif(n)
 G<-c(coh,Inf)[1+(u>P[,1])+(u>P[,1]+P[,2])+(u>P[,1]+P[,2]+P[,3])];Yt<-a+matrix(rnorm(n*10),n)
 for(g in coh)for(L in 1:2){B<-G==g
  d<-(Yt[B,g]-ps[[L]](rowMeans(Yt[B,(g-L):(g-1),drop=FALSE])))-(Yt[B,g-1]-ps[[L]](rowMeans(Yt[B,(g-L-1):(g-2),drop=FALSE])))
  k<-paste0("g",g,"L",L);acc[[k]]<-c(acc[[k]],d)}}
res<-t(sapply(acc,function(x)c(n1=length(x),gap=mean(x),se=sd(x)/sqrt(length(x)))));print(cbind(res,z=res[,2]/res[,3]))
