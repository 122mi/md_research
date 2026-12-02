function [P,K,Wc] = bd_stress(state,cfg)
% Physical stress: kinetic + potential + instantaneous physical constraint W.
% OU/COM impulses are excluded. K is the tensor sum_i m_i v_i outer v_i.
  q=state.q; v=state.v; K=v'*bsxfun(@times,cfg.m,v); Wc=zeros(3);
  if ~isempty(cfg.bonds)
    if cfg.disjoint_bonds
      i=cfg.bonds(:,1); j=cfg.bonds(:,2); r=q(i,:)-q(j,:);
      rhs=sum(r.*(bsxfun(@rdivide,state.F(i,:),cfg.m(i))-bsxfun(@rdivide,state.F(j,:),cfg.m(j))),2)+sum((v(i,:)-v(j,:)).^2,2);
      fc=bsxfun(@times,-rhs./(sum(r.^2,2).*(1./cfg.m(i)+1./cfg.m(j))),r);
      Wc=r'*fc;
    else
      [~,J,b]=bd_geometry(q,cfg,v); invm=repmat(1./cfg.m,3,1);
      G=J*spdiags(invm,0,numel(invm),numel(invm))*J';
      fc=reshape(-J'*(G\(J*(invm.*state.F(:))+b)),size(q));
      Wc=q'*fc;
    end
  end
  P=(K+state.W+Wc)/prod(state.H);
end
