function value = evalMaskFormula(formula, masks)
%EVALMASKFORMULA  Evaluate the formula of a "Math" custom detector, without eval.
%   value = quant4d.evalMaskFormula(formula, masks) evaluates the MATLAB-style expression
%   FORMULA, in which each mask ID (A, B, ..., AB) is the field of that name in the struct
%   MASKS, and returns the result (the caller broadcasts it to the pattern size).
%
%   The formula used to go to eval with the IDs replaced by app.masks.Custom.<ID>, which ran
%   whatever was typed. This parser takes the subset of MATLAB that makes sense for masks,
%   the same as the Python version (callbacks/compute/mask_math.py):
%
%     numbers, pi, eps, Inf, NaN, true, false; mask IDs
%     + - .* ./ .^ * / ^   == ~= < <= > >=   & | ~ && ||   ' .'
%     ranges a:b, a:s:b; indexing A(1:3,:), A(end,2:end), A(k); [A, B; C D]
%     abs sqrt exp log log2 log10 sin cos tan round floor ceil fix sign mod rem max min
%     sum mean any all rot90 fliplr flipud circshift transpose double single logical not
%     and or xor zeros ones numel size isnan isinf
%
%   Errors are thrown with the ID "Quant4D:maskMath" and a message for the user.

if ~(ischar(formula) || isstring(formula) || iscellstr(formula)) || ~isstruct(masks)
    error("Quant4D:maskMath", "evalMaskFormula(formula, masks): formula text and a struct of masks.")
end

tokens = tokenize(join(string(formula), " "));
pos = 1;
endStack = [];
if isempty(tokens.val)
    fail("The formula is empty.")
end
value = valueExpr();
if pos <= numel(tokens.val)
    fail("Unexpected '%s'.", tokens.val(pos))
end
if ~(isnumeric(value) || islogical(value))
    fail("The formula does not give a mask.")
