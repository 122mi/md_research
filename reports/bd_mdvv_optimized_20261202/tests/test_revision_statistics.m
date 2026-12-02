function results=test_revision_statistics()
  root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');
  results=struct('free',{{}},'harmonic',{{}},'ideal_measures',{{}});h=.025;N=10000;n=400;kT=.8;mass=1.5;
  ghvals=[.0175 .1 .5 1 2];schemes={'boundary','twohalf','twohalf_merged'};
  for j=1:numel(ghvals)
    gh=ghvals(j);gamma=gh/h;c=exp(-gh);lag=(1:n-1)';target=h*h*kT/mass*(n+2*sum((n-lag).*c.^lag));
    for mode=1:3
      old=randn('state');randn('state',81000+j);v=sqrt(kT/mass)*randn(N,3);randn('state',old);
      [s,cfg]=bd_init(zeros(N,3),v,[100 100 100],struct('m',mass*ones(N,1),'dt',h,'gamma',gamma,'kT',kT,'particle_seed',81500+10*j+mode));
      s=bd_advance(s,cfg,n,schemes{mode});measured=mean(s.q(:).^2);SE=target*sqrt(2/(3*N));score=abs(measured-target)/SE;
      D=kT/(mass*gamma);Dh=kT/mass*h/2/tanh(gh/2);assert(score<5);
      item=struct('gamma_h',gh,'scheme',schemes{mode},'N',N,'steps',n,'measured_MSD',measured,'discrete_target',target,'SE',SE,'z',score,'D',D,'Dh',Dh,'diffusion_bias',Dh/D-1,'diffusion_within_1percent',Dh/D-1<.01);
      results.free{end+1}=item;fprintf('FREE gh%g %s z%.4g D_bias%.5g\n',gh,schemes{mode},score,item.diffusion_bias);
    end
  end
  % Independent Lyapunov targets, actual complete physical endpoint states.
  hs=[.1 .05 .025];gamma=.7;k=2;Nd=20000;
  for h=hs
    for mode=1:3
      c=exp(-gamma*h);a=1-h*h*k/(2*mass);b=-h*k/mass*(1-h*h*k/(4*mass));
      if mode==1,A=[a h*c;b a*c];g=sqrt((1-c*c)*kT/mass)*[h;a];Q=g*g';
      else,ch=sqrt(c);A=[a h*ch;ch*b a*c];Q=(1-c)*kT/mass*([h;ch*a]*[h ch*a]+[0;1]*[0 1]);end
      S=reshape((eye(4)-kron(A,A))\Q(:),2,2);
      old=randn('state');randn('state',81700+mode);X=randn(3*Nd,2)*chol(S);randn('state',old);
      [s,cfg]=bd_init(reshape(X(:,1),Nd,3),reshape(X(:,2),Nd,3),[100 100 100],struct('m',mass*ones(Nd,1),'dt',h,'gamma',gamma,'kT',kT,'potential',struct('type','harmonic','k',k),'particle_seed',81800+mode));
      s=bd_advance(s,cfg,100,schemes{mode});emp=cov([s.q(:) s.v(:)]);SE=sqrt((diag(S)*diag(S)'+S.^2)/(3*Nd-1));z=abs(emp-S)./SE;assert(max(z(:))<5);
      item=struct('h',h,'scheme',schemes{mode},'target_covariance',S,'measured_covariance',emp,'max_z',max(z(:)),'q_bias',S(1,1)/(kT/k)-1);
      results.harmonic{end+1}=item;fprintf('HARM h%g %s maxz%.4g qbias%.6g\n',h,schemes{mode},max(z(:)),item.q_bias);
    end
  end
  % Pressure-only ensemble: exact continuum Gamma moments distinguish measures.
  G=8;M=10000;h=.005;steps=2000;
  for measure={'full','translation_quotient'}
    nu=G-double(strcmp(measure{1},'translation_quotient'));shape=nu+1;
    old=randn('state');randn('state',81901);x=sqrt(-10*sum(log(max(realmin,.5*erfc(-randn(M,shape)/sqrt(2)))),2));
    randn('state',81902);
    for t=1:steps,x=x+10*x/2.*(nu./x.^2-.1+1./(2*x.^2))*h+sqrt(10*h/2)*randn(M,1);assert(all(x>0));end
    randn('state',old);V=x.^2;want=shape*10;SE=sqrt(shape*100/M);score=abs(mean(V)-want)/SE;assert(score<5);
    item=struct('measure',measure{1},'nu',nu,'mean',mean(V),'target',want,'variance',var(V),'variance_target',shape*100,'independent_ensembles',M,'h',h,'steps',steps,'z',score,'role','independent vectorized SDE pressure check; delivered pressure map separately covered by module tests');
    results.ideal_measures{end+1}=item;fprintf('IDEAL %s mean%.6g target%g z%.4g\n',measure{1},mean(V),want,score);
  end
  f=fopen(fullfile(out,'revision-statistics.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);save(fullfile(out,'revision-statistics.mat'),'results');
end
