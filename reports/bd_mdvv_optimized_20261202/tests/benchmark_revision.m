function results=benchmark_revision()
% Fixed output cadence, same full physical v returned by every candidate.
 root=fileparts(fileparts(mfilename('fullpath')));addpath(fullfile(root,'matlab'));out=fullfile(root,'evidence','octave');
 schemes={'boundary','twohalf','twohalf_merged'};steps=1000;cadence=10;repeats=5;states={};cfgs={};labels={};
 for C=0:1,for COM=0:1,for NPT=0:1
  label=sprintf('combo-C%d-COM%d-NPT%d',C,COM,NPT);x=load(fullfile(out,[label '-h0.004-r1-T240.mat']));
  verify_trajectory_source(x,root);states{end+1}=x.final_state;cfgs{end+1}=x.cfg;labels{end+1}=label;
 end;end;end
 raw=zeros(repeats,8,3);calls=raw;order=zeros(repeats,3);
 for i=1:8,for j=1:3,advance(states{i},cfgs{i},100,cadence,schemes{j});end;end
 for rep=1:repeats
  seq=circshift(1:3,[0 rep-1]);if mod(rep,2)==0,seq=fliplr(seq);end;order(rep,:)=seq;
  for i=circshift(1:8,[0 rep-1])
   for j=seq
    t=tic;s=advance(states{i},cfgs{i},steps,cadence,schemes{j});raw(rep,i,j)=toc(t);
    calls(rep,i,j)=s.force_evaluations-states{i}.force_evaluations;assert(calls(rep,i,j)==steps*(1+cfgs{i}.pressure));
   end
  end
  fprintf('BENCH repeat%d median seconds%s\n',rep,mat2str(squeeze(raw(rep,:,:)),4));fflush(stdout);
 end
 results=struct('schemes',{schemes},'labels',{labels},'steps',steps,'cadence',cadence,'repeats',repeats,'raw_seconds',raw,'median_seconds',squeeze(median(raw,1)),'range_seconds',cat(3,squeeze(min(raw,[],1)),squeeze(max(raw,[],1))),'execution_order',order,'force_calls',calls,'OU_calls_per_run',[1000 2000 1100],'threads',1,'source_hashes',{source_hashes(root)},'accuracy_evidence','revision-analysis-T240.json and candidate-analysis-T240.json; qualify comparisons by their actual precision status','scope','serial reference timing, equal physical endpoint velocity and output cadence; no production throughput claim');
 f=fopen(fullfile(out,'benchmark-revision.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);save(fullfile(out,'benchmark-revision.mat'),'results');
end
function s=advance(s,c,n,stride,scheme)
 for k=stride:stride:n,s=bd_advance(s,c,stride,scheme);end
end