end

    %% Grammar (lowest precedence first), as MATLAB
    function v = expr(level)
        levels = {["||"], ["&&"], ["|"], ["&"], ["==" "~=" "<" "<=" ">" ">="], ["+" "-"], ["*" "/" ".*" "./"]};
        if level > numel(levels)
            v = unary();
            return
        end
        v = expr(level + 1);
        while ismember(peek(0), levels{level})
            op = take("");
            v = binary(op, v, expr(level + 1));
        end
    end

    function v = unary()
        op = peek(0);
        if op == "-" || op == "+"
            take("");
            v = unary();
            if op == "-"
                v = -double(v);
            end
        elseif op == "~"
            take("");
            v = ~logical(unary());
        else
            v = powerExpr();
        end
    end

    function v = powerExpr()
        v = postfix();
        while ismember(peek(0), ["^" ".^"])
            op = take("");
            sgn = 1;
            while ismember(peek(0), ["-" "+"])          % 2^-1
                if take("") == "-", sgn = -sgn; end
            end
            e = sgn*double(postfix());
            if op == ".^"
                v = double(v).^e;
            else
                v = double(v)^e;
            end
        end
    end

    function v = postfix()
        v = primary();
        while ismember(peek(0), ["'" ".'"])
            take("");
            v = v.';
        end
    end

    function v = primary()
        [k, t] = peekToken();
        if k == "num"
            take("");
            v = str2double(t);
        elseif t == "("
            take("(");
            v = valueExpr();
            take(")");
        elseif t == "["
            v = matrix();
        elseif k == "id"
            take("");
            if isfield(masks, t)
                v = masks.(t);
                if peek(0) == "("
                    v = index(v);
                end
            elseif t == "end"
                if isempty(endStack)
                    fail("'end' can only be used inside a subscript.")
                end
                v = endStack(end);
            elseif isfield(functionTable(), t)
                f = functionTable();
                args = {};
                if peek(0) == "("
                    args = callArgs();
                end
                try
                    v = feval(f.(t), args{:});
                catch err
                    fail("%s(...): %s", t, err.message)
                end
            elseif isfield(constantTable(), t)
                c = constantTable();
                v = c.(t);
            elseif all(isstrprop(char(t), "upper"))
                fail("Unknown mask ID '%s'.", t)
            else
                fail("Unknown name '%s'.", t)
            end
        elseif t == ""
            fail("The formula ends too early.")
        else
            fail("Unexpected '%s'.", t)
        end
    end

    function args = callArgs()
        take("(");
        args = {};
        if peek(0) ~= ")"
            args{end+1} = valueExpr();
            while peek(0) == ","
                take(",");
                args{end+1} = valueExpr(); %#ok<AGROW>
            end
        end
        take(")");
    end

    % A value that may be a range (1:2:5), but not a bare ':'
    function v = valueExpr()
        v = rangeExpr();
        if ischar(v)
            fail("Unexpected ':'.")
        end
    end

    % A subscript or bracket element: a value, a range a:b / a:s:b, or a bare ':'
    function v = rangeExpr()
        if peek(0) == ":" && ismember(peek(1), ["," ")"])
            take(":");
            v = ':';
            return
        end
        v = expr(1);
        if peek(0) ~= ":"
            return
        end
        take(":");
        second = expr(1);
        if peek(0) == ":"
            take(":");
            v = colon(double(v), double(second), double(expr(1)));
        else
            v = colon(double(v), double(second));
        end
    end

    function v = index(array)
        take("(");
        linear = linearAhead();
        subs = {};
        while true
            n = numel(subs) + 1;
            if linear
                endStack(end+1) = numel(array);
            else
                endStack(end+1) = size(array, n);
            end
            sub = rangeExpr();
            endStack(end) = [];
            if ~ischar(sub)
                checkSubscript(sub, array, linear, n);
            end
            subs{end+1} = sub; %#ok<AGROW>
            if peek(0) == ","
                take(",");
            else
                break
            end
        end
        take(")");
        if ~linear && numel(subs) ~= ndims(array)
            fail("%d subscripts for a %d-D mask.", numel(subs), ndims(array))
        end
        v = array(subs{:});
    end

    function tf = linearAhead()
        depth = 0;
        for j = pos:numel(tokens.val)
            t = tokens.val(j);
            if t == "(" || t == "["
                depth = depth + 1;
            elseif t == ")" || t == "]"
                if depth == 0
                    tf = true;
                    return
                end
                depth = depth - 1;
            elseif t == "," && depth == 0
                tf = false;
                return
            end
        end
        tf = true;
    end

    function v = matrix()
        take("[");
        rows = {};
        row = {};
        while peek(0) ~= "]"
            if peek(0) == ";"
                take(";");
                rows{end+1} = row; %#ok<AGROW>
                row = {};
            elseif peek(0) == ","
                take(",");
            elseif peek(0) == ""
                fail("Missing closing ']'.")
            else
                item = rangeExpr();
                if ischar(item)
                    fail("Unexpected ':' in [...].")
                end
                row{end+1} = item; %#ok<AGROW>
            end
        end
        take("]");
        rows{end+1} = row;
        rows = rows(~cellfun(@isempty, rows));
        if isempty(rows)
            v = zeros(0, 0);
            return
        end
        try
            parts = cellfun(@(r) horzcat(r{:}), rows, "UniformOutput", false);
            v = vertcat(parts{:});
        catch err
            fail("Dimensions do not agree in [...]: %s", err.message)
        end
    end

    %% Tokens
    function t = peek(offset)
        j = pos + offset;
        if j <= numel(tokens.val)
            t = tokens.val(j);
        else
            t = "";
        end
    end

    function [k, t] = peekToken()
        if pos <= numel(tokens.val)
            k = tokens.kind(pos);
            t = tokens.val(pos);
        else
            k = "eof";
            t = "";
        end
    end

    function t = take(expected)
        t = peek(0);
        if expected ~= "" && t ~= expected
            if t == ""
                fail("Expected '%s' at the end.", expected)
            end
            fail("Expected '%s' but found '%s'.", expected, t)
        end
        pos = pos + 1;
    end
end

%% Local functions
function v = binary(op, a, b)
switch op
    case {"||", "|"}
        v = logical(a) | logical(b);
    case {"&&", "&"}
        v = logical(a) & logical(b);
    case "=="
        v = a == b;
    case "~="
        v = a ~= b;
    case "<"
        v = a < b;
    case "<="
        v = a <= b;
    case ">"
        v = a > b;
    case ">="
        v = a >= b;
    case "+"
        v = double(a) + double(b);
    case "-"
        v = double(a) - double(b);
    case ".*"
        v = double(a).*double(b);
    case "./"
        v = double(a)./double(b);
    case "*"
        v = double(a)*double(b);
    case "/"
        if ~isscalar(b)
            fail("'/' needs a scalar divisor; use './' for element-wise division.")
        end
        v = double(a)/double(b);
end
end

function checkSubscript(sub, array, linear, n)
if islogical(sub)
    return
end
if linear
    limit = numel(array);
else
    limit = size(array, n);
