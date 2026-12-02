function result=test_native_linear(kind)
% Actual delivered .m execution, matching native free/spring-self parameters.
% Harmonic q is displacement from each native spring anchor; periodic image
% bookkeeping leaves that relative unwrapped coordinate unchanged.
  root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','lammps');native=fullfile(fileparts(root),'bd_mdvv_underdamped_20261201','evidence','lammps');addpath(fullfile(root,'matlab'));
  seed=62527; N=256; dt=.005; warm=20000;
  cfg=struct('m',ones(N,1),'dt',dt,'gamma',1,'kT',1,'particle_seed',seed,'pressure_seed',seed+1);
  if strcmp(kind,'harmonic'),cfg.potential=struct('type','harmonic','k',1);steps=400000;
  else,assert(strcmp(kind,'free'));steps=200000;end
  caller=randn('state');randn('state',62526);v=randn(N,3);randn('state',caller);
  [s,cfg]=bd_init(zeros(N,3),v,[200 200 200],cfg);
  for k=1:warm,s=bd_step(s,cfg);end
  origin=s.q;samples=zeros(steps/10,2);row=0;start=tic;
  for k=1:steps
    s=bd_step(s,cfg);
    if mod(k,10)==0
      row=row+1;
      if strcmp(kind,'harmonic'),samples(row,:)=[s.U,sum(sum(s.v.^2))/2];
      else,dr=s.q-origin;samples(row,:)=[k*dt,mean(sum(dr.^2,2))];end
    end
  end
  if strcmp(kind,'free')
    t=steps*dt;target=6*(t-1+exp(-t));SE=target*sqrt(2/(3*N));
    native=dlmread(fullfile(native,'free-msd.stats'),'',2,0);nativeMSD=native(end,2);
    checks=struct('analytic',abs(samples(end,2)-target)<5*SE, ...
      'native',abs(samples(end,2)-nativeMSD)<5*sqrt(2)*SE);
    result=struct('kind',kind,'seed',seed,'N',N,'dt',dt,'warm',warm,'steps',steps, ...
      'target',target,'estimate',samples(end,2),'SE',SE,'native_estimate',nativeMSD, ...
      'checks',checks,'match','continuum inertial Langevin; uniform native versus Gaussian OU noise, independent streams');
  else
    natdata=dlmread(fullfile(native,'harmonic.stats'),'',2,0);a=stats(samples);b=stats(natdata(:,2:3));target=[384 384];
    checks=struct('marginal_targets',all(abs(a.mean-target)<5*a.SE+.01*target), ...
      'native_targets',all(abs(b.mean-target)<5*b.SE+.01*target), ...
      'matched_means',all(abs(a.mean-b.mean)<5*sqrt(a.SE.^2+b.SE.^2)+.02*target), ...
      'correlation_budget',a.block_steps>=20*max(a.tau_int) && b.block_steps>=20*max(b.tau_int));
    result=struct('kind',kind,'seed',seed,'N',N,'dt',dt,'warm',warm,'steps',steps,'k',1, ...
      'target',target,'octave',a,'native',b,'checks',checks, ...
      'match','canonical continuum ensemble, identical relative harmonic potential; independent Langevin discretizations');
  end
  names=fieldnames(checks);pass=true;for k=1:numel(names),pass=pass&&checks.(names{k});end
  result.source_hashes=source_hashes(root);result.pass=pass;result.seconds=toc(start);final_state=s;
  save(fullfile(out,['linear-' kind '-octave.mat']),'samples','cfg','result','final_state');
  fid=fopen(fullfile(out,['linear-' kind '-comparison.json']),'w');fprintf(fid,'%s\n',jsonencode(result));fclose(fid);
  disp(jsonencode(result));assert(pass,'Matched native linear check failed');
end
function a=stats(x)
  n=size(x,1);B=40;bs=floor(n/B);means=zeros(B,size(x,2));tau=zeros(1,size(x,2));lag=zeros(size(tau));
  for j=1:size(x,2)
    raw=x(1:bs*B,j);means(:,j)=mean(reshape(raw,bs,B),1)';
    if max(raw)>min(raw)
      z=raw-mean(raw);f=fft(z,2^nextpow2(2*n));ac=real(ifft(abs(f).^2));ac=ac(1:min(n,20000));ac=ac/ac(1);
      pairs=ac(2:2:end-1)+ac(3:2:end);stop=find(pairs<=0,1);if isempty(stop),stop=numel(pairs)+1;end
      tau(j)=max(.5,.5+sum(pairs(1:stop-1)));
      c=corrcoef(means(1:end-1,j),means(2:end,j));lag(j)=c(1,2);
    end
  end
  a=struct('mean',mean(means),'SE',std(means)/sqrt(B),'blocks',B,'block_steps',bs, ...
    'tau_int',tau,'tau_convention','.5+sum rho; samples every10 MD steps','adjacent_block_correlation',lag);
end
