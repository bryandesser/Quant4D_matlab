function writeSessionFile(path, text)
% Write a session file all at once: a half-written file never replaces a good one
tmp = path + ".part";
fid = fopen(tmp, "w", "n", "UTF-8");
if fid < 0
    error("Quant4D:session", "Cannot write %s", path)
end
fwrite(fid, char(text), "char");
fclose(fid);
movefile(tmp, path, "f");
end
