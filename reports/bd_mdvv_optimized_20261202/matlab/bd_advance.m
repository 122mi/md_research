function state=bd_advance(state,cfg,nsteps,scheme)
% Batch advance; output/restart always contains the full physical velocity.
% twohalf_merged fuses only adjacent O half steps with identical q,T,gamma.
% Batch partitioning changes RNG consumption; a fixed partition replays.
  if nargin<4,scheme='boundary';end
  if ~isnumeric(nsteps)||~isreal(nsteps)||~isscalar(nsteps)||~isfinite(nsteps)||nsteps<0||nsteps~=floor(nsteps)
    error('bd:batch','nsteps must be a nonnegative finite integer');
  end
  if ~ischar(scheme)||~any(strcmp(scheme,{'boundary','twohalf','twohalf_merged'}))
    error('bd:batch','Unknown thermostat splitting');
  end
  if nsteps==0,return;end
  if strcmp(scheme,'boundary')
    for k=1:nsteps,state=bd_step(state,cfg);end
  elseif strcmp(scheme,'twohalf')
    for k=1:nsteps
      [state.v,state.particle_rng]=bd_ou(state.q,state.v,cfg,cfg.dt/2,state.particle_rng);
      state=bd_propagate(state,cfg);
      [state.v,state.particle_rng]=bd_ou(state.q,state.v,cfg,cfg.dt/2,state.particle_rng);
    end
  else
    [state.v,state.particle_rng]=bd_ou(state.q,state.v,cfg,cfg.dt/2,state.particle_rng);
    for k=1:nsteps
      state=bd_propagate(state,cfg);
      if k<nsteps,interval=cfg.dt;else,interval=cfg.dt/2;end
      [state.v,state.particle_rng]=bd_ou(state.q,state.v,cfg,interval,state.particle_rng);
    end
  end
end