end
if any(sub ~= round(sub), "all") || any(sub < 1, "all") || any(sub > limit, "all")
    fail("Index out of range: subscripts must be whole numbers from 1 to %d.", limit)
end
end

function tokens = tokenize(text)
patterns = [ ...
    "num", "^(\d+(\.(?![*/^'])\d*)?|\.\d+)([eE][+-]?\d+)?"; ...   % 2.*A is 2 .* A
    "id",  "^[A-Za-z_]\w*"; ...
    "op",  "^(\.\^|\.\*|\./|\.'|==|~=|<=|>=|&&|\|\||[-+*/^'<>&|~(),;:\[\]])"; ...
    "ws",  "^[ \t]+"; ...
    "nl",  "^(\r?\n)+"];
raw = struct("kind", strings(0, 1), "val", strings(0, 1));
s = char(text);
i = 1;
while i <= numel(s)
    matched = false;
    for p = 1:size(patterns, 1)
        m = regexp(s(i:end), char(patterns(p, 2)), "match", "once");   % char:  when no match
        if ~isempty(m)
            raw.kind(end+1, 1) = patterns(p, 1);
            raw.val(end+1, 1) = string(m);
            i = i + numel(m);
            matched = true;
            break
        end
    end
    if ~matched
        fail("Unexpected character '%s' at position %d.", s(i), i)
    end
end

tokens = struct("kind", strings(0, 1), "val", strings(0, 1));
depth = strings(0, 1);
for k = 1:numel(raw.val)
    kind = raw.kind(k);
    val = raw.val(k);
    inBrackets = ~isempty(depth) && depth(end) == "[";
    if kind == "nl"
        if inBrackets
            tokens = push(tokens, "op", ";");
        end
        continue
    end
    if kind == "ws"
        % inside [...], a space between two operands separates elements:
        % "[a -b]" is two elements but "[a - b]" is one
        if inBrackets && endsOperand(tokens) && k < numel(raw.val)
            nk = raw.kind(k+1);
            nv = raw.val(k+1);
            if k + 2 <= numel(raw.val)
                after = [raw.kind(k+2), raw.val(k+2)];
            else
                after = ["ws", " "];
            end
            starts = ismember(nk, ["num" "id"]) || ismember(nv, ["(" "["]) || ...
                     (nv == "~" && after(2) ~= "=") || (ismember(nv, ["+" "-"]) && after(1) ~= "ws");
            if starts
                tokens = push(tokens, "op", ",");
            end
        end
        continue
    end
    if val == "'" && ~endsOperand(tokens)
        fail("Strings are not supported (a quote must follow a value, to transpose it).")
    end
    if val == "(" || val == "["
        depth(end+1, 1) = val; %#ok<AGROW>
    elseif val == ")" || val == "]"
        if isempty(depth) || (val == ")" && depth(end) ~= "(") || (val == "]" && depth(end) ~= "[")
            fail("Unbalanced '%s'.", val)
        end
        depth(end) = [];
    end
    tokens = push(tokens, kind, val);
end
if ~isempty(depth)
    if depth(end) == "("
        fail("Missing closing ')'.")
    end
    fail("Missing closing ']'.")
end
end

function tokens = push(tokens, kind, val)
tokens.kind(end+1, 1) = kind;
tokens.val(end+1, 1) = val;
end

function tf = endsOperand(tokens)
tf = ~isempty(tokens.val) && (ismember(tokens.kind(end), ["num" "id"]) || ...
     ismember(tokens.val(end), [")" "]" "'" ".'"]));
end

function table = functionTable()
persistent cached
if isempty(cached)
    names = ["abs" "sqrt" "exp" "log" "log2" "log10" "sin" "cos" "tan" "round" "floor" "ceil" ...
             "fix" "sign" "mod" "rem" "max" "min" "sum" "mean" "any" "all" "rot90" "fliplr" ...
             "flipud" "circshift" "transpose" "double" "single" "logical" "not" "and" "or" ...
             "xor" "zeros" "ones" "numel" "size" "isnan" "isinf"];
    cached = struct();
    for name = names
        cached.(name) = str2func(name);
    end
end
table = cached;
end

function table = constantTable()
table = struct("pi", pi, "eps", eps, "Inf", Inf, "inf", Inf, "NaN", NaN, "nan", NaN, ...
               "true", true, "false", false);
end

function fail(varargin)
args = cellfun(@convertStringsToChars, varargin, "UniformOutput", false);
throwAsCaller(MException("Quant4D:maskMath", args{:}))
end
