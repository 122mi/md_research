function v=verify_trajectory_source(x,root)
% Exact hashes, or strictly audited branch-preserving rcond threshold change.
 assert(isequal(x.pre_hash,x.post_hash),'Trajectory source changed during collection');
 current=source_hashes(root);old=x.post_hash;assert(isequal(old(:,1),current(:,1)));
 changed=find(~strcmp(old(:,2),current(:,2)));
 v=struct('exact_hash_match',isempty(changed),'branch_preserving_only',false,'constraint_rows',size(x.cfg.bonds,1));
 if isempty(changed),return;end
 assert(numel(changed)==1&&strcmp(old{changed,1},'bd_rcond.m'),'Affected trajectory source requires new sampling');
 before=fileread(fullfile(root,'evidence','engineering-red','bd_rcond-before.m'));
 after=fileread(fullfile(root,'matlab','bd_rcond.m'));
 assert(strcmp(after,strrep(before,'size(A,1)<=32','size(A,1)<=128')),'Unreviewed rcond source change');
 assert(strcmp(hash('sha256',before),old{changed,2}));
 assert(size(x.cfg.bonds,1)<=32,'Changed solver branch requires fresh sampling');
 % All dynamic Gram/Newton matrices have exactly E rows. E<=32 always used
 % dense rcond before and after; the literal calculation and every other
 % module are identical. No saved raw hashes are rewritten.
 v.branch_preserving_only=true;v.old_rcond_hash=old{changed,2};v.current_rcond_hash=current{changed,2};
end
