function result=check_secondary_mixing(duration,scheme)
 if nargin<1,duration=240;end;if nargin<2,scheme='boundary';end
 root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');tag='revision';if strcmp(scheme,'merged'),tag='candidate';end
 a=load(fullfile(out,sprintf('%s-analysis-T%d.mat',tag,duration)));result=struct('items',{{}},'scope','secondary raw-square and reference correlation diagnostics; approximate batch uncertainty, not independent-regime proof');
 for k=1:numel(a.results.cases)
  e=a.results.cases{k};idx=unique([e.md_indices(:)' 3]);ch={};
  for rep=1:3
   x=load(fullfile(out,sprintf('%s-h0.004-r%d-T%d.mat',e.name,rep,duration)));s=chain_statistics(x.samples(:,idx).^2);ch{rep}=s;
  end
  e2=struct('name',e.name,'indices',idx,'square_chains',{ch});result.items{end+1}=e2;
 end
 if strcmp(scheme,'boundary')
  for k=1:numel(a.results.triatomic)
   e=a.results.triatomic{k};idx=[1 2 3 4 5];ch={};
   for rep=1:3,x=load(fullfile(out,sprintf('triatomic-C1-COM1-NPT1-h%g-r%d-T%d.mat',e.h,rep,a.results.triatomic_duration)));ch{rep}=chain_statistics(x.samples(:,idx).^2);end
   result.items{end+1}=struct('name',sprintf('triatomic-h%g',e.h),'indices',idx,'square_chains',{ch});
  end
 end
 f=fopen(fullfile(out,[tag '-square-mixing.json']),'w');fprintf(f,'%s\n',jsonencode(result));fclose(f);
end
