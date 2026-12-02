function [state,cfg,meta]=revision_fixture(kind,C,COM,NPT,h,seed)
% Frozen reference fixtures, not a production preprocessor.
  centers=[];for i=0:1,for j=0:1,for k=0:1,centers(end+1,:)=[1.1+2.2*i 1.1+2.2*j 1.1+2.2*k];end;end;end
  p=struct('type','lj','epsilon',.3,'sigma',.5,'rc',1);G=8;b=zeros(0,3);
  if strcmp(kind,'triatomic')
    G=4;centers=centers([1 4 5 8],:);q=zeros(12,3);m=repmat([1;.2;1],G,1);mol=kron((1:G)',ones(3,1));
    for g=1:G,ix=3*g-2:3*g;q(ix,:)=centers(g,:)+[-.4 0 0;0 0 0;0 .4 0];b=[b;ix(1) ix(2) .4;ix(2) ix(3) .4];end
    p.epsilon=.1;p.sigma=.3;p.rc=.6;C=1;
  elseif C
    q=zeros(16,3);m=ones(16,1);mol=kron((1:G)',ones(2,1));
    for g=1:G,ix=2*g-1:2*g;q(ix,:)=centers(g,:)+[-.2 0 0;.2 0 0];b=[b;ix .4];end
  else,q=centers;m=ones(G,1);mol=(1:G)';end
  raw=struct('m',m,'bonds',b,'mol',mol,'dt',h,'kT',1,'gamma',1, ...
    'com',logical(COM),'recenter',logical(COM),'pressure',logical(NPT), ...
    'pressure_measure','full','kappa',10,'P0',.1,'particle_seed',seed,'pressure_seed',seed+10000,'potential',p);
  [state,cfg]=bd_init(q,zeros(size(q)),[4.4 4.4 4.4],raw);
  meta=struct('kind',kind,'C',C,'COM',COM,'NPT',NPT,'G',G,'N',size(q,1),'q',q,'H',[4.4 4.4 4.4], ...
    'bonds',b,'mol',mol,'m',m,'potential',p,'kT',1,'P0',.1,'gamma',1,'kappa',10,'dt',h,'seed',seed,'measure','full');
end
