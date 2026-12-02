function result=test_revision(stage)
% Scientific behavior introduced by this revision, before implementation.
  if nargin<1,stage='all';end
  result=struct('cases',{{}},'failures',0);
  names={'explicit_pressure_measure','momentum_vs_measure','independent_recenter', ...
    'batch_endpoints_and_restart','projected_ou_semigroup','conditional_pressure_risk', ...
    'sparse_constraint_and_cache_regression'};
  funs={@measure_required,@measure_separate,@gauge,@batch,@semigroup,@risk,@sparse_regression};
  if strcmp(stage,'measure'),ids=1:3;elseif strcmp(stage,'batch'),ids=4:5;elseif strcmp(stage,'risk'),ids=6:7;else,ids=1:7;end
  for k=ids
    item=struct('name',names{k},'pass',true,'detail',[]);
    try,item.detail=funs{k}();fprintf('PASS %s\n',names{k});
    catch e,item.pass=false;item.detail=e.message;result.failures=result.failures+1;fprintf('FAIL %s: %s\n',names{k},e.message);end
    result.cases{end+1}=item;
  end
  disp(jsonencode(result));assert(result.failures==0,'Revision behavior checks failed');
end
function d=measure_required()
  c=struct('m',[1;2],'pressure',true);
  caught=false;try,bd_init([0 0 0;1 0 0],zeros(2,3),[5 5 5],c);catch e,caught=strcmp(e.identifier,'bd:measure');end
  assert(caught,'Pressure must reject an unspecified target configurational measure');
  c.pressure_measure='invalid';caught=false;try,bd_init([0 0 0;1 0 0],zeros(2,3),[5 5 5],c);catch e,caught=strcmp(e.identifier,'bd:measure');end;assert(caught);
  d=struct('unspecified_and_invalid_rejected',true);
end
function d=measure_separate()
  q=[1 0 0;2 0 0;3 0 0];c=struct('m',[1;2;3],'pressure',true,'com',true,'recenter',true,'pressure_measure','full','kT',1,'P0',.1,'dt',.03);
  [s,c]=bd_init(q,zeros(3),[5 5 5],c);assert(c.pressure_nu==3,'Momentum COM removal must not silently remove a configurational V factor');
  full=bd_pressure(s,c);cq=c;cq.pressure_measure='translation_quotient';[sq,cq]=bd_init(q,zeros(3),[5 5 5],cq);assert(cq.pressure_nu==2);
  quotient=bd_pressure(sq,cq);want=c.kappa*c.kT*c.dt/(2*sqrt(prod(s.H)));
  assert(abs(sqrt(prod(full.H))-sqrt(prod(quotient.H))-want)<5e-14);
  d=struct('full_nu',c.pressure_nu,'quotient_nu',cq.pressure_nu,'same_noise_root_difference',want);
end
function d=gauge()
  q=[1 2 3;3 4 5];c=struct('m',[1;2],'com',true,'recenter',false);
  [s,~]=bd_init(q,[1 2 3;2 4 5],[8 8 8],c);assert(isequal(s.q,q),'Momentum policy must not shift coordinates implicitly');
  c.com=false;c.recenter=true;[s,~]=bd_init(q,zeros(2,3),[8 8 8],c);assert(max(abs(sum(s.q.*[1;2],1)))<1e-13);
  c.pressure=true;c.pressure_measure='translation_quotient';caught=false;try,bd_init(q,zeros(2,3),[8 8 8],c);catch e,caught=strcmp(e.identifier,'bd:measure');end;assert(caught);
  d=struct('momentum_and_coordinate_policy_independent',true);
