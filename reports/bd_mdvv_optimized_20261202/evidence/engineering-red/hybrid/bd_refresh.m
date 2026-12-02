function state = bd_refresh(state,cfg)
% Sole force-cache producer. Every q/H update calls this before force use.
  [state.F,state.U,state.W,state.Wmol]=bd_force(state.q,state.H,cfg);
  state.force_evaluations=state.force_evaluations+1;
  [state.wrapped,state.image]=bd_wrap(state.q,state.H);
  if any(~isfinite([state.F(:);state.U;state.W(:);state.Wmol(:)]))
    error('bd:force','Force callback returned a nonfinite value');
  end
end
