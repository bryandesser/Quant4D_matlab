function writeBatchLog(path, columns, rows)
% batch_log.csv of a batch run: a header, then one row per file (fields quoted as needed)
fid = fopen(path, "w", "n", "UTF-8");
if fid < 0
    error("Quant4D:batch", "Cannot write %s", path);
end
closer = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", strjoin(csv_quote(columns), ","));
for k = 1:size(rows, 1)
    fprintf(fid, "%s\n", strjoin(csv_quote(rows(k, :)), ","));
end
end

function out = csv_quote(values)
out = string(values);
out(ismissing(out)) = "";
needs = contains(out, [",", """", newline, char(13)]);
out(needs) = """" + replace(out(needs), """", """""") + """";
end
