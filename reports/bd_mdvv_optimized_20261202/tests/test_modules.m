function results = test_modules()
% Real delivered-module behavior checks. Each name states the defect caught.
  names = {'nonconstant_force_vv_refresh','mass_tangent_com_projection', ...
    'shared_atom_shake_rattle','multi_box_images','force_energy_derivatives', ...
    'molecular_virial_derivative','periodic_molecular_virial_images','constraint_stress_curvature', ...
    'ou_covariance_and_caller_rng','projected_ou_mass_covariance','restart_and_stream_independence', ...
    'reject_invalid_inputs','runtime_box_and_real_inputs','shake_failure_preserves_state','pressure_mapping_and_refresh', ...
    'pressure_drift_and_failure','pressure_independent_increment_moments', ...
    'floating_numeric_input_types','pressure_preserves_constraints_at_precision_boundary', ...
    'reject_rng_seed_aliases','refresh_synchronizes_periodic_views'};
  funs = {@test_vv,@test_project,@test_shared,@test_wrap,@test_force, ...
    @test_virial,@test_periodic_virial,@test_stress,@test_ou,@test_projected_ou,@test_restart,@test_invalid,@test_runtime_invalid,@test_failed_step,@test_pressure,@test_pressure_drift,@test_pressure_moments,@test_numeric_types,@test_pressure_precision,@test_seed_aliases,@test_refresh_views};
  results = struct('seed',31001,'independent_samples',100000,'cases',{{}},'failures',0);
  for k=1:numel(names)
    item=struct('name',names{k},'status','pass','detail',[]);
    try
      item.detail=funs{k}(); fprintf('PASS %s\n',names{k});
    catch err
      item.status='fail'; item.detail=err.message; results.failures=results.failures+1;
      fprintf('FAIL %s: %s\n',names{k},err.message);
    end
    results.cases{end+1}=item;
  end
  root=fileparts(fileparts(mfilename('fullpath')));
  out=fullfile(root,'evidence','octave'); if ~exist(out,'dir'), mkdir(out); end
  save(fullfile(out,'modules-results.mat'),'results');
  fid=fopen(fullfile(out,'modules-results.json'),'w'); fprintf(fid,'%s\n',jsonencode(results)); fclose(fid);
  assert(results.failures==0,sprintf('%d module behavior tests failed',results.failures));
end

function d=test_vv()
  c=struct('m',2,'dt',.1,'gamma',0,'potential',struct('type','harmonic','k',4));
  [s,c]=init_fixture([1 0 0],[.3 0 0],[10 10 10],c); old=s.particle_rng;
  t=bd_step(s,c);
  % a0=-2; vhalf=.2; q1=1.02; a1=-2.04; v1=.098.
  assert(max(abs(t.q-[1.02 0 0]))<2e-15);
  assert(max(abs(t.v-[.098 0 0]))<2e-15);
  assert(max(abs(t.F-[-4.08 0 0]))<2e-15);
  assert(t.force_evaluations==2 && isequal(old,t.particle_rng));
  d=struct('dt',.1,'mass',2,'k',4,'q_error',max(abs(t.q-[1.02 0 0])),'tolerance',2e-15);
end
function d=test_project()
  q=[0 0 0;1 0 0;0 2 1]; v=[3 1 2;-1 4 -3;2 -1 1];
  [~,c]=init_fixture(q,zeros(3),[9 9 9],struct('m',[1;3;2],'bonds',[1 2 1],'mol',[1;1;2],'com',true));
  u=bd_project(q,v,c);
  % Bond makes vx1=vx2=0; then subtract global COM [2/3,11/6,-5/6].
  expected=[-2/3 -5/6 17/6;-2/3 13/6 -13/6;4/3 -17/6 11/6];
  assert(max(abs(u(:)-expected(:)))<2e-14);
  assert(max(abs(sum(bsxfun(@times,c.m,u),1)))<1e-13);
  d=struct('mass',[1 3 2],'absolute_tolerance',2e-14);
