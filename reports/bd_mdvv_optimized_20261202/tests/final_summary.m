function results=final_summary()
 root=fileparts(fileparts(mfilename('fullpath')));out=fullfile(root,'evidence','octave');results=struct();
 a=load(fullfile(out,'engineering-old.mat'));b=load(fullfile(out,'engineering-new.mat'));diffs=zeros(3,2);
 for k=1:3,diffs(k,1)=max(abs(a.items{k}.state.q(:)-b.items{k}.state.q(:)));diffs(k,2)=max(abs(a.items{k}.state.v(:)-b.items{k}.state.v(:)));end
 results.initial_engineering_state_errors=diffs;assert(max(diffs(:))<1e-10);
 for v={'old','new'},raw=zeros(5,3);for r=1:5,x=load(fullfile(out,sprintf('engineering-%s-repeat%d.mat',v{1},r)));raw(r,:)=x.rawtime;end;results.(v{1})=struct('raw',raw,'median',median(raw),'range',[min(raw);max(raw)]);end
 results.relative_reduction=1-results.new.median./results.old.median;
 final_errors=zeros(5,3,2);for rep=1:5,a=load(fullfile(out,sprintf('engineering-old-repeat%d.mat',rep)));b=load(fullfile(out,sprintf('engineering-new-repeat%d.mat',rep)));for k=1:3,final_errors(rep,k,1)=max(abs(a.items{k}.state.q(:)-b.items{k}.state.q(:)));final_errors(rep,k,2)=max(abs(a.items{k}.state.v(:)-b.items{k}.state.v(:)));end;end
 results.final_engineering_state_errors=final_errors;assert(max(final_errors(:))<1e-10);
 ff=[dir(fullfile(out,'combo-*.mat'));dir(fullfile(out,'merged-combo-*.mat'));dir(fullfile(out,'triatomic-*-T480.mat'))];diag={};
 for k=1:numel(ff),x=load(fullfile(ff(k).folder,ff(k).name));proof=verify_trajectory_source(x,root);diag{end+1}=struct('file',ff(k).name,'source_proof',proof,'diagnostics',x.diagnostics);end
 results.trajectory_diagnostics=diag;f=fopen(fullfile(out,'final-summary.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);disp(results.relative_reduction);
end
