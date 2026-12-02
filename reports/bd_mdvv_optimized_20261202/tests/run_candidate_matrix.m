function run_candidate_matrix(rep)
  for C=0:1,for COM=0:1,for NPT=0:1,run_candidate(C,COM,NPT,rep,'combo',.004,240);end;end;end
end
