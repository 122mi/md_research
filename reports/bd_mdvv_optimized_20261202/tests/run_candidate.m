function run_candidate(C,COM,NPT,rep,kind,h,duration)
% Fresh direct-Octave trajectories with source hashes and complete checkpoints.
  if nargin<5,kind='combo';end;if nargin<6,h=.004;end;if nargin<7,duration=240;end
  root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));out=fullfile(root,'evidence','octave');
  if strcmp(kind,'triatomic'),level=find(abs(h-[.008 .004 .002])<1e-12);seed=86000+1000*rep+10*level;
  else,seed=82000+100*C+10*COM+NPT+1000*rep;end
  label=sprintf('merged-%s-C%d-COM%d-NPT%d-h%g-r%d-T%d',kind,C,COM,NPT,h,rep,duration);fn=fullfile(out,[label '.mat']);
  assert(~exist(fn,'file'),'Refusing to overwrite an existing trajectory');
  [s,c,meta]=revision_fixture(kind,C,COM,NPT,h,seed);pre_hash=source_hashes(root);
  warm=round(20/h);steps=round(duration/h);stride=round(.04/h);assert(abs(stride*h-.04)<1e-12);
  samples=zeros(floor(steps/stride),7);row=0;maxg=0;maxjv=0;maxcom=0;maximage=0;maxlogrisk=-Inf;minV=Inf;
  t=tic;
  for k=stride:stride:warm+steps
    s=bd_advance(s,c,stride,'twohalf_merged');
    if mod(k,10000)==0,fprintf('%s step%d/%d elapsed%.2f\n',label,k,warm+steps,toc(t));fflush(stdout);end
    if k>warm && mod(k-warm,stride)==0
      row=row+1;[P,K]=bd_stress(s,c);z2=0;z4=0;
      if strcmp(kind,'triatomic')
        a=s.q(1:3:end,:)-s.q(2:3:end,:);b=s.q(3:3:end,:)-s.q(2:3:end,:);
        z=sum(a.*b,2)./sqrt(sum(a.^2,2).*sum(b.^2,2));z2=mean(z.^2);z4=mean(z.^4);
      end
      V=prod(s.H);Pb=(c.pressure_nu*c.kT+trace(s.Wmol)/3)/V;
      samples(row,:)=[V s.U trace(K)/2 z2 z4 trace(P)/3 Pb];
      if ~isempty(c.bonds)
        [g,J]=bd_geometry(s.q,c);maxg=max(maxg,max(abs(g)./c.bonds(:,3).^2));maxjv=max(maxjv,max(abs(J*s.v(:))));
      end
      if COM,maxcom=max(maxcom,max(abs(sum(c.m.*s.v,1))));end
      reconstruction=s.wrapped+s.image.*s.H;maximage=max(maximage,max(abs(reconstruction(:)-s.q(:))));minV=min(minV,V);
      if NPT,risk=bd_pressure_risk(s,c);maxlogrisk=max(maxlogrisk,risk.log_invalid_probability);end
    end
  end
  post_hash=source_hashes(root);assert(isequal(pre_hash,post_hash),'Source changed during trajectory');
  assert(maxg<1e-10 && maxjv<1e-10 && maxcom<1e-10 && maximage<1e-10);
  final_state=s;cfg=c;elapsed=toc(t);diagnostics=struct('max_relative_g',maxg,'max_Jv',maxjv,'max_momentum',maxcom, ...
    'max_image_error',maximage,'min_volume',minV,'largest_sampled_log_proposal_risk',maxlogrisk,'risk_scope','recorded-state conditional hazard only');
  save('-mat7-binary',fn,'samples','cfg','meta','pre_hash','post_hash','final_state','diagnostics','elapsed','warm','steps','stride');
  f=fopen(fullfile(out,[label '.json']),'w');fprintf(f,'%s\n',jsonencode(struct('label',label,'rows',row,'elapsed',elapsed,'diagnostics',diagnostics,'source_hashes',{post_hash})));fclose(f);
  fprintf('COMPLETE %s samples%d elapsed%.3f\n',label,row,elapsed);
end
