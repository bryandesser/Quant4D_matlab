function [data, cancelled] = readHDF5(path, dataset, opts)
%READHDF5 Read a 4D-STEM HDF5 dataset into a (kx, ky, rx, ry) array.
%
% Supports 4-D datasets stored in C order as (ry, rx, ky, kx), as written by py4DSTEM
% and by Quant4D's own export ("/data"; "/STEM4D" up to MATLAB 3.0), and 3-D datasets stored as (N, ky, kx).
% Replaces the HDF5 branch of the app's read_file, which built the file dataspace by
% hand and so failed on non-square detectors and 3-D datasets.
%
% Usage::
%
%     data = quant4d.readHDF5(path, "/data")
%     data = quant4d.readHDF5(path, "/data", ScanSize=[rx ry], Binning=2)
%
% Parameters:
%     path (str) : HDF5 file
%     dataset (str) : dataset path inside the file
%     ScanSize ([int int]) : scan size [rx ry] for 3-D datasets; guessed with
%         quant4d.guessScanShape if not given
%     PixelStart, NumPixels, Binning, FrameStart, NumFrames, Sampling, Progress :
%         as in quant4d.readRaw
%
% Returns:
%     data (single | double) : (kx, ky, rx, ry) array, or [] if cancelled
%     cancelled (bool) : true if Progress returned false
arguments
    path {mustBeTextScalar}
    dataset {mustBeTextScalar}
    opts.ScanSize (1,2) double = [NaN NaN]
    opts.PixelStart (1,2) double {mustBePositive} = [1 1]
    opts.NumPixels (1,2) double = [NaN NaN]
    opts.Binning (1,1) double {mustBeInteger, mustBePositive} = 1
    opts.FrameStart (1,2) double {mustBePositive} = [1 1]
    opts.NumFrames (1,2) double = [NaN NaN]
    opts.Sampling (1,1) double {mustBeInteger, mustBePositive} = 1
    opts.Progress = []
end

info = h5info(path, dataset);
sz = info.Dataspace.Size;
cls = quant4d.internal.hdf5Class(info.Datatype);
outType = quant4d.internal.outputClass(cls);

switch numel(sz)
    case 4
        scan = sz(3:4);
    case 3
        scan = opts.ScanSize;
        if any(isnan(scan))
            scan = quant4d.guessScanShape(sz(3));
        end
        if prod(scan) ~= sz(3)
            error('quant4d:readHDF5:scan', 'ScanSize [%d %d] does not hold the %d frames in %s.', ...
                  scan(1), scan(2), sz(3), dataset);
        end
    otherwise
        error('quant4d:readHDF5:rank', '%s has %d dimensions; expected 3 or 4.', dataset, numel(sz));
end

[kx, ~, nPix] = quant4d.internal.pixelIndices(sz(1:2), opts.PixelStart, opts.NumPixels, opts.Binning);
[rx, ry, nFr] = quant4d.internal.frameIndices(scan, opts.FrameStart, opts.NumFrames, opts.Sampling);
pixCount = nPix*opts.Binning;
s = opts.Sampling;

data = zeros([nPix nFr], outType);
cancelled = false;

% Bound the temporary slab even when a full scan row would be large.
bytesPerFrame = prod(pixCount)*(quant4d.internal.byteSize(cls) + quant4d.internal.byteSize(outType));
framesPerRead = max(1, floor(32*1024^2/bytesPerFrame));
rowsPerRead = floor(framesPerRead/numel(rx));
if numel(sz) == 4 && rowsPerRead > 1
    % Group adjacent requested scan rows while the complete slab fits.
    for firstRow = 1:rowsPerRead:numel(ry)
        lastRow = min(firstRow+rowsPerRead-1, numel(ry));
        rowCount = lastRow-firstRow+1;
        slab = h5read(path, dataset, [kx(1) opts.PixelStart(2) rx(1) ry(firstRow)], ...
            [pixCount numel(rx) rowCount], [1 1 s s]);
        slab = reshape(cast(slab, outType), [pixCount numel(rx) rowCount]);
        for j = firstRow:lastRow
            for i = 1:numel(rx)
                data(:,:,i,j) = quant4d.internal.bin(slab(:,:,i,j-firstRow+1), opts.Binning);
            end
            if ~keepGoing(opts.Progress, j, numel(ry))
                cancelled = true;
                data = [];
                return
            end
        end
    end
    return
end
for j = 1:numel(ry)
    for first = 1:framesPerRead:numel(rx)
        last = min(first+framesPerRead-1, numel(rx));
        count = last-first+1;
        if numel(sz) == 4
            rows = h5read(path, dataset, [kx(1) opts.PixelStart(2) rx(first) ry(j)], ...
                          [pixCount count 1], [1 1 s 1]);
        else
            frame = (ry(j) - 1)*scan(1) + rx(first);
            rows = h5read(path, dataset, [kx(1) opts.PixelStart(2) frame], ...
                          [pixCount count], [1 1 s]);
        end
        rows = reshape(cast(rows, outType), pixCount(1), pixCount(2), count);
        for i = first:last
            data(:, :, i, j) = quant4d.internal.bin(rows(:, :, i-first+1), opts.Binning);
        end
    end

    if ~keepGoing(opts.Progress, j, numel(ry))
        cancelled = true;
        data = [];
        return
    end
end
end

function keep = keepGoing(progress, row, total)
keep = true;
if ~isempty(progress)
    value = progress(row, total);
    keep = isempty(value) || value;
end
end
