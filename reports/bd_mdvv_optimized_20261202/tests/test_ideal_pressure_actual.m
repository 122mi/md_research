function results=test_ideal_pressure_actual()
% Actual bd_pressure execution, no vectorized copy. Plan: 3 seeds each target.
 root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));out=fullfile(root,'evidence','octave');results=struct('cases',{{}});
 for measure={'full','translation_quotient'}
  name=measure{1};nu=8-double(strcmp(name,'translation_quotient'));means=[];seconds=[];ses=[];v2ses=[];allstats={};
  for rep=1:3
   raw=struct('m',ones(8,1),'com',true,'recenter',true,'pressure',true,'pressure_measure',name,'dt',.01,'kappa',10,'P0',.1,'pressure_seed',98000+rep);
   q=[(1:8)' zeros(8,2)];[s,c]=bd_init(q,zeros(8,3),[4.4 4.4 4.4],raw);a=zeros(4000,2);row=0;
   for t=1:42000
    s=bd_pressure(s,c);
    if t>2000 && mod(t,10)==0,row=row+1;V=prod(s.H);a(row,:)=[V (V-(nu+1)*10)^2];end
   end
   st=chain_statistics(a);means(rep)=st.mean(1);seconds(rep)=st.mean(2);ses(rep)=st.se(1);v2ses(rep)=st.se(2);allstats{rep}=st;
  end
  target=(nu+1)*10;vartarget=(nu+1)*100;SE=max(sqrt(sum(ses.^2))/3,std(means)/sqrt(3));vSE=max(sqrt(sum(v2ses.^2))/3,std(seconds)/sqrt(3));
  bound=abs(mean(means)-target)+2*SE;vbound=abs(mean(seconds)-vartarget)+2*vSE;
  pass=bound<.1*target&&vbound<.25*vartarget;assert(pass,'Actual ideal volume moment precision failed');
  e=struct('measure',name,'mean',mean(means),'target',target,'SE',SE,'mean_bias_bound',bound,'mean_limit',.1*target,'central_second_about_target',mean(seconds),'variance_target',vartarget,'second_SE',vSE,'second_bias_bound',vbound,'second_limit',.25*vartarget,'chains',{allstats},'pass',pass);results.cases{end+1}=e;fprintf('ACTUAL_IDEAL %s mean%.6g bound%.5g second%.6g bound%.5g\n',name,e.mean,bound,e.central_second_about_target,vbound);fflush(stdout);
 end
 results.source_hashes=source_hashes(root);f=fopen(fullfile(out,'ideal-pressure-actual.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);
end
