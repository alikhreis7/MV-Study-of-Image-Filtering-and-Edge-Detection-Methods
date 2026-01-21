%% ELG5163 - Assignment 2 (Image Filtering & Edge Detection)
% Author: Ali Khreis
% Student #: 300109678
% Course: ELG5163 - Machine Vision
% Date: October 31st, 2025
%
% Pipeline:
%   1) Load licenceplateBW.jpg, mountainBW.jpg (grayscale)
%   2) Add Gaussian noise (mean=0, var=0.02) and Salt & Pepper (density=0.05)
%   3) Filters: flat (3x3, 7x7), directional (3x3, 7x7), Gaussian (7x7, sigma=1.0), median (3x3)
%   4) Edge detectors: Sobel, Prewitt, LoG, Canny
%   5) Save all outputs + metrics + montage panels

clear; clc; close all;

%% ------------------------ Folders ------------------------
inDir     = fullfile(pwd, 'input');
outDir    = fullfile(pwd, 'output');
noiseDir  = fullfile(outDir, 'noise');
filtDir   = fullfile(outDir, 'filtered');
edgeDir   = fullfile(outDir, 'edges');
reportDir = fullfile(outDir, 'report');
cellfun(@(d) ~exist(d,'dir') && mkdir(d), {inDir,outDir,noiseDir,filtDir,edgeDir,reportDir});
imgFiles = {'licenceplateBW.jpg','mountainBW.jpg'};

%% ------------------------ Parameters ---------------------
GAUSS_MEAN  = 0;        % gaussian noise mean
GAUSS_VAR   = 0.02;     % gaussian noise variance
SP_DENSITY  = 0.05;     % salt & pepper density
GAUSS_SIGMA = 1.0;      % sigma for 7x7 Gaussian

%% ------------------------ Load images --------------------
I = cell(1,numel(imgFiles)); names = cell(1,numel(imgFiles));
for k = 1:numel(imgFiles)
    names{k} = erase(imgFiles{k}, '.jpg');
    p = fullfile(inDir, imgFiles{k});
    if ~exist(p,'file'), error('Missing input image: %s  (place it in ./input)', p); end
    tmp = imread(p); if ndims(tmp)==3, tmp = rgb2gray(tmp); end
    I{k} = im2double(tmp);
end

%% ------------------------ Add noise ----------------------
I_gn = cell(size(I));   % Gaussian noise
I_sp = cell(size(I));   % Salt & pepper
for k = 1:numel(I)
    I_gn{k} = imnoise(I{k}, 'gaussian', GAUSS_MEAN, GAUSS_VAR);
    I_sp{k} = imnoise(I{k}, 'salt & pepper', SP_DENSITY);
    imwrite(I_gn{k}, fullfile(noiseDir, sprintf('%s_gaussianNoise.png', names{k})));
    imwrite(I_sp{k}, fullfile(noiseDir, sprintf('%s_saltPepperNoise.png', names{k})));
end

%% ------------------------ Define filters -----------------
% Flat averaging
flat3 = fspecial('average',[3 3]);
flat7 = fspecial('average',[7 7]);

% Directional averaging (assignment-style: 3x3 and 7x7 with only center row/col nonzero)
dir_h3 = zeros(3); dir_h3(2,:) = 1/3;   % 3x3 horizontal
dir_v3 = zeros(3); dir_v3(:,2) = 1/3;   % 3x3 vertical
dir_h7 = zeros(7); dir_h7(4,:) = 1/7;   % 7x7 horizontal
dir_v7 = zeros(7); dir_v7(:,4) = 1/7;   % 7x7 vertical

% Gaussian (7x7)
gauss7 = fspecial('gaussian',[7 7], GAUSS_SIGMA);

% Median window
medSize = [3 3];

%% ------------------------ Apply filters + metrics --------
hasPSNR = exist('psnr','file')==2;
hasSSIM = exist('ssim','file')==2;
csvPath = fullfile(reportDir,'filter_metrics_summary.csv');
fid = fopen(csvPath,'w');
fprintf(fid,'image,noise_type,filter_name,variant,PSNR,SSIM\n');

I_gaussFiltered = cell(size(I));   % store for edges (GN case)
I_medianFiltered= cell(size(I));

