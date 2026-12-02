function [state,cfg] = bd_init(q,v,H,cfg)
% Validate reduced-unit input, derive immutable topology, and close full state.
% Optional cfg fields and potential defaults are documented in preprocessing.
  if nargin<4 || ~isstruct(cfg), error('bd:input','cfg must be a scalar structure'); end
  N=size(q,1);
  if N<1 || ~isnumeric(q) || ~isnumeric(v) || ~isreal(q) || size(q,2)~=3 || ~isequal(size(v),size(q)) || ~isreal(v) || any(~isfinite([double(q(:));double(v(:))]))
    error('bd:input','q and v must be finite real N by 3 arrays');
  end
  bd_wrap(q,H);
  q=double(q); v=double(v); H=double(H);
  defaults=struct('dt',.001,'kT',1,'gamma',1,'bonds',zeros(0,3),'mol',(1:N)', ...
    'com',false,'recenter',false,'pressure',false,'P0',1,'kappa',.1,'tol',1e-12,'maxiter',100, ...
    'particle_seed',31001,'pressure_seed',31002,'potential',struct('type','free'));
  fields=fieldnames(defaults); for k=1:numel(fields), f=fields{k}; if ~isfield(cfg,f), cfg.(f)=defaults.(f); end; end
  if ~isfield(cfg,'m') || ~isnumeric(cfg.m) || ~isreal(cfg.m) || numel(cfg.m)~=N || any(~isfinite(cfg.m(:))) || any(cfg.m(:)<=0)
    error('bd:mass','m must contain N positive finite masses');
  end
  cfg.m=double(cfg.m(:));
  scalars={'dt','kT','gamma','P0','kappa','tol','maxiter','particle_seed','pressure_seed'};
  for k=1:numel(scalars), x=cfg.(scalars{k}); if ~isnumeric(x) || ~isreal(x) || ~isscalar(x) || ~isfinite(x), error('bd:input','Invalid scalar control'); end; cfg.(scalars{k})=double(x); end
  if cfg.dt<=0 || cfg.kT<0 || cfg.gamma<0 || cfg.tol<=0 || cfg.maxiter<1 || cfg.maxiter~=floor(cfg.maxiter) || cfg.kappa<0 || cfg.P0<=0
    error('bd:input','Invalid dt, temperature, friction, solver or pressure control');
  end
  if any([cfg.particle_seed cfg.pressure_seed]<0) || any([cfg.particle_seed cfg.pressure_seed]>2^32-1) || any([cfg.particle_seed cfg.pressure_seed]~=floor([cfg.particle_seed cfg.pressure_seed]))
    error('bd:rng','Seeds must be integers in [0,2^32-1]');
  end
  if cfg.particle_seed==cfg.pressure_seed, error('bd:rng','Particle and pressure streams need distinct seeds'); end
  switches={'com','pressure','recenter'}; for k=1:numel(switches), x=cfg.(switches{k}); if ~isscalar(x) || ~(islogical(x)||isnumeric(x)) || ~(x==0||x==1), error('bd:input','Switch must be scalar logical'); end; cfg.(switches{k})=logical(x); end
  if ~isfield(cfg,'pressure_measure'),cfg.pressure_measure='';end
  if ~ischar(cfg.pressure_measure) || (cfg.pressure && ~any(strcmp(cfg.pressure_measure,{'full','translation_quotient'})))
    error('bd:measure','Pressure requires explicit full or translation_quotient configurational measure');
  end
  if strcmp(cfg.pressure_measure,'translation_quotient') && (~cfg.com || ~cfg.recenter)
    error('bd:measure','Translation quotient requires zero momentum and a recentered coordinate gauge');
  end
  unsupported={'mts','deform','temperature_groups','pressure_groups','units'};
  for k=1:numel(unsupported), if isfield(cfg,unsupported{k}), error('bd:unsupported','Unsupported units, MTS, deform or coupling group field'); end; end
  if ~isnumeric(cfg.mol) || ~isreal(cfg.mol) || numel(cfg.mol)~=N || any(~isfinite(cfg.mol(:))) || any(cfg.mol(:)<1) || any(cfg.mol(:)~=floor(cfg.mol(:)))
    error('bd:topology','mol must contain N positive integer molecule labels');
  end
  [~,~,cfg.mol]=unique(double(cfg.mol(:))); cfg.nmol=max(cfg.mol); cfg.molmass=accumarray(cfg.mol,cfg.m,[cfg.nmol 1]);
  quotient=strcmp(cfg.pressure_measure,'translation_quotient');
  if cfg.pressure && quotient && cfg.nmol<2, error('bd:pressure','Translation quotient pressure requires at least two molecules'); end
  cfg.pressure_nu=cfg.nmol-double(quotient);
  if ~isnumeric(cfg.bonds) || ~isreal(cfg.bonds) || size(cfg.bonds,2)~=3 || any(~isfinite(cfg.bonds(:)))
    error('bd:topology','bonds must be finite E by 3 [i j length]');
  end
  cfg.bonds=double(cfg.bonds); b=cfg.bonds;
  if ~isempty(b)
    if any(any(b(:,1:2)<1 | b(:,1:2)>N | b(:,1:2)~=floor(b(:,1:2)))) || any(b(:,1)==b(:,2)) || any(b(:,3)<=0)
      error('bd:topology','Invalid bond indices or target lengths');
    end
    if any(cfg.mol(b(:,1))~=cfg.mol(b(:,2))), error('bd:topology','A bond cannot cross molecule groups'); end
    if size(unique(sort(b(:,1:2),2),'rows'),1)~=size(b,1), error('bd:topology','Duplicate bond constraint'); end
  end
  % Complete bounded molecule domains are exactly connected constraint groups.
  cfg.disjoint_bonds=numel(unique(b(:,1:2)))==2*size(b,1);
  if cfg.disjoint_bonds
    sizes=accumarray(cfg.mol,1,[cfg.nmol 1]);
    edgecounts=accumarray(cfg.mol(b(:,1)),1,[cfg.nmol 1]);
    if any(sizes~=edgecounts+1), error('bd:topology','Each molecule must be one complete connected constraint component'); end
  else
    component=(1:N)';
    for e=1:size(b,1)
      a=component(b(e,1)); z=component(b(e,2)); component(component==z)=a;
    end
    if size(unique([cfg.mol component],'rows'),1)~=cfg.nmol
      error('bd:topology','Each molecule must be one complete connected constraint component');
    end
  end
  [g,J]=bd_geometry(q,cfg);
  if ~isempty(g)
    if max(abs(g)./b(:,3).^2)>10*cfg.tol, error('bd:geometry','Initial q violates bond targets'); end
    if cfg.disjoint_bonds
      gramdiag=sum((q(b(:,1),:)-q(b(:,2),:)).^2,2).*(1./cfg.m(b(:,1))+1./cfg.m(b(:,2)));
      if min(gramdiag)/max(gramdiag)<1e-14, error('bd:topology','Ill-conditioned constraint Gram matrix'); end
    else
      G=J*spdiags(repmat(1./cfg.m,3,1),0,3*N,3*N)*J';
      [~,flag]=chol(G); if flag || bd_rcond(G)<1e-14, error('bd:topology','Constraint Jacobian lacks independent rows'); end
    end
  end
  if ~isstruct(cfg.potential) || ~isscalar(cfg.potential), error('bd:potential','potential must be a structure'); end
  pd=struct('type','free','k',1,'epsilon',1,'sigma',1,'rc',2.5,'orientation',0); fields=fieldnames(pd);
  for k=1:numel(fields), f=fields{k}; if ~isfield(cfg.potential,f), cfg.potential.(f)=pd.(f); end; end
  p=cfg.potential;
  if ~ischar(p.type) || ~any(strcmp(p.type,{'free','harmonic','lj'})), error('bd:potential','Unsupported potential type'); end
  for f={'k','epsilon','sigma','rc','orientation'}, x=p.(f{1}); if ~isnumeric(x)||~isreal(x)||~isscalar(x)||~isfinite(x), error('bd:potential','Invalid potential scalar'); end; p.(f{1})=double(x); end
  cfg.potential=p;
  if p.k<0 || p.epsilon<0 || p.sigma<=0 || p.rc<=0, error('bd:potential','Invalid potential parameters'); end
  if strcmp(p.type,'harmonic') && (cfg.com||cfg.pressure), error('bd:potential','External harmonic trap requires COM and pressure off'); end
  if strcmp(p.type,'lj') && p.rc>min(H)/2, error('bd:potential','LJ cutoff exceeds half the shortest box'); end
  if p.orientation~=0 && (isempty(b)||~cfg.disjoint_bonds||any(accumarray(cfg.mol,1)>2))
    error('bd:potential','Orientation potential requires independent constrained dimers');
  end
  cfg.pair_i=zeros(0,1); cfg.pair_j=zeros(0,1);
  if strcmp(p.type,'lj')
    [i,j]=find(triu(true(N),1)); keep=true(size(i));
    if ~isempty(b), keep=~ismember([i j],sort(b(:,1:2),2),'rows'); end
    cfg.pair_i=i(keep); cfg.pair_j=j(keep);
  end
  if cfg.recenter, q=bsxfun(@minus,q,sum(bsxfun(@times,cfg.m,q),1)/sum(cfg.m)); end
  v=bd_project(q,v,cfg);
  state=struct('q',q,'v',v,'H',H,'step',0,'force_evaluations',0);
  caller=randn('state'); cleanup=onCleanup(@() randn('state',caller));
  randn('state',cfg.particle_seed); state.particle_rng=randn('state');
  randn('state',cfg.pressure_seed); state.pressure_rng=randn('state');
  if isequal(state.particle_rng,state.pressure_rng), error('bd:rng','Seeds initialize identical named normal states'); end
  state=bd_refresh(state,cfg);
end
