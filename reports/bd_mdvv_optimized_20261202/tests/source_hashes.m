function h=source_hashes(root)
  files=dir(fullfile(root,'matlab','*.m'));h=cell(numel(files),2);
  for k=1:numel(files),h{k,1}=files(k).name;h{k,2}=hash('sha256',fileread(fullfile(files(k).folder,files(k).name)));end
end
