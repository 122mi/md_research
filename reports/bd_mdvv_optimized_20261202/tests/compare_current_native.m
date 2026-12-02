function results=compare_current_native()
root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));out=fullfile(fileparts(root),'bd_mdvv_underdamped_20261201','evidence','lammps');
results=struct();
p=struct('type','lj','epsilon',.3,'sigma',.5,'rc',1);
q=[.1,.4,.8;4,.52,.72;2,1.8,2.1;2.6,2,2.3];[s,c]=bd_init(q,zeros(4,3),[4.4 4.4 4.4],struct('m',ones(4,1),'potential',p));
a=read_dump(fullfile(out,'component.final'));nativeF=a(:,5:7);[F,U,W]=bd_force(q,s.H,c);txt=fileread(fullfile(out,'component.log'));t=regexp(txt,'\n\s*0\s+([-+\deE.]+)\s+([-+\deE.]+)\s+([-+\deE.]+)\s+([-+\deE.]+)\s+([-+\deE.]+)\s+([-+\deE.]+)\s+([-+\deE.]+)\s*\n','tokens','once');z=cellfun(@str2double,t);NW=[z(2) z(5) z(6);z(5) z(3) z(7);z(6) z(7) z(4)]*4.4^3;
results.component=struct('force_maxerr',max(abs(F(:)-nativeF(:))),'energy_error',abs(U-z(1)),'virial_maxerr',max(abs(W(:)-NW(:))),'class','component/property: shifted LJ+PBC same potential');
q=[4.3 1 1;4.7 1 1;1.5 1.2 1.1;1.9 1.2 1.1];v=[.1 .2 .3;.1 -.2 -.1;-.2 .1 .1;-.2 -.1 .2];c=struct('m',ones(4,1),'bonds',[1 2 .4;3 4 .4],'mol',[1;1;2;2],'dt',.001,'gamma',0,'potential',p,'tol',1e-13);
[s,c]=bd_init(q,v,[4.4 4.4 4.4],c);for k=1:20,s=bd_step(s,c);end
a=read_dump(fullfile(out,'deterministic.final'));nv=bd_project(a(:,2:4),a(:,5:7),c);results.deterministic=struct('native_velocity_projected_error',max(abs(s.v(:)-nv(:))),'q_maxerr',max(abs(s.q(:)-reshape(a(:,2:4),[],1))),'v_maxerr',max(abs(s.v(:)-reshape(a(:,5:7),[],1))),'class','deterministic position map; native v requires explicit output-layer tangent projection; raw v not equivalent');
a=read_dump(fullfile(out,'deterministic.continued'));b=read_dump(fullfile(out,'deterministic.restarted'));results.restart=struct('maxerr',max(abs(a(:)-b(:))),'class','native deterministic same-runtime restart; native langevin RNG continuation not claimed');

assert(results.component.force_maxerr<1e-10 && results.component.energy_error<1e-10 && results.component.virial_maxerr<1e-10);
assert(results.deterministic.q_maxerr<1e-10 && results.deterministic.native_velocity_projected_error<1e-10);
results.current_hashes=source_hashes(root);results.reference_root=out;
f=fopen(fullfile(root,'evidence','lammps','current-component-comparison.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);disp(results);
end
function a=read_dump(fn)
t=fileread(fn);p=strfind(t,'ITEM: ATOMS');s=t(p(end):end);i=strfind(s,sprintf('\n'));s=s(i(1)+1:end);rows=strsplit(strtrim(s),sprintf('\n'));a=[];for k=1:numel(rows),a(k,:)=sscanf(rows{k},'%f')';end;a=sortrows(a,1);
end
