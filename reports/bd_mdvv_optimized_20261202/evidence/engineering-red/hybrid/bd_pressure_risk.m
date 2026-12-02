function r=bd_pressure_risk(state,cfg)
% Conditional Gaussian proposal risk only; no sampling, clipping or repair.
% Does not cover SHAKE solvability, floating precision or future occupancy.
  V=prod(state.H);x=sqrt(V);
  Pb=(cfg.pressure_nu*cfg.kT+trace(state.Wmol)/3)/V;
  mu=x+cfg.kappa*x/2*(Pb-cfg.P0+cfg.kT/(2*V))*cfg.dt;
  sd=sqrt(cfg.kappa*cfg.kT*cfg.dt/2);xmin=0;
  if strcmp(cfg.potential.type,'lj'),xmin=x*(2*cfg.potential.rc/min(state.H))^1.5;end
  if ~cfg.pressure||cfg.kappa==0,mu=x;sd=0;end
  [p0,l0]=tail(0,mu,sd);[p,lp]=tail(xmin,mu,sd);
  r=struct('mu',mu,'sigma',sd,'xmin',xmin,'negative_root_probability',p0, ...
    'log_negative_root_probability',l0,'invalid_probability',p, ...
    'log_invalid_probability',lp,'scope','conditional negative-root/cutoff proposal risk');
end
function [p,lp]=tail(bound,mu,sd)
  if sd==0
    p=double(mu<=bound);if p,lp=0;else,lp=-Inf;end;return;
  end
  z=(bound-mu)/sd;
  if z<0,lp=log(.5)+log(erfcx(-z/sqrt(2)))-z*z/2;
  else,lp=log(.5*erfc(-z/sqrt(2)));end
  p=exp(lp);
end
