function run_matrix(rep,kind)
  if nargin<2,kind='combo';end
  if strcmp(kind,'combo')
    for C=0:1,for COM=0:1,for NPT=0:1,run_ensemble(C,COM,NPT,rep,'combo',.004,240);end;end;end
  else
    for h=[.008 .004 .002],run_ensemble(1,1,1,rep,'triatomic',h,240);end
  end
end
