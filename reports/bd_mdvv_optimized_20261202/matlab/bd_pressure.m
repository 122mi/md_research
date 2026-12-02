function state = bd_pressure(state,cfg)
% Molecular unscaled-momentum SCR Euler step in x=sqrt(V), at VV boundary.
% nu comes from explicit pressure_measure, independent of momentum removal.
% Centers and H scale; internal coordinates and physical velocities do not.
  if ~cfg.pressure || cfg.kappa==0, return; end
  V=prod(state.H); x=sqrt(V);
  Pb=(cfg.pressure_nu*cfg.kT+trace(state.Wmol)/3)/V;
  xnew=x+cfg.kappa*x/2*(Pb-cfg.P0+cfg.kT/(2*V))*cfg.dt;
  if cfg.kT>0
    [R,state.pressure_rng]=bd_random(state.pressure_rng,[1 1]);
    xnew=xnew+sqrt(cfg.kappa*cfg.kT*cfg.dt/2)*R;
  end
  if ~isfinite(xnew) || xnew<=0
    error('bd:pressure','Nonpositive or nonfinite sqrt-volume proposal; full step rejected');
  end
  scale=(xnew/x)^(2/3); C=zeros(cfg.nmol,3);
  for a=1:3
    C(:,a)=accumarray(cfg.mol,cfg.m.*state.q(:,a),[cfg.nmol 1])./cfg.molmass;
  end
  state.q=state.q+(scale-1)*C(cfg.mol,:); state.H=scale*state.H;
  % Unwrapped centers eventually exceed the precision needed to preserve an
  % internal bond under common translations. Fail transactionally; never
  % silently repair or wrap the physical unwrapped trajectory to hide loss.
  if ~isempty(cfg.bonds)
    g=bd_geometry(state.q,cfg);i=cfg.bonds(:,1);j=cfg.bonds(:,2);
    Jv=sum((state.q(i,:)-state.q(j,:)).*(state.v(i,:)-state.v(j,:)),2);
    if max(abs(g)./cfg.bonds(:,3).^2)>10*cfg.tol || max(abs(Jv))>1e-10
      error('bd:precision','Molecular scaling loses constraint precision in unwrapped coordinates');
    end
  end
  state=bd_refresh(state,cfg);
end
