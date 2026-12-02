function [g,J,b] = bd_geometry(q,cfg,v)
% Distance constraints g=(r.r-l^2)/2, with columns matching q(:).
% q is unwrapped; an internal bond is never minimum-image replaced.
  N=size(q,1); E=size(cfg.bonds,1); b=zeros(E,1);
  if E==0, g=zeros(0,1); J=sparse(0,3*N); return; end
  i=cfg.bonds(:,1); j=cfg.bonds(:,2); r=q(i,:)-q(j,:);
  g=(sum(r.^2,2)-cfg.bonds(:,3).^2)/2;
  if nargout<2,return;end
  row=repmat((1:E)',1,6); col=[i i+N i+2*N j j+N j+2*N]; val=[r -r];
  J=sparse(row(:),col(:),val(:),E,3*N);
  if nargin>=3, b=sum((v(i,:)-v(j,:)).^2,2); end
end
