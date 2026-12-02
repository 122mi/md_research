function results=analyze_revision(duration,scheme,triduration)
  if nargin<1,duration=240;end;if nargin<2,scheme='boundary';end
  if nargin<3,triduration=duration;end
  prefix='';analysis_prefix='revision';if strcmp(scheme,'merged'),prefix='merged-';analysis_prefix='candidate';end
  root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');native=fullfile(fileparts(root),'bd_mdvv_underdamped_20261201','evidence','lammps');
  results=struct('duration',duration,'triatomic_duration',triduration,'cases',{{}},'triatomic',{{}},'all_pass',true,'interpretation','finite-sample compatibility and approximate 95-percent bias bounds, not exact sampling proof');
  for C=0:1,for COM=0:1,for NPT=0:1
    label=[prefix sprintf('combo-C%d-COM%d-NPT%d',C,COM,NPT)];items=cell(1,3);
    for rep=1:3
      f=fullfile(out,sprintf('%s-h0.004-r%d-T%d.mat',label,rep,duration));assert(exist(f,'file')==2,['Missing ' f]);x=load(f);verify_trajectory_source(x,root);
      items{rep}=chain_statistics(x.samples);G=x.meta.G;ndof=3*x.meta.N-size(x.meta.bonds,1)-3*COM;
    end
    md=combine(items);ref=struct();
    if NPT
      file=fullfile(root,'evidence','lammps',sprintf('mc-combo-C%d-COM%d-r1-n1000000.stats',C,COM));a=dlmread(file,'',1,0);ref=chain_statistics(a);idx=[1 2];ri=[1 2];
    else
      file=fullfile(native,sprintf('combo_C%d_COM%d_NPT0.stats',C,COM));a=dlmread(file,'',2,0);a=a(:,2:9);ref=chain_statistics(a);idx=2;ri=2;
    end
    delta=abs(md.mean(idx)-ref.mean(ri));se=sqrt(md.se(idx).^2+ref.se(ri).^2);bound=delta+2*se;
    limits=.02*G*ones(size(idx));if NPT,limits(1)=.08*abs(ref.mean(1));end
    kinerr=abs(md.mean(3)-ndof/2);kinbound=kinerr+2*md.se(3);kinlimit=.05*(ndof/2);
    entry=struct('name',label,'md',md,'reference',ref,'reference_path',file,'reference_indices',ri,'md_indices',idx, ...
      'errors',delta,'combined_SE',se,'approx95_bias_bounds',bound,'precision_limits',limits, ...
      'compatibility',all(delta<5*se+.02*max(abs(ref.mean(ri)),1e-3)), ...
      'kinetic_target',ndof/2,'kinetic_bound',kinbound,'kinetic_limit',kinlimit, ...
      'precision_pass',all(bound<limits)&&kinbound<kinlimit,'pass',all(bound<limits)&&kinbound<kinlimit);
    results.cases{end+1}=entry;results.all_pass=results.all_pass&&entry.pass;fprintf('%s precision%d bounds%s lim%s K%.4g/%.4g\n',label,entry.pass,mat2str(bound,4),mat2str(limits,4),kinbound,kinlimit);
  end;end;end
  mcfile=fullfile(root,'evidence','lammps','mc-triatomic-C1-COM1-r1-n1000000.stats');
  if strcmp(scheme,'boundary') && exist(mcfile,'file')
    a=dlmread(mcfile,'',1,0);ref=chain_statistics(a);
    for h=[.008 .004 .002]
      items=cell(1,3);present=true;
      for rep=1:3
        f=fullfile(out,sprintf('triatomic-C1-COM1-NPT1-h%g-r%d-T%d.mat',h,rep,triduration));if ~exist(f,'file'),present=false;break;end
        x=load(f);verify_trajectory_source(x,root);items{rep}=chain_statistics(x.samples);
      end
      if ~present,results.all_pass=false;continue;end
      md=combine(items);idx=[1 2 4 5];ri=1:4;delta=abs(md.mean(idx)-ref.mean(ri));se=sqrt(md.se(idx).^2+ref.se(ri).^2);bounds=delta+2*se;limits=[.08*abs(ref.mean(1)) .02*4 .035 .035];
      kinbound=abs(md.mean(3)-12.5)+2*md.se(3);
      e=struct('h',h,'md',md,'reference',ref,'errors',delta,'combined_SE',se,'approx95_bias_bounds',bounds,'precision_limits',limits,'kinetic_target',12.5,'kinetic_bound',kinbound,'kinetic_limit',.625,'pass',all(bounds<limits)&&kinbound<.625);
      results.triatomic{end+1}=e;results.all_pass=results.all_pass&&e.pass;fprintf('triatomic h%g precision%d bounds%s lim%s\n',h,e.pass,mat2str(bounds,4),mat2str(limits,4));
    end
  elseif strcmp(scheme,'boundary'),results.all_pass=false;end
  if strcmp(scheme,'boundary'),results.all_pass=results.all_pass&&numel(results.cases)==8&&numel(results.triatomic)==3;else,results.all_pass=results.all_pass&&numel(results.cases)==8;end
  f=fopen(fullfile(out,sprintf('%s-analysis-T%d.json',analysis_prefix,duration)),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);save(fullfile(out,sprintf('%s-analysis-T%d.mat',analysis_prefix,duration)),'results');
end
function r=combine(items)
  mu=cell2mat(cellfun(@(x)x.mean,items,'UniformOutput',false)');se=cell2mat(cellfun(@(x)x.se,items,'UniformOutput',false)');
  within=sqrt(sum(se.^2,1))/numel(items);between=std(mu,0,1)/sqrt(numel(items));
  r=struct('mean',mean(mu,1),'se',max(within,between),'within_chain_SE',within,'between_seed_SE',between,'chain_means',mu,'chains',{items},'independent_seeds',numel(items));
end
