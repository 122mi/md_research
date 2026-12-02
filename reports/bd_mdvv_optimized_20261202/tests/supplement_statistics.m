function result=supplement_statistics(comboDuration,triDuration,scheme)
% Raw-second/kinetic-distribution and timestep review, separate from R09 means.
 if nargin<1,comboDuration=240;end;if nargin<2,triDuration=480;end;if nargin<3,scheme='boundary';end
 root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');tag='revision';prefix='';if strcmp(scheme,'merged'),tag='candidate';prefix='merged-';end
 x=load(fullfile(out,sprintf('%s-analysis-T%d.mat',tag,comboDuration)));cases=x.results.cases;
 result=struct('cases',{{}},'refinement',{{}},'all_pass',true,'interpretation','secondary moment compatibility: 5 combined SE plus 5percent reference second; kinetic exact continuum gamma second; not a 5percent error bound');
 for j=1:numel(cases)
  e=cases{j};items={};means=[];ses=[];
  for rep=1:3
   file=fullfile(out,sprintf('%s-h0.004-r%d-T%d.mat',e.name,rep,comboDuration));a=load(file);st=chain_statistics(a.samples.^2);items{rep}=st;means(rep,:)=st.mean;ses(rep,:)=st.se;
  end
  mu=mean(means,1);se=max(sqrt(sum(ses.^2,1))/3,std(means,0,1)/sqrt(3));
  ispt=~isempty(strfind(e.name,'NPT1'));r=dlmread(e.reference_path,'',1+~ispt,0);if ~ispt,r=r(:,2:9);end;ref=chain_statistics(r.^2);
  idx=e.md_indices;ri=e.reference_indices;err=abs(mu(idx)-ref.mean(ri));budget=5*sqrt(se(idx).^2+ref.se(ri).^2)+.05*max(abs(ref.mean(ri)),1e-4);
  f=2*e.kinetic_target;ktarget=f*(f+2)/4;kerr=abs(mu(3)-ktarget);kbudget=5*se(3)+.03*ktarget;
  v=struct('name',e.name,'md_second',mu,'md_second_SE',se,'reference_second',ref,'errors',err,'budgets',budget,'kinetic_second_target',ktarget,'kinetic_second_error',kerr,'kinetic_second_budget',kbudget,'pass',all(err(:)<budget(:))&&kerr<kbudget);
  result.cases{end+1}=v;result.all_pass=result.all_pass&&v.pass;fprintf('SECOND %s pass%d\n',e.name,v.pass);
 end
 if strcmp(scheme,'boundary') && numel(x.results.triatomic)==3
  tri=x.results.triatomic;result.triatomic_kinetic={};
  for j=1:3
   means=[];ses=[];for rep=1:3,a=load(fullfile(out,sprintf('triatomic-C1-COM1-NPT1-h%g-r%d-T%d.mat',tri{j}.h,rep,triDuration)));st=chain_statistics(a.samples(:,3).^2);means(rep)=st.mean;ses(rep)=st.se;end
   mu=mean(means);se=max(sqrt(sum(ses.^2))/3,std(means)/sqrt(3));target=25*27/4;pass=abs(mu-target)<5*se+.03*target;result.triatomic_kinetic{end+1}=struct('h',tri{j}.h,'mean_second',mu,'SE',se,'target',target,'pass',pass);result.all_pass=result.all_pass&&pass;
  end
  for j=1:2
   a=tri{j};b=tri{j+1};idx=[1 2 4 5];delta=abs(a.md.mean(idx)-b.md.mean(idx));se=sqrt(a.md.se(idx).^2+b.md.se(idx).^2);
   v=struct('h_pair',[a.h b.h],'differences',delta,'combined_SE',se,'z',delta./se,'consistent_with_five_SE',all(delta<5*se),'interpretation','no resolved timestep trend at this sampling precision, not an observed convergence order');
   result.refinement{end+1}=v;result.all_pass=result.all_pass&&v.consistent_with_five_SE;fprintf('REFINE %g/%g maxz%.5g\n',a.h,b.h,max(v.z));
  end
 end
 f=fopen(fullfile(out,[tag '-supplement.json']),'w');fprintf(f,'%s\n',jsonencode(result));fclose(f);
end