for k = 1:numel(I)
    base = I{k};

    % === Gaussian noise ===
    noisy = I_gn{k}; tag = 'gn';
    out = imfilter(noisy, flat3, 'replicate');   save_metrics(base,out,fid,names{k},tag,'flat','3x3', fullfile(filtDir,sprintf('%s_%s_flat_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, flat7, 'replicate');   save_metrics(base,out,fid,names{k},tag,'flat','7x7', fullfile(filtDir,sprintf('%s_%s_flat_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_h3,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirH','3x3', fullfile(filtDir,sprintf('%s_%s_dirH_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_v3,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirV','3x3', fullfile(filtDir,sprintf('%s_%s_dirV_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_h7,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirH','7x7', fullfile(filtDir,sprintf('%s_%s_dirH_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_v7,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirV','7x7', fullfile(filtDir,sprintf('%s_%s_dirV_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, gauss7,'replicate');   save_metrics(base,out,fid,names{k},tag,'gauss','7x7', fullfile(filtDir,sprintf('%s_%s_gauss_7x7.png',names{k},tag)), hasPSNR,hasSSIM); I_gaussFiltered{k}=out;
    out = medfilt2(noisy, medSize,'symmetric');  save_metrics(base,out,fid,names{k},tag,'median','3x3', fullfile(filtDir,sprintf('%s_%s_median_3x3.png',names{k},tag)), hasPSNR,hasSSIM); I_medianFiltered{k}=out;

    % === Salt & Pepper noise ===
    noisy = I_sp{k}; tag = 'sp';
    out = imfilter(noisy, flat3, 'replicate');   save_metrics(base,out,fid,names{k},tag,'flat','3x3', fullfile(filtDir,sprintf('%s_%s_flat_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, flat7, 'replicate');   save_metrics(base,out,fid,names{k},tag,'flat','7x7', fullfile(filtDir,sprintf('%s_%s_flat_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_h3,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirH','3x3', fullfile(filtDir,sprintf('%s_%s_dirH_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_v3,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirV','3x3', fullfile(filtDir,sprintf('%s_%s_dirV_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_h7,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirH','7x7', fullfile(filtDir,sprintf('%s_%s_dirH_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, dir_v7,'replicate');   save_metrics(base,out,fid,names{k},tag,'dirV','7x7', fullfile(filtDir,sprintf('%s_%s_dirV_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = imfilter(noisy, gauss7,'replicate');   save_metrics(base,out,fid,names{k},tag,'gauss','7x7', fullfile(filtDir,sprintf('%s_%s_gauss_7x7.png',names{k},tag)), hasPSNR,hasSSIM);
    out = medfilt2(noisy, medSize,'symmetric');  save_metrics(base,out,fid,names{k},tag,'median','3x3', fullfile(filtDir,sprintf('%s_%s_median_3x3.png',names{k},tag)), hasPSNR,hasSSIM);
end
fclose(fid);

%% ------------------------ Edge detection -----------------
edgeMethods = {'sobel','prewitt','log','canny'};
for k = 1:numel(I)
    outSub = fullfile(edgeDir, names{k}); if ~exist(outSub,'dir'), mkdir(outSub); end
    % originals
    save_edges(I{k}, edgeMethods, outSub, 'orig_');
    % noisy
    save_edges(I_gn{k}, edgeMethods, outSub, 'gn_');
    save_edges(I_sp{k}, edgeMethods, outSub, 'sp_');
    % filtered after GN (stored above)
    save_edges(I_gaussFiltered{k},  edgeMethods, outSub, 'gn_gaussF_');
    save_edges(I_medianFiltered{k}, edgeMethods, outSub, 'gn_medianF_');
    % filtered after SP (recompute)
    Isp_gaussF  = imfilter(I_sp{k}, gauss7,'replicate');
    Isp_medianF = medfilt2(I_sp{k}, medSize,'symmetric');
    save_edges(Isp_gaussF,  edgeMethods, outSub, 'sp_gaussF_');
    save_edges(Isp_medianF, edgeMethods, outSub, 'sp_medianF_');
end

%% ------------------------ Auto figures (montages) --------
figDir = fullfile(reportDir,'figures'); if ~exist(figDir,'dir'), mkdir(figDir); end
getFilt  = @(nm,tag,lab) im2double(imread(fullfile(filtDir, sprintf('%s_%s_%s.png', nm, tag, lab))));
getNoise = @(nm,tag)    im2double(imread(fullfile(noiseDir, sprintf('%s_%s.png', nm, tag))));

for k = 1:numel(I)
    nm = names{k};
    % Denoise – Gaussian
    noisy_gn  = getNoise(nm,'gaussianNoise');
    flat3_gn  = getFilt(nm,'gn','flat_3x3');  flat7_gn  = getFilt(nm,'gn','flat_7x7');
    dirH7_gn  = getFilt(nm,'gn','dirH_7x7');  dirV7_gn  = getFilt(nm,'gn','dirV_7x7');
    gauss7_gn = getFilt(nm,'gn','gauss_7x7'); med3_gn  = getFilt(nm,'gn','median_3x3');
    make_panel({noisy_gn,flat3_gn,flat7_gn,dirH7_gn,dirV7_gn,gauss7_gn,med3_gn}, ...
        {'Noisy (GN)','Flat 3x3','Flat 7x7','Dir-H 7x7','Dir-V 7x7','Gaussian 7x7','Median 3x3'}, ...
        sprintf('%s – Denoising (Gaussian noise)', upper(nm)), fullfile(figDir, sprintf('%s_denoise_GN.png', nm)));

    % Denoise – Salt & Pepper
    noisy_sp  = getNoise(nm,'saltPepperNoise');
    flat3_sp  = getFilt(nm,'sp','flat_3x3');  flat7_sp  = getFilt(nm,'sp','flat_7x7');
    dirH7_sp  = getFilt(nm,'sp','dirH_7x7');  dirV7_sp  = getFilt(nm,'sp','dirV_7x7');
    gauss7_sp = getFilt(nm,'sp','gauss_7x7'); med3_sp  = getFilt(nm,'sp','median_3x3');
    make_panel({noisy_sp,flat3_sp,flat7_sp,dirH7_sp,dirV7_sp,gauss7_sp,med3_sp}, ...
        {'Noisy (S&P)','Flat 3x3','Flat 7x7','Dir-H 7x7','Dir-V 7x7','Gaussian 7x7','Median 3x3'}, ...
        sprintf('%s – Denoising (Salt & Pepper)', upper(nm)), fullfile(figDir, sprintf('%s_denoise_SP.png', nm)));

    % Edge panels
    make_edge_panel(I{k},           'Original',                  nm, figDir, 'edges_ORIG');
    make_edge_panel(I_gn{k},        'Gaussian noise',            nm, figDir, 'edges_GN');
    make_edge_panel(I_sp{k},        'Salt & Pepper',             nm, figDir, 'edges_SP');
    make_edge_panel(I_gaussFiltered{k}, 'GN → Gaussian filter',  nm, figDir, 'edges_GN_gaussF');
    make_edge_panel(I_medianFiltered{k},'GN → Median filter',    nm, figDir, 'edges_GN_medianF');
    Isp_gaussF  = imfilter(I_sp{k}, gauss7,'replicate');
    Isp_medianF = medfilt2(I_sp{k}, medSize,'symmetric');
    make_edge_panel(Isp_gaussF,     'S&P → Gaussian filter',     nm, figDir, 'edges_SP_gaussF');
    make_edge_panel(Isp_medianF,    'S&P → Median filter',       nm, figDir, 'edges_SP_medianF');
end

%% ------------------------ Best-by-PSNR summary -----------
T = readtable(csvPath);
G = findgroups(T.image, T.noise_type);
[~,ix] = splitapply(@max, T.PSNR, G);
keep   = splitapply(@(idx) idx(1), (1:height(T))', G(ix));
Best  = T(keep, :);
writetable(Best, fullfile(reportDir,'best_filters_summary.csv'));

%% ------------------------ Done ---------------------------
fprintf('\nAll outputs saved under: %s\n', outDir);
fprintf('- Noisy images:     %s\n', noiseDir);
fprintf('- Filtered images:  %s\n', filtDir);
fprintf('- Edge maps:        %s\n', edgeDir);
fprintf('- Metrics CSV:      %s\n', csvPath);
fprintf('- Best-by-PSNR:     %s\n', fullfile(reportDir,'best_filters_summary.csv'));
fprintf('- Figures:          %s\n\n', fullfile(reportDir,'figures'));

%% ======================= Local functions =================
function save_metrics(orig, outImg, fid, imgName, noiseTag, fName, variant, savePath, hasPSNR, hasSSIM)
    imwrite(outImg, savePath);
    P = NaN; S = NaN;
    if hasPSNR, try P = psnr(outImg, orig); catch, end, end
    if hasSSIM, try S = ssim(outImg, orig); catch, end, end
    fprintf(fid,'%s,%s,%s,%s,%.6f,%.6f\n', imgName, noiseTag, fName, variant, P, S);
end

function save_edges(img, methods, dirOut, prefix)
    for ii = 1:numel(methods)
        BW = edge(img, methods{ii});
        imwrite(BW, fullfile(dirOut, sprintf('%s%s.png', prefix, methods{ii})));
    end
end

function make_edge_panel(img, label, nm, figDir, outTag)
    make_panel({edge(img,'sobel'), edge(img,'prewitt'), edge(img,'log'), edge(img,'canny')}, ...
               {'Sobel','Prewitt','LoG','Canny'}, ...
               sprintf('%s – EDGES (%s)', upper(nm), label), ...
               fullfile(figDir, sprintf('%s_%s.png', nm, outTag)));
end

function make_panel(imgs, labels, bigTitle, savePath)
    n = numel(imgs);
    if n<=4, rows=2; cols=2; elseif n<=6, rows=2; cols=3; else, rows=2; cols=4; end
    f = figure('Visible','off');
    tiledlayout(f, rows, cols, 'Padding','compact','TileSpacing','compact');
    for i=1:n
        nexttile; imshow(imgs{i}, []); title(labels{i}, 'Interpreter','none', 'FontSize',10);
    end
    sgtitle(bigTitle, 'Interpreter','none', 'FontSize',12, 'FontWeight','bold');
    exportgraphics(f, savePath, 'Resolution', 220);
    close(f);
end
