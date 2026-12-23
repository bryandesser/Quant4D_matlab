function s = panelLetter(k)
% The letter of the k-th panel tile: a, b, ..., z, aa, ab, ... (as the Python
% figure_export.panelLetter, which takes k from 0)
s = '';
while k > 0
    r = mod(k - 1, 26);
    s = [char('a' + r) s];
    k = floor((k - 1)/26);
end
s = string(s);
end
