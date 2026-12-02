function engineering_version(version,do_timing,rep_id)
 if nargin<2,do_timing=false;end;if nargin<3,rep_id=0;end
 root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');
 if strcmp(version,'old'),code=fullfile(fileparts(root),'bd_mdvv_underdamped_20261201','matlab');else,code=fullfile(root,'matlab');end
 if strcmp(version,'hybrid'),code=fullfile(root,'evidence','engineering-red','hybrid');end
 addpath(code,'-begin');items={};rawtime=zeros(1,3);
 for fixture=1:3
  if fixture==1
   G=8;q=kron([(1:G)' zeros(G,2)],ones(2,1))+repmat([-.2 0 0;.2 0 0],G,1);m=ones(16,1);b=[(1:2:16)' (2:2:16)' .4*ones(G,1)];mol=kron((1:G)',ones(2,1));
  elseif fixture==2
   N=41;q=zeros(N,3);for k=2:N,q(k,:)=q(k-1,:)+[mod(k,2) mod(k+1,2) 0];end
   m=1+(1:N)'/N;b=[(1:N-1)' (2:N)' ones(N-1,1)];mol=ones(N,1);
  else
   N=128;q=[(1:N)' zeros(N,2)];m=ones(N,1);b=zeros(0,3);mol=(1:N)';
  end
  raw=struct('m',m,'bonds',b,'mol',mol,'dt',.001,'com',true,'recenter',true,'pressure_measure','translation_quotient');
  [initial,c]=bd_init(q,zeros(size(q)),[256 256 256],raw);s=initial;for k=1:100,s=bd_step(s,c);end
  items{fixture}=struct('state',s,'cfg',c,'code',code);
  if do_timing
   s=initial;for k=1:100,s=bd_step(s,c);end
   for rep=1:1,t=tic;s=initial;for k=1:1000,s=bd_step(s,c);end;rawtime(rep,fixture)=toc(t);end
  end
 end
 suffix='';if rep_id>0,suffix=sprintf('-repeat%d',rep_id);end
 save('-mat7-binary',fullfile(out,['engineering-' version suffix '.mat']),'items','rawtime','do_timing');disp(rawtime);
end
