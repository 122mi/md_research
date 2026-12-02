function value=bd_rcond(A)
% Small matrices (up to128 constraints) use LAPACK; large sparse systems stay sparse.
% condest may use random probes, which must not alter caller RNG state.
  if size(A,1)<=128,value=rcond(full(A));return;end
  u=rand('state');n=randn('state');cleanup=onCleanup(@() restore(u,n));
  value=1/condest(A);
end
function restore(u,n)
  rand('state',u);randn('state',n);
end
