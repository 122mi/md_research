function state=bd_propagate(state,cfg)
% Conservative RATTLE/VV plus optional SCR. No thermostat is applied here.
% q/v on return are complete physical boundary states, including pressure.
  h=cfg.dt;
  vh=state.v+bsxfun(@rdivide,h/2*state.F,cfg.m);
  [state.q,vh]=bd_shake(state.q,state.q+h*vh,vh,cfg);
  state=bd_refresh(state,cfg);
  state.v=bd_project(state.q,vh+bsxfun(@rdivide,h/2*state.F,cfg.m),cfg);
  if cfg.pressure,state=bd_pressure(state,cfg);end
  state.step=state.step+1;
  if any(~isfinite([state.q(:);state.v(:)])),error('bd:state','Nonfinite full-step state');end
end
