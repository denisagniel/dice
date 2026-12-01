phi<-0.5; delta<-c(0.2,0.8); Om<-diag(2); Sig<-matrix(c(1,phi,phi,1),2); b<-solve(Sig,c(phi^2,phi))
th<-function(f){o<-lapply(0:1,function(s){Z<-if(s==1)cbind(1,f[2:3]) else cbind(1,f[1:2]); z<-c(1,if(s==1)f[4] else f[3])
 cs<-z-drop(t(Z)%*%b); M<-t(Z)%*%solve(Sig)%*%Z; d<-solve(diag(2)+Om%*%M,delta); list(c=cs,M=M,d=d,th=sum(cs*d))})
 dd<-solve(diag(2)+Om%*%o[[2]]$M)%*%Om%*%(o[[1]]$M-o[[2]]$M)%*%solve(diag(2)+Om%*%o[[1]]$M,delta)
 c(theta1=o[[2]]$th,theta0=o[[1]]$th,gap=o[[2]]$th-o[[1]]$th,decomp=sum((o[[2]]$c-o[[1]]$c)*o[[2]]$d)+sum(o[[1]]$c*dd))}
print(round(t(sapply(list(exact=c(0,1,0,-.5),neg_c=c(0,1,0,-.2),neg_M=c(.5,1,0,-.5)),th)),4))
