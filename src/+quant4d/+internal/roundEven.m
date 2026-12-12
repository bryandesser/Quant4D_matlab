function y = roundEven(x)
% Round halves to even using an exact half-integer comparison.
lo = floor(x);
fraction = x - lo;
y = lo + (fraction > 0.5 | (fraction == 0.5 & mod(lo, 2) ~= 0));
end
