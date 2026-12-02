function extend_saved(filename,newduration)
% Continue the same predeclared trajectory, retaining previous raw prefix.
 root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');x=load(fullfile(out,filename));
 oldduration=x.steps*x.cfg.dt;assert(newduration==2*oldduration);assert(isequal(x.pre_hash,x.post_hash)&&isequal(x.post_hash,source_hashes(root)));
 newname=regexprep(filename,sprintf('T%d.mat$',round(oldduration)),sprintf('T%d.mat',newduration));fn=fullfile(out,newname);assert(~exist(fn,'file'));
 s=x.final_state;c=x.cfg;samples=[x.samples;zeros(size(x.samples))];row=size(x.samples,1);t=tic;d=x.diagnostics;
 for k=1:x.steps
  s=bd_step(s,c);
  if mod(k,20000)==0,fprintf('EXTEND %s %d/%d elapsed%.2f\n',newname,k,x.steps,toc(t));fflush(stdout);end
  if mod(k,x.stride)==0
   row=row+1;[P,K]=bd_stress(s,c);z2=0;z4=0;
   if strcmp(x.meta.kind,'triatomic')
    a=s.q(1:3:end,:)-s.q(2:3:end,:);b=s.q(3:3:end,:)-s.q(2:3:end,:);z=sum(a.*b,2)./sqrt(sum(a.^2,2).*sum(b.^2,2));z2=mean(z.^2);z4=mean(z.^4);
   end
   V=prod(s.H);samples(row,:)=[V s.U trace(K)/2 z2 z4 trace(P)/3 (c.pressure_nu*c.kT+trace(s.Wmol)/3)/V];
   if ~isempty(c.bonds),[g,J]=bd_geometry(s.q,c);d.max_relative_g=max(d.max_relative_g,max(abs(g)./c.bonds(:,3).^2));d.max_Jv=max(d.max_Jv,max(abs(J*s.v(:))));end
   if c.com,d.max_momentum=max(d.max_momentum,max(abs(sum(c.m.*s.v,1))));end
   r=s.wrapped+s.image.*s.H;d.max_image_error=max(d.max_image_error,max(abs(r(:)-s.q(:))));d.min_volume=min(d.min_volume,V);
   if c.pressure,r=bd_pressure_risk(s,c);d.largest_sampled_log_proposal_risk=max(d.largest_sampled_log_proposal_risk,r.log_invalid_probability);end
  end
 end
 pre_hash=x.pre_hash;post_hash=source_hashes(root);assert(isequal(pre_hash,post_hash));cfg=c;meta=x.meta;final_state=s;diagnostics=d;elapsed=x.elapsed+toc(t);warm=x.warm;steps=2*x.steps;stride=x.stride;
 save('-mat7-binary',fn,'samples','cfg','meta','pre_hash','post_hash','final_state','diagnostics','elapsed','warm','steps','stride');fprintf('COMPLETE EXTEND %s\n',newname);
end
