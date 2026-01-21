# MV-Study of Image Filtering and Edge Detection Methods

A comprehensive study of image filtering and edge detection methods developed in **MATLAB** for the ELG5163 Machine Vision course.

## Overview

This project investigates and compares various image filtering techniques and edge detection algorithms. The study evaluates filter performance using quantitative metrics (PSNR, SSIM) across different noise conditions.

## Features

### Noise Addition
- **Gaussian Noise**: Mean = 0, Variance = 0.02
- **Salt & Pepper Noise**: Density = 0.05

### Image Filters Implemented
| Filter Type | Kernel Sizes | Description |
|-------------|--------------|-------------|
| Flat Averaging | 3×3, 7×7 | Uniform weight averaging |
| Directional Averaging | 3×3, 7×7 | Horizontal and vertical directional smoothing |
| Gaussian | 7×7 (σ=1.0) | Weighted averaging with Gaussian distribution |
| Median | 3×3 | Non-linear filter for impulse noise removal |

### Edge Detection Methods
- **Sobel**: Gradient-based edge detection using 3×3 kernels
- **Prewitt**: Similar to Sobel with equal weights
- **Laplacian of Gaussian (LoG)**: Second-order derivative method
- **Canny**: Multi-stage algorithm with hysteresis thresholding

## Requirements

- **MATLAB** R2019b or later
- **Image Processing Toolbox** (required for `imnoise`, `imfilter`, `medfilt2`, `edge`, `fspecial`)

To check if you have the Image Processing Toolbox installed:
```matlab
ver('images')
```

## Project Structure

```
ELG5163_Assignment2/
├── ELG5163_A2_Script.m        # Main MATLAB script (run this)
├── ELG5163_A2_Report.pdf      # Project report with analysis and results
├── ELG5163_Assignment2.pdf    # Assignment specification
├── README.md                  # This file
├── input/                     # Input images directory (create this)
│   ├── licenceplateBW.jpg     # License plate grayscale image
│   └── mountainBW.jpg         # Mountain grayscale image
└── output/                    # Generated outputs (auto-created)
    ├── noise/                 # Noisy images
    ├── filtered/              # Filtered images
    ├── edges/                 # Edge detection results
    └── report/                # Metrics CSV and figures
```

## How to Run

### Step 1: Set Up Input Images

1. Create an `input/` folder in the project directory:
   ```matlab
   mkdir('input')
   ```

2. Place the following grayscale images in the `input/` folder:
   - `licenceplateBW.jpg`
   - `mountainBW.jpg`

   > **Note**: Images should be grayscale (single channel). If you use RGB images, the script will automatically convert them to grayscale.

### Step 2: Run the Script

**Option A: Using MATLAB GUI**
1. Open MATLAB
2. Navigate to the project directory using the file browser or:
   ```matlab
   cd '/path/to/ELG5163_Assignment2'
   ```
3. Open `ELG5163_A2_Script.m`
4. Click the **Run** button (green play button) or press **F5**

**Option B: Using MATLAB Command Window**
```matlab
% Navigate to the project directory
cd '/path/to/ELG5163_Assignment2'

% Run the script
run('ELG5163_A2_Script.m')
```

**Option C: Using Command Line (macOS/Linux)**
```bash
matlab -nodisplay -nosplash -r "run('ELG5163_A2_Script.m'); exit;"
```

### Step 3: View Results

After execution, the script will display a summary of output locations:

```
All outputs saved under: ./output
- Noisy images:     ./output/noise
- Filtered images:  ./output/filtered
- Edge maps:        ./output/edges
- Metrics CSV:      ./output/report/filter_metrics_summary.csv
- Best-by-PSNR:     ./output/report/best_filters_summary.csv
- Figures:          ./output/report/figures
```

## Output Description

| Output | Location | Description |
|--------|----------|-------------|
| Noisy Images | `output/noise/` | Images with Gaussian and Salt & Pepper noise added |
| Filtered Images | `output/filtered/` | Results of applying each filter to noisy images |
| Edge Maps | `output/edges/` | Edge detection results for each detector and image condition |
| Metrics CSV | `output/report/filter_metrics_summary.csv` | PSNR and SSIM values for all filter combinations |
| Best Filters | `output/report/best_filters_summary.csv` | Best performing filter for each image/noise combination |
| Figures | `output/report/figures/` | Montage panels for visual comparison |

## Customization

You can modify the following parameters at the top of the script:

```matlab
GAUSS_MEAN  = 0;        % Gaussian noise mean
GAUSS_VAR   = 0.02;     % Gaussian noise variance
SP_DENSITY  = 0.05;     % Salt & pepper noise density
GAUSS_SIGMA = 1.0;      % Sigma for 7×7 Gaussian filter
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "Missing input image" error | Ensure images are in the `input/` folder with exact filenames |
| "Undefined function 'imnoise'" | Install the Image Processing Toolbox |
| "Undefined function 'psnr'" | PSNR/SSIM require MATLAB R2014a+; metrics will show NaN if unavailable |
| Output images appear black | Check that input images are valid and not corrupted |

## Author

**Ali Khreis**  
Student #: 300109678  
ELG5163 - Machine Vision  
University of Ottawa

## License

This project is for educational purposes as part of the ELG5163 Machine Vision course.
