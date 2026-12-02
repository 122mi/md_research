function [q,vhalf] = bd_shake(qold,qtrial,vhalf,cfg)
% Old-normal SHAKE Newton solve; its displacement changes drift velocity /h.
  q=qtrial; if isempty(cfg.bonds), return; end
  N=size(q,1); i=cfg.bonds(:,1); j=cfg.bonds(:,2); r0=qold(i,:)-qold(j,:);
  l2=cfg.bonds(:,3).^2; converged=false;
  if ~cfg.disjoint_bonds
    [~,J0]=bd_geometry(qold,cfg); invm=repmat(1./cfg.m,3,1);
  end
  for it=1:cfg.maxiter
    r=q(i,:)-q(j,:); g=(sum(r.^2,2)-l2)/2;
    if max(abs(g)./l2)<cfg.tol, converged=true; break; end
    if cfg.disjoint_bonds
      den=sum(r.*r0,2).*(1./cfg.m(i)+1./cfg.m(j));
      if any(abs(den)<eps*l2), error('bd:shake','Singular SHAKE Newton derivative'); end
      dl=-g./den;
      q(i,:)=q(i,:)+bsxfun(@times,dl./cfg.m(i),r0);
      q(j,:)=q(j,:)-bsxfun(@times,dl./cfg.m(j),r0);
    else
      [~,J]=bd_geometry(q,cfg); A=J*spdiags(invm,0,3*N,3*N)*J0';
      if bd_rcond(A)<1e-14, error('bd:shake','Singular SHAKE Newton derivative'); end
      q=reshape(q(:)+invm.*(J0'*(A\(-g))),N,3);
    end
    if any(~isfinite(q(:))), error('bd:shake','Nonfinite SHAKE iterate'); end
  end
  if ~converged, error('bd:shake','SHAKE did not converge; full step rejected'); end
  vhalf=vhalf+(q-qtrial)/cfg.dt;
end
