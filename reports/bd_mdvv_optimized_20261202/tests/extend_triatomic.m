function extend_triatomic(rep,duration)
 if nargin<2,duration=240;end
 for h=[.008 .004 .002]
  filename=sprintf('triatomic-C1-COM1-NPT1-h%g-r%d-T%d.mat',h,rep,duration);extend_saved(filename,2*duration);
 end
end
