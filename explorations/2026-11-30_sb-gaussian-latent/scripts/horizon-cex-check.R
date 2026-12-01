set.seed(20261201); rho<-.5; q1<-3/4; q0<-1/4
m<-function(d,q) q*exp(d-.5)/(q*exp(d-.5)+1-q); f1<-function(d) q1*dnorm(d-1)+(1-q1)*dnorm(d)
beta<-integrate(function(d)(m(d,q1)-m(d,q0))*f1(d),-15,16,rel.tol=1e-12)$value; print(c(beta,rho*(1-rho)*beta))
fitTheta<-function(D,Y,B,w=.05){bin<-floor(D/w);c0<-B==0;key<-bin[c0];d<-D[c0];y<-Y[c0]
 md<-tapply(d,key,mean);my<-tapply(y,key,mean);nn<-tapply(d,key,length);vd<-tapply(d^2,key,mean)-md^2;cv<-tapply(d*y,key,mean)-md*my
 sl<-ifelse(nn>5&vd>0,cv/vd,0);k<-as.character(bin[!c0]);ok<-k%in%names(my)
 mean(Y[!c0][ok])-mean(my[k[ok]]+sl[k[ok]]*(D[!c0][ok]-md[k[ok]]))}
n<-4e6; res<-replicate(5,{a<-rbinom(n,1,.5);B<-rbinom(n,1,1/4+a/2);s<-sqrt(1-rho^2)
 em2<-rnorm(n);em1<-rho*em2+s*rnorm(n);e0<-rho*em1+s*rnorm(n);e1<-rho*e0+s*rnorm(n)
 po<-fitTheta(a+em1,a+e1,B);pr<-fitTheta(a+em2,a+em1,B);pg<-fitTheta(a+em1,a+e0,B)
 c(post=po,pre=pr,gap=po-pr,gap_tg=pg-pr)})
print(round(rbind(mean=rowMeans(res),se=apply(res,1,sd)/sqrt(5)),5))