end
function d=test_shared()
  q=[0 0 0;1 0 0;1 1 0]; v=[.2 .4 .1;-.1 .3 -.2;.4 -.2 .3];
  [s,c]=init_fixture(q,v,[10 10 10],struct('m',[1;2;3],'dt',.003,'gamma',.7,'bonds',[1 2 1;2 3 1],'mol',[1;1;1]));
  for j=1:100, s=bd_step(s,c); end
  [g,J]=bd_geometry(s.q,c); vr=J*s.v(:);
  assert(max(abs(g))<1e-11 && max(abs(vr))<1e-11);
  d=struct('steps',100,'dt',.003,'position_residual',max(abs(g)),'velocity_residual',max(abs(vr)),'tolerance',1e-11);
end
function d=test_wrap()
  q=[-21.2 31.7 9.8;10.3 -20.1 10.2]; H=[10 10 10];
  [w,im]=bd_wrap(q,H); assert(all(w(:)>=0) && all(w(:)<10));
  reconstructed=w+bsxfun(@times,im,H); assert(max(abs(q(:)-reconstructed(:)))<1e-12);
  q=[9.8 0 0;10.8 0 0]; [s,c]=init_fixture(q,[1 0 0;1 0 0],H,struct('m',[1;1],'gamma',0,'dt',.3,'bonds',[1 2 1],'mol',[1;1]));
  s=bd_step(s,c); assert(abs(norm(s.q(1,:)-s.q(2,:))-1)<1e-13);
  reconstructed=s.wrapped+bsxfun(@times,s.image,s.H); assert(max(abs(s.q(:)-reconstructed(:)))<1e-12);
  d=struct('reconstruction_tolerance',1e-12,'q',s.q,'image',s.image);
end
function d=test_force()
  q=[.3 .2 .1;1.1 .8 .7;2.6 .5 1.4;3.1 1.2 1.9];
  c=struct('m',[1;2;1;2],'bonds',[1 2 norm(q(1,:)-q(2,:));3 4 norm(q(3,:)-q(4,:))], ...
    'mol',[1;1;2;2],'potential',struct('type','lj','epsilon',.7,'sigma',.8,'rc',2.5,'orientation',.9));
  [~,c]=init_fixture(q,zeros(4,3),[8 8 8],c); [F,U,W]=bd_force(q,[8 8 8],c); h=1e-6; fd=zeros(size(q));
  for n=1:numel(q), a=q; b=q; a(n)=a(n)+h; b(n)=b(n)-h; [~,ua]=bd_force(a,[8 8 8],c); [~,ub]=bd_force(b,[8 8 8],c); fd(n)=-(ua-ub)/(2*h); end
  err=max(abs(fd(:)-F(:))); assert(err<2e-8);
  assert(norm(W-diag(diag(W)),'fro')>1e-4); assert(norm(sum(F,1))<1e-12);
  d=struct('difference_step',h,'max_force_error',err,'tolerance',2e-8,'energy',U);
end
function d=test_virial()
  q=[.2 .1 0;.9 .5 .3;2.1 .7 1.1;2.6 1.2 1.6]; m=[1;2;3;1];
  c=struct('m',m,'mol',[1;1;2;2],'bonds',[1 2 norm(q(1,:)-q(2,:));3 4 norm(q(3,:)-q(4,:))], ...
    'potential',struct('type','lj','epsilon',.5,'sigma',.7,'rc',2.5,'orientation',.6));
  [~,c]=init_fixture(q,zeros(4,3),[7 7 7],c); [~,~,~,Wm]=bd_force(q,[7 7 7],c);
  centers=zeros(4,3); for g=1:2, ix=find(c.mol==g); centers(ix,:)=repmat(sum(bsxfun(@times,m(ix),q(ix,:)),1)/sum(m(ix)),numel(ix),1); end
  h=1e-6; qp=q+centers*(exp(h/3)-1); qm=q+centers*(exp(-h/3)-1);
  [~,up]=bd_force(qp,[7 7 7]*exp(h/3),c); [~,um]=bd_force(qm,[7 7 7]*exp(-h/3),c);
  fd=-3*(up-um)/(2*h); err=abs(fd-trace(Wm)); assert(err<2e-8);
  d=struct('difference_step',h,'trace_Wmol',trace(Wm),'finite_difference',fd,'error',err,'tolerance',2e-8);
