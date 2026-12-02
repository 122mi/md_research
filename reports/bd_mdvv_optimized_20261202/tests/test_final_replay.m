function results=test_final_replay()
% Actual final modules replay all saved complete-flow endpoints with old/new
% rcond helper. Source swapping is confined to isolated temporary tool path.
 root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));out=fullfile(root,'evidence','octave');files=[dir(fullfile(out,'combo-*.mat'));dir(fullfile(out,'merged-combo-*.mat'));dir(fullfile(out,'triatomic-*-T480.mat'))];
 isolated=tempname;mkdir(isolated);copyfile(fullfile(root,'evidence','engineering-red','bd_rcond-before.m'),fullfile(isolated,'bd_rcond.m'));
 cleanup=onCleanup(@()rmdir(isolated,'s'));results=struct('cases',{{}},'max_difference',0,'source_hashes',{source_hashes(root)});
 for j=1:numel(files)
  x=load(fullfile(files(j).folder,files(j).name));if ~isfield(x,'samples'),continue;end;proof=verify_trajectory_source(x,root);
  ismerged=~isempty(strfind(files(j).name,'merged-'));scheme='boundary';if ismerged,scheme='twohalf_merged';end
  n=10;new=bd_advance(x.final_state,x.cfg,n,scheme);
  addpath(isolated,'-begin');clear bd_rcond;old=bd_advance(x.final_state,x.cfg,n,scheme);rmpath(isolated);clear bd_rcond;
  assert(isequal(new,old),'Changed small-Gram branch propagation');
  [g,J]=bd_geometry(new.q,x.cfg);if ~isempty(g),assert(max(abs(g)./x.cfg.bonds(:,3).^2)<1e-10&&max(abs(J*new.v(:)))<1e-10);end
  e=struct('file',files(j).name,'steps',n,'scheme',scheme,'exact_state_equal',true,'source_proof',proof);results.cases{end+1}=e;
 end
 results.count=numel(results.cases);assert(results.count>=57);f=fopen(fullfile(out,'final-source-replay.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);fprintf('FINAL_SOURCE_REPLAY %d exact-state endpoints passed\n',results.count);
end
