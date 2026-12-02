function [R,rngstate] = bd_random(rngstate,shape)
% Explicit saved randn stream, preserving the caller's global normal stream.
  if isempty(shape) || any(shape<0) || any(shape~=floor(shape)), error('bd:rng','Invalid normal-array shape'); end
  caller=randn('state'); cleanup=onCleanup(@() randn('state',caller));
  randn('state',rngstate); R=randn(shape); rngstate=randn('state');
end