end
function d=test_stress()
  [s,c]=init_fixture([-.5 0 0;.5 0 0],[0 .4 0;0 -.4 0],[4 4 4],struct('m',[1;1],'bonds',[1 2 1],'mol',[1;1]));
  [P,K,Wc]=bd_stress(s,c);
  tail=Wc(2:3,:); assert(abs(Wc(1,1)+.32)<1e-13 && max(abs(tail(:)))<1e-13);
  assert(abs(K(2,2)-.32)<1e-13 && abs(trace(P))<1e-13);
  d=struct('centripetal_virial',Wc(1,1),'kinetic_yy',K(2,2),'tolerance',1e-13);
end
function d=test_periodic_virial()
  q=[.1 .2 .3;9.9 .5 .7]; H=[10 10 10];
  [~,c]=init_fixture(q,zeros(2,3),H,struct('m',[1;2],'potential',struct('type','lj','sigma',.3,'rc',2.5)));
  [F,U,~,Wm]=bd_force(q,H,c); h=1e-6;
  [~,up]=bd_force(q*exp(h/3),H*exp(h/3),c); [~,um]=bd_force(q*exp(-h/3),H*exp(-h/3),c);
  fd=-3*(up-um)/(2*h); err=abs(trace(Wm)-fd); assert(err<2e-8);
  shifted=q; shifted(2,:)=shifted(2,:)+[10 -20 30];
  [Fs,Us,~,Ws]=bd_force(shifted,H,c);
  assert(max(abs(Fs(:)-F(:)))<1e-12 && abs(Us-U)<1e-12 && max(abs(Ws(:)-Wm(:)))<1e-12);
  d=struct('difference_step',h,'cross_boundary_error',err,'tolerance',2e-8,'whole_molecule_image_invariance',true);
end
function d=test_ou()
  % One call provides independent components/particles, not correlated chain moments.
  N=100000; q=zeros(N,3); m=repmat([1;3],N/2,1);
  [s,c]=init_fixture(q,zeros(N,3),[10 10 10],struct('m',m,'gamma',1.3,'kT',.8,'particle_seed',31001));
  caller=randn('state'); [v,r]=bd_ou(q,zeros(N,3),c,.17,s.particle_rng);
  assert(isequal(caller,randn('state')) && ~isequal(r,s.particle_rng));
  z=bsxfun(@times,v,sqrt(m/(-expm1(-2*1.3*.17)*.8)));
  mu=mean(z); C=cov(z); mean_limit=5/sqrt(N); cov_limit=5*sqrt(2/(N-1));
  I=eye(3); assert(max(abs(mu))<mean_limit && max(abs(C(:)-I(:)))<cov_limit);
  [r1,~]=bd_random(s.particle_rng,[N 1]); [r2,~]=bd_random(s.pressure_rng,[N 1]); cross=cov([r1 r2]);
  assert(abs(cross(1,2))<5/sqrt(N));
  d=struct('seed',31001,'pressure_seed',31002,'N',N,'gamma',1.3,'h',.17,'kT',.8,'means',mu,'covariance',C,'mean_limit',mean_limit,'cov_limit',cov_limit,'stream_covariance',cross(1,2),'stream_covariance_limit',5/sqrt(N));
end
function d=test_restart()
  [s,c]=init_fixture([0 0 0;1 2 0],zeros(2,3),[5 5 5],struct('m',[1;2],'particle_seed',31001,'pressure_seed',31002));
  a=s; for j=1:8, a=bd_step(a,c); end
  b=s; for j=1:3, b=bd_step(b,c); end
  fn=[tempname '.mat']; save(fn,'b','c'); x=load(fn); delete(fn);
  b=x.b; for j=1:5, b=bd_step(b,x.c); end
  assert(isequal(a,b)); [~,r1]=bd_random(s.particle_rng,[4 3]);
  [~,p2]=bd_random(s.pressure_rng,[99 1]); [~,r2]=bd_random(s.particle_rng,[4 3]);
  assert(isequal(r1,r2) && ~isequal(p2,s.pressure_rng));
  d=struct('steps',8,'checkpoint_after',3,'bitwise_replay',true);
