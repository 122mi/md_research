function v = bd_project(q,v,cfg)
% Orthogonal projection in the mass metric onto bond/COM velocity space.
  if ~isempty(cfg.bonds)
    i=cfg.bonds(:,1); j=cfg.bonds(:,2); r=q(i,:)-q(j,:);
    if cfg.disjoint_bonds
      lambda=sum(r.*(v(i,:)-v(j,:)),2)./(sum(r.^2,2).*(1./cfg.m(i)+1./cfg.m(j)));
      v(i,:)=v(i,:)-bsxfun(@times,lambda./cfg.m(i),r);
      v(j,:)=v(j,:)+bsxfun(@times,lambda./cfg.m(j),r);
    else
      [~,J]=bd_geometry(q,cfg); invm=repmat(1./cfg.m,3,1);
      G=J*spdiags(invm,0,numel(invm),numel(invm))*J';
      [R,flag]=chol(G); if flag, error('bd:singular','Constraint Gram matrix is singular'); end
      v=reshape(v(:)-invm.*(J'*(R\(R'\(J*v(:))))),size(v));
    end
  end
  if cfg.com, v=bsxfun(@minus,v,sum(bsxfun(@times,cfg.m,v),1)/sum(cfg.m)); end
  if any(~isfinite(v(:))), error('bd:nonfinite','Nonfinite projected velocity'); end
end
