function state = bd_step(state,cfg)
% O(h) -> old-force kick/drift/SHAKE -> refresh -> kick/RATTLE -> P -> PBC.
% Value semantics plus explicit RNG state make an exception a rejected step.
  h=cfg.dt;
  [state.v,state.particle_rng]=bd_ou(state.q,state.v,cfg,h,state.particle_rng);
  state=bd_propagate(state,cfg);
end
