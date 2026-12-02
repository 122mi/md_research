function [wrapped,image] = bd_wrap(q,H)
% Derived views; q remains the authoritative continuous unwrapped coordinate.
  if ~isreal(H) || ~isreal(q) || ~isequal(size(H),[1 3]) || any(~isfinite(H)) || any(H<=0) || size(q,2)~=3 || any(~isfinite(q(:)))
    error('bd:pbc','Finite q and a positive orthorhombic H(1,3) are required');
  end
  image=floor(bsxfun(@rdivide,q,H)); wrapped=q-bsxfun(@times,image,H);
end