end
function d=batch()
  q=[0 0 0;1 0 0;1 1 0];v=[.1 .2 -.1;-.2 .1 .2;.2 -.1 .1];
  c=struct('m',[1;2;3],'bonds',[1 2 1;2 3 1],'mol',[1;1;1],'gamma',0,'dt',.003);
  [s,c]=bd_init(q,v,[8 8 8],c);plain=s;for k=1:17,plain=bd_step(plain,c);end
  merged=bd_advance(s,c,17,'twohalf_merged');assert(isequal(plain,merged),'Zero-gamma batched propagation differs from VV');
  c.gamma=.7;one=bd_advance(s,c,17,'twohalf_merged');split=bd_advance(s,c,7,'twohalf_merged');
  file=[tempname '.mat'];save(file,'split','c');x=load(file);delete(file);
  a=bd_advance(split,c,10,'twohalf_merged');b=bd_advance(x.split,x.c,10,'twohalf_merged');assert(isequal(a,b));
  [g,J]=bd_geometry(one.q,c);assert(max(abs(g))<1e-10 && max(abs(J*one.v(:)))<1e-10);
  assert(one.step==17 && one.force_evaluations-s.force_evaluations==17);
  single=bd_advance(s,c,1,'twohalf_merged');explicit=bd_advance(s,c,1,'twohalf');assert(isequal(single,explicit));
  assert(isequal(s,bd_advance(s,c,0,'twohalf_merged')));
  d=struct('full_boundary_restart',true,'single_step_same_as_explicit',true,'batch_partition_changes_random_consumption',true);
end
function d=semigroup()
  q=[0 0 0;1 0 0;1 1 0];c=struct('m',[1;2;3],'bonds',[1 2 1;2 3 1],'mol',[1;1;1],'com',true);
  [~,c]=bd_init(q,zeros(3),[8 8 8],c);v=bd_project(q,reshape(1:9,3,3)/10,c);
  R1=reshape(1:9,3,3)/7;R2=flipud(R1)-.3;a=exp(-.3/2);sigma=sqrt((1-a*a)./c.m);
  u=bd_project(q,a*bd_project(q,a*v+sigma.*R1,c)+sigma.*R2,c);
  w=bd_project(q,a*a*v+sqrt((1-a^4)./c.m).*((a*R1+R2)/sqrt(1+a*a)),c);
  err=max(abs(u(:)-w(:)));assert(err<1e-14);d=struct('max_error',err);
end
function d=risk()
  c=struct('m',[1;1],'pressure',true,'pressure_measure','full','dt',.02,'kappa',10,'P0',.1);
  [s,c]=bd_init([0 0 0;1 0 0],zeros(2,3),[4 4 4],c);
  r=bd_pressure_risk(s,c);assert(r.sigma>0 && r.xmin==0 && isfinite(r.log_invalid_probability));
  c.kT=0;c.dt=100;r=bd_pressure_risk(s,c);assert(r.invalid_probability==1 && r.sigma==0);
  c.kT=1;c.dt=.02;c.potential.type='lj';c.potential.rc=1.99;r=bd_pressure_risk(s,c);
  expected=sqrt(prod(s.H))*(2*c.potential.rc/min(s.H))^1.5;assert(abs(r.xmin-expected)<1e-14);
  assert(r.invalid_probability>.05 && r.invalid_probability<=1);
  d=r;
end
function d=sparse_regression()
  q=[0 0 0;1 0 0;1 1 0;3 0 0;4 0 0;4 1 0];b=[1 2 1;2 3 1;4 5 1;5 6 1];
  [s,c]=bd_init(q,zeros(6,3),[10 10 10],struct('m',repmat([1;2;3],2,1),'bonds',b,'mol',[1;1;1;2;2;2],'dt',.003));
  for k=1:100,s=bd_step(s,c);end
  [g,J]=bd_geometry(s.q,c);assert(max(abs(g))<1e-10 && max(abs(J*s.v(:)))<1e-10);
  r=s.wrapped+s.image.*s.H;assert(max(abs(r(:)-s.q(:)))<1e-12);
  a=rand('state');z=randn('state');bd_project(s.q,s.v,c);assert(isequal(a,rand('state')) && isequal(z,randn('state')));
  d=struct('position_residual',max(abs(g)),'velocity_residual',max(abs(J*s.v(:))));
end
