function results=audit_sampling(duration,scheme)
% Secondary correlation and second-moment review, separate from frozen R09.
 if nargin<1,duration=240;end;if nargin<2,scheme='boundary';end
 root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');prefix='';tag='revision';if strcmp(scheme,'merged'),prefix='merged-';tag='candidate';end
 a=jsondecode(fileread(fullfile(out,sprintf('%s-analysis-T%d.json',tag,duration))));cases=num2cell(a.cases);if strcmp(scheme,'boundary')&&~isempty(a.triatomic),cases=[cases(:);num2cell(a.triatomic(:))];end
 results=struct('cases',{{}},'interpretation','secondary diagnostics, not a pre-registered confidence-coverage proof; block20>=5tau, abs lag1<=.6, SE20/SE40 within factor2 flag strong residual correlation');
 for i=1:numel(cases)
  e=cases{i};if isfield(e,'name'),name=e.name;idx=e.md_indices(:)';ri=e.reference_indices(:)';ref=e.reference;else,name=sprintf('triatomic-h%g',e.h);idx=[1 2 4 5];ri=1:4;ref=e.reference;end
  worst=Inf;adj=0;ratio=1;
  chains=e.md.chains;
  for k=1:numel(chains)
   ch=chains(k);worst=min(worst,min(2*ch.block40_over_tau([idx 3])));adj=max(adj,max(abs(ch.adjacent20([idx 3]))));
   s20=ch.se20([idx 3]);s40=ch.se40([idx 3]);valid=max(s20,s40)>1e-12;ratio=max(ratio,max(max(s20(valid),s40(valid))./min(s20(valid),s40(valid))));
  end
  worst=min(worst,min(2*ref.block40_over_tau(ri)));adj=max(adj,max(abs(ref.adjacent20(ri))));
  e2=struct('name',name,'min_block20_over_tau',worst,'max_abs_adjacent20',adj,'max_SE_ratio',ratio,'no_strong_correlation_flag',worst>=5&&adj<=.6&&ratio<=2);
  results.cases{end+1}=e2;fprintf('%s block20/tau%.4g adj%.4g SEratio%.4g adequate%d\n',name,worst,adj,ratio,e2.no_strong_correlation_flag);
 end
 f=fopen(fullfile(out,sprintf('%s-sampling-T%d.json',tag,duration)),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);
end
