function [v,rngstate] = bd_ou(q,v,cfg,h,rngstate)
% Exact fixed-position scalar-friction OU followed by mass tangent projection.
  if ~isscalar(h) || ~isfinite(h) || h<0, error('bd:ou','Invalid OU interval'); end
  if cfg.gamma==0 || h==0, return; end
  c=exp(-cfg.gamma*h);
  if cfg.kT==0, v=c*v;
  else
    [R,rngstate]=bd_random(rngstate,size(v));
    v=c*v+bsxfun(@times,sqrt(-expm1(-2*cfg.gamma*h)*cfg.kT./cfg.m),R);
  end
  v=bd_project(q,v,cfg);
end
