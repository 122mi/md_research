function [F,U,W,Wmol] = bd_force(q,H,cfg)
% Reduced-unit all-pairs shifted LJ plus optional internal orientation energy.
% W_ab=sum r_a F_b; Wmol uses molecular center separation on the same image.
% Direct callers must use cfg returned by bd_init; pair topology is immutable.
  N=size(q,1); F=zeros(N,3); U=0; W=zeros(3); Wmol=zeros(3);
  if N~=numel(cfg.m) || size(q,2)~=3 || ~isreal(q) || any(~isfinite(q(:))) || ~isreal(H) || ~isequal(size(H),[1 3]) || any(~isfinite(H)) || any(H<=0)
    error('bd:input','Force inputs must be finite real N by 3 q and positive H(1,3)');
  end
  p=cfg.potential;
  if strcmp(p.type,'lj') && (any(H<=0) || any(~isfinite(H)) || p.rc>min(H)/2)
    error('bd:potential','Current LJ box is invalid or shorter than twice cutoff');
  end
  if strcmp(p.type,'harmonic')
    F=-p.k*q; U=p.k/2*sum(q(:).^2); W=q'*F; Wmol=W;
  elseif strcmp(p.type,'lj') && ~isempty(cfg.pair_i)
    i=cfg.pair_i; j=cfg.pair_j;
    r=q(i,:)-q(j,:); shift=bsxfun(@times,round(bsxfun(@rdivide,r,H)),H); r=r-shift;
    r2=sum(r.^2,2); if any(r2==0), error('bd:overlap','Overlapping interacting LJ atoms'); end
    use=r2<p.rc^2; i=i(use); j=j(use); r=r(use,:); shift=shift(use,:); r2=r2(use);
    s6=(p.sigma^2./r2).^3; sc6=(p.sigma/p.rc)^6;
    U=sum(4*p.epsilon*(s6.^2-s6)-4*p.epsilon*(sc6^2-sc6));
    fp=bsxfun(@times,24*p.epsilon*(2*s6.^2-s6)./r2,r);
    for a=1:3, F(:,a)=accumarray([i;j],[fp(:,a);-fp(:,a)],[N 1]); end
    W=r'*fp;
    if cfg.nmol==N,Wmol=W;
    else
      C=zeros(cfg.nmol,3);
      for a=1:3,C(:,a)=accumarray(cfg.mol,cfg.m.*q(:,a),[cfg.nmol 1])./cfg.molmass;end
      R=C(cfg.mol(i),:)-C(cfg.mol(j),:)-shift;Wmol=R'*fp;
    end
  end
  if p.orientation~=0
    i=cfg.bonds(:,1); j=cfg.bonds(:,2); r=q(i,:)-q(j,:); r2=sum(r.^2,2); z=r(:,3);
    U=U-p.orientation*sum(z.^2./r2);
    fp=bsxfun(@times,-2*p.orientation*z.^2./r2.^2,r);
    fp(:,3)=fp(:,3)+2*p.orientation*z./r2;
    for a=1:3, F(:,a)=F(:,a)+accumarray([i;j],[fp(:,a);-fp(:,a)],[N 1]); end
    W=W+r'*fp; % Internal rotations do not contribute molecular volume work.
  end
  if any(~isfinite([F(:);U;W(:);Wmol(:)])), error('bd:force','Nonfinite force/energy/virial'); end
end
