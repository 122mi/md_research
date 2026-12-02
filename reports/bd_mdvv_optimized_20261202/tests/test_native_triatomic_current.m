function result=test_native_triatomic_current()
 root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));G=4;q=zeros(3*G,3);b=[];
 for g=1:G,ix=3*g-2:3*g;q(ix,:)=[4*g 0 0;4*g+1 0 0;4*g+1 1 0];b=[b;ix(1) ix(2) 1;ix(2) ix(3) 1];end
 raw=struct('m',repmat([1;.2;1],G,1),'bonds',b,'mol',kron((1:G)',ones(3,1)),'dt',.005,'gamma',2,'com',false,'particle_seed',99501);
 [s,c]=bd_init(q,zeros(size(q)),[100 100 100],raw);samples=zeros(10000,2);row=0;
 for t=1:110000
  s=bd_step(s,c);
  if t>10000&&mod(t,10)==0
   a=s.q(1:3:end,:)-s.q(2:3:end,:);z=s.q(3:3:end,:)-s.q(2:3:end,:);cs=sum(a.*z,2);row=row+1;samples(row,:)=[mean(cs.^2),mean(cs.^4)];
  end
 end
 md=chain_statistics(samples);x=linspace(-1,1,100001);rho=sqrt(36-25*x.^2);target=[trapz(x,rho.*x.^2),trapz(x,rho.*x.^4)]/trapz(x,rho);
 native=jsondecode(fileread(fullfile(fileparts(root),'bd_mdvv_underdamped_20261201','evidence','lammps','triatomic-comparison.json')));
 delta=abs(md.mean-native.mean(:)');se=sqrt(md.se.^2+native.SE(:)'.^2);bound=abs(md.mean-target)+2*md.se;
 result=struct('md',md,'target',target,'native',struct('mean',native.mean,'SE',native.SE,'dt',native.dt,'gamma',native.gamma),'native_differences',delta,'combined_SE',se,'approx95_analytic_bias_bounds',bound,'pass',all(delta<5*se+.01)&&all(bound<.035),'source_hashes',{source_hashes(root)});
 assert(result.pass);f=fopen(fullfile(root,'evidence','lammps','current-triatomic-native.json'),'w');fprintf(f,'%s\n',jsonencode(result));fclose(f);disp(result);
end
