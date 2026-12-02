function results = test_numeric_boundary()
% Additional review coverage for double normalization, not a new integrator.
  [s,c]=init_fixture(int32([1 0 0]),int32([1 0 0]),int32([10 10 10]), ...
    struct('m',int32(1),'dt',.1,'gamma',int32(0)));
  t=bd_step(s,c); assert(isa(t.q,'double') && abs(t.q(1)-1.1)<1e-14);
  [u,d]=init_fixture(single([.5 0 0]),single([0 0 0]),single([10 10 10]), ...
    struct('m',single(2),'dt',single(.125),'gamma',single(0), ...
    'potential',struct('type','harmonic','k',int32(4))));
  assert(isa(u.q,'double') && isa(u.v,'double') && isa(u.H,'double'));
  assert(isa(d.dt,'double') && isa(d.potential.k,'double') && abs(u.F(1)+2)<1e-14);
  u=bd_step(u,d); assert(abs(u.q(1)-(.5-.125^2/2))<1e-14);
  [p,e]=init_fixture(int32([1 0 0]),int32([0 0 0]),int32([10 10 10]), ...
    struct('m',int32(1),'dt',.1,'kT',int32(0),'pressure',true, ...
    'kappa',.2,'P0',int32(1),'gamma',int32(0)));
  pn=bd_pressure(p,e); want=10*(1-.2*.1/2)^(2/3);
  assert(isa(pn.H,'double') && max(abs(pn.H-want))<1e-13);
  results=struct('integer_fractional_drift',t.q(1),'single_harmonic_q',u.q(1), ...
    'integer_box_after_pressure',pn.H,'pass',true);
  disp(jsonencode(results));
end

function [state,cfg]=init_fixture(q,v,H,cfg)
% Preserve original fixtures through the new explicit target/gauge API.
  if isfield(cfg,'com') && cfg.com
    cfg.recenter=true;cfg.pressure_measure='translation_quotient';
  else,cfg.pressure_measure='full';end
  [state,cfg]=bd_init(q,v,H,cfg);
end
