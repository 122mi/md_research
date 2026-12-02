function results=check_kernel_relation()
% Independent linear-kernel check of the claimed stationary q/v relationship.
 k=2;m=1.5;h=.1;gamma=.7;kT=.8;c=exp(-gamma*h);d=1-h*h*k/(2*m);b=-h*k/m*(1-h*h*k/(4*m));
 Q=[d h;b d];O=diag([1 c]);Oh=diag([1 sqrt(c)]);No=diag([0 (1-c*c)*kT/m]);Nh=diag([0 (1-c)*kT/m]);
 A=Q*O;N=Q*No*Q';S=reshape((eye(4)-kron(A,A))\N(:),2,2);
 A2=Oh*Q*Oh;N2=Oh*Q*Nh*Q'*Oh+Nh;S2=reshape((eye(4)-kron(A2,A2))\N2(:),2,2);
 mapped=Oh*S*Oh+Nh;err=max(abs(mapped(:)-S2(:)));assert(err<1e-12);assert(abs(S(1,1)-S2(1,1))<1e-12);
 results=struct('boundary_covariance',S,'twohalf_covariance',S2,'post_half_O_covariance',mapped,'max_error',err,'scope','stationary linear Markov-kernel identity; not global fatal-barostat invariant proof');
 root=fileparts(fileparts(mfilename('fullpath')));f=fopen(fullfile(root,'evidence','octave','kernel-relation.json'),'w');fprintf(f,'%s\n',jsonencode(results));fclose(f);disp(results);
end
