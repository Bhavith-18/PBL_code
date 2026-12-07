<div align="center">

<img src="images/college_logo.jpeg" alt="AVN Institute of Engineering & Technology" width="110"/>

# 🕳️ MATLAB-Based Pothole Detection Using Vehicle Vibration Signals

**An adaptive, toolbox-free pothole detector for noisy accelerometer data.**

![MATLAB](https://img.shields.io/badge/MATLAB-R2018b%2B-orange?logo=mathworks&logoColor=white)
![Toolboxes](https://img.shields.io/badge/Toolboxes-none%20required-brightgreen)
![F1](https://img.shields.io/badge/F1--score-80%25-blue)
![License](https://img.shields.io/badge/License-MIT-lightgrey)
![Status](https://img.shields.io/badge/Type-Simulation-informational)

*Project Based Learning (PBL) · Department of ECE · AVN Institute of Engineering & Technology · 2026-27*

</div>

---

## 📌 Overview

Potholes damage vehicles, reduce ride comfort and endanger road users, yet inspecting roads by hand is slow and costly. A wheel dropping into a pothole produces a **short, high-energy burst** in a vehicle's vertical acceleration, so an accelerometer on an ordinary vehicle can act as a low-cost road sensor.

This project simulates a 30-second drive with five potholes at known times, buries them in realistic noise, and detects them with a simple **energy-based adaptive threshold**. Because the true pothole times are known, performance can be measured objectively with precision, recall and F1-score.

## ✨ Highlights

- **No toolbox needed.** Runs on base MATLAB (R2018b or later).
- **Adaptive threshold.** `median + 7 × MAD` of the energy envelope, so there is no hand-picked amplitude limit.
- **One detection per pothole.** Custom local-maximum peak finder with a 0.8 s minimum separation.
- **Reproducible.** Fixed random seed (`rng(7)`) gives the same result on every run.
- **Measurable.** Precision, recall, F1, TP/FP/FN against ground truth (±0.50 s), plus an FFT spectrum.

## 🧩 System Architecture

<p align="center"><img src="images/block_diagram.png" alt="Block diagram" width="85%"/></p>

The whole system runs in software. There are no communication links or external power blocks.

## ⚙️ How It Works

| Step | Stage | What happens |
|:---:|---|---|
| 1 | **Signal generation** | `fs = 200 Hz`, `T = 30 s`. Normal road vibration + road roughness + five damped pothole impacts. |
| 2 | **Sensor noise** | Gaussian noise is added to mimic a real accelerometer. |
| 3 | **Smoothing** | 0.05 s (10-sample) moving average via `movmean`. |
| 4 | **Energy envelope** | Square the filtered signal, then 0.12 s moving mean. |
| 5 | **Adaptive threshold** | `threshold = median(envelope) + 7 × MAD(envelope)`. |
| 6 | **Peak detection** | Local maxima above the threshold, sorted tallest first, kept only if ≥ 0.8 s from every kept peak. |
| 7 | **Evaluation** | A detection within ±0.50 s of an unmatched real pothole is a TP. Otherwise it is an FP. Unmatched potholes are FN. |
| 8 | **Output** | Console report, 3-stage pipeline plot, FFT spectrum. |

<details>
<summary><b>View the flowchart</b></summary>
<p align="center"><img src="images/flowchart.png" alt="Algorithm flowchart" width="45%"/></p>
</details>

### Why median and MAD?
A few large pothole peaks would inflate a mean and standard deviation. The **median** and **median absolute deviation (MAD)** are barely affected, so the threshold stays tied to *normal* road vibration.

### Signal model

| Component | Model |
|---|---|
| Normal road vibration | `0.12·sin(2π·1.8t) + 0.06·sin(2π·4.5t)` |
| Road roughness | Gaussian noise, σ = 0.04 |
| Pothole impact | Damped 14 Hz oscillation, 0.45 s long, amplitude 1.1–1.3, `exp(-10τ)` decay |
| Sensor noise | Gaussian noise, σ = 0.18 |
| Pothole times (ground truth) | 4.2, 9.8, 15.4, 22.1, 27.3 s |

## 🚀 Getting Started

**Requirements:** MATLAB R2018b or later (no toolboxes).

```bash
git clone https://github.com/<your-username>/pothole-detection-matlab.git
cd pothole-detection-matlab
```

Then in MATLAB:

```matlab
pothole_detection
```

The script prints the numerical report and opens two figures: the processing pipeline and the frequency spectrum.

### Tunable parameters

| Parameter | Default | Effect |
|---|:---:|---|
| Threshold multiplier | `7` | Lower finds more potholes but raises false alarms. Higher does the opposite. |
| Smoothing window | `0.05 s` | Longer removes more noise but weakens the 14 Hz pothole rebound. |
| Envelope window | `0.12 s` | Controls how a shock is grouped into one event. |
| Minimum peak separation | `0.8 s` | Prevents multiple detections of one pothole. |
| Tolerance | `±0.50 s` | How close a detection must be to count as correct. |

## 📊 Results

<p align="center"><img src="images/pipeline_output.png" alt="Pipeline output" width="85%"/></p>

| Metric | Value |
|---|:---:|
| Actual potholes | 5 |
| Detected events | 5 (≈ 4.3, 13.7, 15.4, 22.1, 27.3 s) |
| True positives | **4** |
| False positives | **1** |
| Missed potholes | **1** |
| **Precision** | **80.0 %** |
| **Recall** | **80.0 %** |
| **F1-score** | **80.0 %** |
| Detection threshold | ≈ 0.047 |

**Reading the plot**
- ✅ Detected at ≈ 4.3, 15.4, 22.1 and 27.3 s.
- ❌ **Missed** at 9.8 s: the envelope peak stayed just below the threshold.
- ⚠️ **False alarm** at ≈ 13.7 s: road and noise energy crossed the threshold.

These errors show the trade-off set by the threshold multiplier. The 10-sample filter also attenuates the 14 Hz rebound to roughly 37 % of its amplitude, a balance between noise suppression and sensitivity.

### Frequency spectrum

<p align="center"><img src="images/frequency_spectrum.png" alt="FFT spectrum" width="70%"/></p>

The dominant component is at about **4.5 Hz** (amplitude ≈ 0.058), matching the suspension component in the model. Continuous vibration lives at low frequencies, while potholes are brief transients. This is why the detector uses the **time-domain energy envelope** rather than a spectral peak.

## ⚠️ Limitations

- Results come from **one simulated run** with a fixed seed. They do not yet establish performance on real roads or over many noise realisations.
- Single vertical-axis accelerometer, constant vehicle speed, no GPS.
- No pothole-severity classification, and no distinction from speed bumps or expansion joints.

## 🔭 Future Scope

- [ ] Validate on real accelerometer recordings with GPS tagging
- [ ] Tune the threshold multiplier and filter window, or add band-pass filtering
- [ ] Evaluate over many random noise seeds for statistically meaningful metrics
- [ ] Handle changing vehicle speed and separate potholes from speed bumps (e.g. ML classifier)
- [ ] Port to an embedded platform for real-time in-vehicle use

## 🌍 Applications

- Road-condition monitoring and maintenance planning
- Crowd-sourced or fleet-based road-quality mapping
- Driver warnings and navigation support
- Teaching and research platform for vibration signal processing

## 📁 Repository Structure

```
pothole-detection-matlab/
├── pothole_detection.m     # Complete, self-contained MATLAB script
├── images/                 # Diagrams and result figures used in this README
├── README.md
└── LICENSE
```

## 📚 References

1. J. Eriksson et al., "The Pothole Patrol: Using a mobile sensor network for road surface monitoring," *MobiSys*, 2008, pp. 29–39. doi:10.1145/1378600.1378605
2. P. Mohan, V. N. Padmanabhan and R. Ramjee, "Nericell: Rich monitoring of road and traffic conditions using mobile smartphones," *SenSys*, 2008, pp. 323–336. doi:10.1145/1460412.1460444
3. A. Mednis et al., "Real time pothole detection using Android smartphones with accelerometers," *DCOSS*, 2011, pp. 1–6. doi:10.1109/DCOSS.2011.5982206
4. MathWorks, [`movmean`](https://www.mathworks.com/help/matlab/ref/movmean.html), MATLAB Documentation.
5. MathWorks, [`fft`](https://www.mathworks.com/help/matlab/ref/fft.html), MATLAB Documentation.

## 👤 Author

**Pokala Bhavith** · Roll No. 255U1A0472
B.Tech, Department of ECE, AVN Institute of Engineering & Technology (affiliated to JNTU Hyderabad)

**Guide:** Ch Sundeep Kumar, Asst. Professor, M.Tech (PhD), Dept. of ECE

## 📄 License

Released under the [MIT License](LICENSE).