end
function d=test_projected_ou()
  B=100000; q=repmat([0 0 0;1 0 0],B,1); m=repmat([1;3],B,1);
  cfg=struct('m',m,'gamma',.9,'kT',.7,'bonds',[(1:2:2*B)' (2:2:2*B)' ones(B,1)], ...
    'mol',kron((1:B)',ones(2,1)),'com',false,'disjoint_bonds',true);
  caller=randn('state'); randn('state',31001); r=randn('state'); randn('state',caller);
  [v,~]=bd_ou(q,zeros(2*B,3),cfg,.2,r); alpha=-expm1(-2*.9*.2)*.7;
  a=v(1:2:end,:); b=v(2:2:end,:); C=cov([a b]);
  target=diag(alpha*[1/4 1 1 1/4 1/3 1/3]); target(1,4)=alpha/4; target(4,1)=alpha/4;
  SE=sqrt((diag(target)*diag(target)'+target.^2)/(B-1));
  score=max(abs(C(:)-target(:))./SE(:)); assert(score<5);
  assert(max(abs(a(:,1)-b(:,1)))<1e-14);
  d=struct('independent_dimers',B,'masses',[1 3],'seed',31001,'h',.2,'gamma',.9,'kT',.7, ...
    'max_standard_errors',score,'threshold',5,'covariance',C,'target',target);
end
function d=test_invalid()
  q=[0 0 0;1 0 0]; H=[5 5 5]; count=0;
  init_fixture(q,zeros(2,3),H,struct('m',[1;1])); % A missing entry point must not count as rejection.
  bad={struct('m',[0;1]),struct('m',[1;1],'gamma',-1),struct('m',[1;1],'dt',0), ...
    struct('m',[1;1],'com',true,'potential',struct('type','harmonic')), ...
    struct('m',[1;1],'bonds',[1 2 1],'mol',[1;2]), ...
    struct('m',[1;1],'bonds',[1 2 1;1 2 1],'mol',[1;1]), ...
    struct('m',[1;1],'mol',[1;1])};
  for j=1:numel(bad), assert_throws(@() init_fixture(q,zeros(2,3),H,bad{j})); count=count+1; end
  assert_throws(@() init_fixture([NaN 0 0;1 0 0],zeros(2,3),H,struct('m',[1;1])));
  assert_throws(@() init_fixture(q,zeros(2,3),eye(3),struct('m',[1;1])));
  assert_throws(@() init_fixture(zeros(2,3),zeros(2,3),H,struct('m',[1;1],'potential',struct('type','lj'))));
  d=struct('rejected_cases',count+3);
end
function d=test_pressure()
  q=[-.4 .1 .2;.4 -.1 -.2;2 1 .5];
  [s,c]=init_fixture(q,zeros(3),[6 6 6],struct('m',[1;2;1],'mol',[1;1;2],'bonds',[1 2 norm(q(1,:)-q(2,:))], ...
    'com',true,'pressure',true,'dt',.01,'kT',1,'P0',.1,'kappa',.05,'potential',struct('type','lj','sigma',.6,'rc',2.5)));
  old=s; caller=randn('state'); [R,next]=bd_random(s.pressure_rng,[1 1]);
  V=prod(s.H); x=sqrt(V); Pb=(c.kT+trace(s.Wmol)/3)/V;
  want=x+c.kappa*x/2*(Pb-c.P0+c.kT/(2*V))*c.dt+sqrt(c.kappa*c.kT*c.dt/2)*R;
  s=bd_pressure(s,c); assert(all(s.H>0) && ~isequal(s.H,old.H));
  assert(abs(sqrt(prod(s.H))-want)<5e-14 && isequal(next,s.pressure_rng));
  assert(isequal(old.v,s.v) && s.force_evaluations==old.force_evaluations+1 && isequal(caller,randn('state')));
  assert(abs(norm(s.q(1,:)-s.q(2,:))-norm(old.q(1,:)-old.q(2,:)))<1e-13);
  assert(max(abs(sum(bsxfun(@times,c.m,s.q),1)))<1e-12);
  [F,U,~,Wm]=bd_force(s.q,s.H,c); assert(isequal(F,s.F) && isequal(U,s.U) && isequal(Wm,s.Wmol));
  assert(isequal(old.particle_rng,s.particle_rng) && ~isequal(old.pressure_rng,s.pressure_rng));
  d=struct('volume_before',prod(old.H),'volume_after',prod(s.H),'tolerance',1e-12);
end
function d=test_pressure_drift()
  [s,c]=init_fixture([0 0 0;1 0 0],zeros(2,3),[2 2 2],struct('m',[1;2],'pressure',true,'kT',0,'kappa',.2,'P0',.3,'dt',.1));
  t=bd_pressure(s,c); want=sqrt(8)*(1-.2*.3*.1/2);
  assert(abs(sqrt(prod(t.H))-want)<2e-15 && isequal(t.pressure_rng,s.pressure_rng));
  assert(c.pressure_nu==2);
  assert_throws(@() init_fixture([0 0 0],zeros(1,3),[3 3 3],struct('m',1,'pressure',true,'com',true)));
  c.dt=100; snapshot=s; caller=randn('state'); assert_throws(@() bd_pressure(s,c));
  assert(isequal(snapshot,s) && isequal(caller,randn('state')));
  c.pressure=false; assert(isequal(s,bd_pressure(s,c)));
  c.pressure=true; c.kappa=0; assert(isequal(s,bd_pressure(s,c)));
  d=struct('sqrt_volume_expected',want,'kT',0,'dt',.1,'tolerance',2e-15,'invalid_root_rejected',true);
end
function d=test_pressure_moments()
  N=100000; h=.03; kT=.8; kappa=.4; P0=.15; V=8;
  [s,c]=init_fixture([0 0 0;1 0 0],zeros(2,3),[2 2 2],struct('m',[1;2],'pressure',true,'kT',kT,'kappa',kappa,'P0',P0,'dt',h));
  x=sqrt(V); mean_dx=kappa*x/2*(2*kT/V-P0+kT/(2*V))*h;
  var_dx=kappa*kT*h/2; dx=zeros(N,1); caller=randn('state');
  for j=1:N
    t=bd_pressure(s,c); dx(j)=sqrt(prod(t.H))-x; s.pressure_rng=t.pressure_rng;
  end
  mean_score=abs(mean(dx)-mean_dx)/sqrt(var_dx/N);
  variance_score=abs(var(dx)-var_dx)/(var_dx*sqrt(2/(N-1)));
  assert(mean_score<5 && variance_score<5 && isequal(caller,randn('state')));
  d=struct('N',N,'seed',31002,'h',h,'kT',kT,'kappa',kappa,'P0',P0,'initial_volume',V, ...
    'mean_dx',mean(dx),'mean_dx_expected',mean_dx,'variance_dx',var(dx),'variance_dx_expected',var_dx, ...
    'mean_standard_errors',mean_score,'variance_standard_errors',variance_score,'threshold',5);
end
function d=test_numeric_types()
  % Integer numeric arrays/scalars must be normalized before floating propagation.
  cfg=struct('m',int32(1),'dt',int32(1),'gamma',int32(0),'kT',int32(1), ...
    'pressure',false,'potential',struct('type','free'));
  [s,c]=init_fixture(int32([1 0 0]),int32([1 0 0]),int32([10 10 10]),cfg);
  assert(isa(s.q,'double') && isa(s.v,'double') && isa(s.H,'double') && isa(c.m,'double'));
  t=bd_step(s,c); assert(max(abs(t.q-[2 0 0]))<1e-14 && max(abs(t.v-[1 0 0]))<1e-14);
  pp=struct('m',int32(1),'potential',struct('type','harmonic','k',int32(2)));
  [u,cc]=init_fixture([.5 0 0],[0 0 0],[8 8 8],pp); assert(isa(cc.potential.k,'double') && abs(u.U-.25)<1e-14);
  d=struct('integer_state_inputs_converted',true,'integer_controls_converted',true,'tolerance',1e-14);
end
function d=test_seed_aliases()
  bad=struct('m',1,'particle_seed',4294967295,'pressure_seed',4294967296);
  assert_throws(@() init_fixture([0 0 0],[0 0 0],[8 8 8],bad));
  d=struct('colliding_seeds_rejected',[4294967295 4294967296]);
end
function d=test_refresh_views()
  [s,c]=init_fixture([1 2 3],[0 0 0],[8 8 8],struct('m',1));
  s.q=[17 -3 9]; s.H=[5 5 5]; t=bd_refresh(s,c);
  reconstructed=t.wrapped+t.image.*t.H;
  assert(max(abs(reconstructed-t.q))<1e-12 && isequal(t.image,[3 -1 1]));
  d=struct('externally_mutated_q_H_synchronized',true,'image',t.image);
end
function d=test_pressure_precision()
  % Center dilation at large unwrapped positions can round a rigid internal vector.
  q=[1e6 0 0;1e6+.6 .8 0]; ell=norm(q(1,:)-q(2,:));
  cfg=struct('m',[1;2],'bonds',[1 2 ell],'mol',[1;1],'pressure',true,'kT',100, ...
    'P0',.1,'kappa',1,'dt',1,'gamma',0,'pressure_seed',771);
  [s,c]=init_fixture(q,zeros(2,3),[2 2 2],cfg); before=s;
  caught=false; try, bd_pressure(s,c); catch err, caught=strcmp(err.identifier,'bd:precision'); end
  assert(caught,'pressure must reject an update whose unwrapped center loses rigid-geometry precision');
  assert(isequal(s,before));
  d=struct('q_magnitude',max(abs(q(:))),'bond_length',ell,'failed_update_atomic',true,'tolerance',c.tol);
end
function d=test_runtime_invalid()
  q=[0 0 0;1.5 0 0]; [s,c]=init_fixture(q,zeros(2,3),[6 6 6],struct('m',[1;1],'potential',struct('type','lj','rc',2.5)));
  assert_throws(@() bd_force(q,[4 4 4],c));
  assert_throws(@() bd_force([NaN 0 0;1.5 0 0],[6 6 6],c));
  assert_throws(@() bd_force(q,eye(3),c));
  assert_throws(@() init_fixture(q,zeros(2,3),[6 6 6],struct('m',[1+1i;1])));
  assert_throws(@() bd_wrap(q,[6+1i 6 6]));
  assert_throws(@() init_fixture(q,zeros(2,3),[6 6 6],struct('m',[1;1],'particle_seed',7,'pressure_seed',7)));
  assert(s.force_evaluations==1); d=struct('rejected_cases',6);
end
function d=test_failed_step()
  [s,c]=init_fixture([-.5 0 0;.5 0 0],[0 2 0;0 -2 0],[9 9 9], ...
    struct('m',[1;1],'gamma',0,'dt',1,'bonds',[1 2 1],'mol',[1;1],'maxiter',20));
  snapshot=s; caller=randn('state'); assert_throws(@() bd_step(s,c));
  assert(isequal(s,snapshot) && isequal(caller,randn('state')));
  d=struct('dt',1,'initial_relative_transverse_speed',4,'maxiter',20,'rejected_step',true);
end
function assert_throws(f)
  caught=false; try, f(); catch, caught=true; end; assert(caught,'invalid input was accepted');
end

function [state,cfg]=init_fixture(q,v,H,cfg)
% Preserve original fixtures through the new explicit target/gauge API.
  if isfield(cfg,'com') && cfg.com
    cfg.recenter=true;cfg.pressure_measure='translation_quotient';
  else,cfg.pressure_measure='full';end
  [state,cfg]=bd_init(q,v,H,cfg);
end
