function results=test_sparse_large()
  root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));
  N=161;q=zeros(N,3);for k=2:N,q(k,:)=q(k-1,:)+[mod(k,2) mod(k+1,2) 0];end
  raw=struct('m',1+(1:N)'/N,'bonds',[(1:N-1)' (2:N)' ones(N-1,1)],'mol',ones(N,1),'dt',.001);
  uniform=rand('state');normal=randn('state');[s,c]=bd_init(q,zeros(N,3),[256 256 256],raw);
  assert(isequal(uniform,rand('state'))&&isequal(normal,randn('state')));
  [~,J]=bd_geometry(q,c);im=repmat(1./c.m,3,1);G=J*spdiags(im,0,3*N,3*N)*J';
  v=reshape(sin(1:3*N),N,3);want=reshape(v(:)-im.*(J'*(full(G)\(J*v(:)))),N,3);got=bd_project(q,v,c);
  err=max(abs(want(:)-got(:)));assert(err<1e-12);
  r=bd_rcond(G);assert(r>0&&r<=1);assert(isequal(uniform,rand('state'))&&isequal(normal,randn('state')));
  for k=1:100,s=bd_step(s,c);end
  [g,J]=bd_geometry(s.q,c);assert(max(abs(g))<1e-10 && max(abs(J*s.v(:)))<1e-10);
  assert(isequal(uniform,rand('state'))&&isequal(normal,randn('state')));
  results=struct('N',N,'shared_constraints',N-1,'sparse_rcond',r,'independent_dense_projection_error',err,'g',max(abs(g)),'Jv',max(abs(J*s.v(:))),'caller_rng_preserved',true,'source_hashes',{source_hashes(root)});
  f=fopen(fullfile(root,'evidence','octave','large-sparse.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);disp(results);
end
