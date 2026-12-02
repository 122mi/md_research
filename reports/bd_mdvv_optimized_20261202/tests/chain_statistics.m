function r=chain_statistics(a)
% Batch-length sensitivity plus initial-positive paired autocorrelation sum.
  r=struct('n',size(a,1),'mean',mean(a,1),'second',mean(a.^2,1));
  Bvals=[20 40];ses=zeros(2,size(a,2));adj=zeros(size(ses));
  for t=1:2
    B=Bvals(t);m=floor(size(a,1)/B);assert(m>=2);bm=zeros(B,size(a,2));
    for b=1:B,bm(b,:)=mean(a((b-1)*m+1:b*m,:),1);end
    ses(t,:)=std(bm,0,1)/sqrt(B);
    for j=1:size(a,2)
      if max(bm(:,j))-min(bm(:,j))>1e-13*max(1,abs(mean(bm(:,j))))
        z=corrcoef(bm(1:end-1,j),bm(2:end,j));adj(t,j)=z(1,2);
      end
    end
  end
  r.se=max(ses,[],1);r.se20=ses(1,:);r.se40=ses(2,:);r.adjacent20=adj(1,:);r.adjacent40=adj(2,:);
  tau=.5*ones(1,size(a,2));
  for j=1:size(a,2)
    if max(a(:,j))-min(a(:,j))<=1e-13*max(1,abs(r.mean(j))),continue;end
    x=a(:,j)-mean(a(:,j));n=numel(x);zz=real(ifft(abs(fft(x,2^nextpow2(2*n))).^2));rho=zz(1:n)./(n:-1:1)';rho=rho/rho(1);
    for lag=2:2:min(floor(n/4),50000)-1
      pair=rho(lag)+rho(lag+1);if pair<0,break;end;tau(j)=tau(j)+pair;
    end
  end
  r.tau_int=tau;r.block40_over_tau=floor(size(a,1)/40)./tau;
end
