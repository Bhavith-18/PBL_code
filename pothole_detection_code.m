%% MATLAB-Based Pothole Detection Using Vehicle Vibration Signals
% This self-contained simulation models vertical acceleration measured by
% an accelerometer mounted on a vehicle. Potholes create short, high-energy
% vibration events; the program filters the sensor signal and detects them.
%
% No external data or toolbox is required.
 
clear; clc; close all;
 
%% 1. Simulation settings
fs = 200;                 % Sampling frequency (samples/second)
T = 30;                   % Total journey duration (seconds)
t = (0:1/fs:T-1/fs)';     % Time vector
N = numel(t);             % Total number of samples
 
rng(7);                   % Makes the random noise repeatable every run
 
% Actual pothole arrival times in this simulated journey (ground truth).
% Keep this list: it lets us measure how well the detector performed.
truePotholeTimes = [4.2 9.8 15.4 22.1 27.3];
 
%% 2. Generate a realistic vehicle-vibration signal
% Low-frequency sine waves represent normal suspension/road vibration.
normalRoad = 0.12*sin(2*pi*1.8*t) + 0.06*sin(2*pi*4.5*t);
 
% Small random variations represent roughness of an ordinary road.
roadRoughness = 0.04*randn(N,1);
 
% Each pothole is modelled as a short decaying oscillation. The vehicle
% wheel drops into the pothole and rebounds, producing a sharp vibration.
potholeSignal = zeros(N,1);
for k = 1:numel(truePotholeTimes)
    tau = t - truePotholeTimes(k);       % Time measured from this impact
    eventSamples = tau >= 0 & tau <= 0.45;
    amplitude = 1.1 + 0.2*rand;          % Different pothole depths
    damping = exp(-10*tau(eventSamples));
    rebound = sin(2*pi*14*tau(eventSamples));
    potholeSignal(eventSamples) = potholeSignal(eventSamples) + ...
        amplitude*damping.*rebound;
end
 
cleanAcceleration = normalRoad + roadRoughness + potholeSignal;
 
% Sensor noise is added after the physical signal is generated.
sensorNoise = 0.18*randn(N,1);
rawAcceleration = cleanAcceleration + sensorNoise;
 
%% 3. Smooth the noisy accelerometer reading
% A moving-average filter reduces fast, random sensor noise. A 0.05-second
% window is short enough to preserve the brief pothole impacts.
windowLength = round(0.05*fs);
filteredAcceleration = movmean(rawAcceleration, windowLength);
 
%% 4. Find possible pothole events using adaptive peak detection
% Compute a signal-energy envelope. Squaring makes both positive and
% negative shock peaks contribute; moving mean groups a shock into an event.
energyEnvelope = movmean(filteredAcceleration.^2, round(0.12*fs));
 
% Estimate the normal road-energy level robustly. The median is used because
% a few large pothole impacts should not inflate the normal baseline.
baselineEnergy = median(energyEnvelope);
noiseSpread = median(abs(energyEnvelope - baselineEnergy));
threshold = baselineEnergy + 7*noiseSpread;
 
% A pothole is a local maximum above the threshold. Minimum distance avoids
% detecting several rebound oscillations from one physical pothole.
minPeakDistance = round(0.80*fs);
% The following local-maximum code replaces findpeaks, so this project does
% not require the Signal Processing Toolbox.
candidateLocations = find(energyEnvelope(2:end-1) > energyEnvelope(1:end-2) & ...
    energyEnvelope(2:end-1) >= energyEnvelope(3:end)) + 1;
candidateLocations = candidateLocations(energyEnvelope(candidateLocations) >= threshold);
% Process tallest peaks first, retaining a peak only when it is far enough
% from every already retained peak.
[~, descendingOrder] = sort(energyEnvelope(candidateLocations), 'descend');
candidateLocations = candidateLocations(descendingOrder);
peakLocations = [];
for k = 1:numel(candidateLocations)
    if isempty(peakLocations) || all(abs(candidateLocations(k) - peakLocations) >= minPeakDistance)
        peakLocations(end+1,1) = candidateLocations(k); %#ok<SAGROW>
    end
end
peakLocations = sort(peakLocations);
peakValues = energyEnvelope(peakLocations);
detectedTimes = t(peakLocations);
 
%% 5. Evaluate detections against the known simulated pothole times
% A detection within +/- 0.50 s of a real pothole is counted as correct.
tolerance = 0.50;
matchedTruth = false(size(truePotholeTimes));
truePositives = 0;
falsePositives = 0;
 
for k = 1:numel(detectedTimes)
    [nearestError, nearestIndex] = min(abs(truePotholeTimes - detectedTimes(k)));
    if nearestError <= tolerance && ~matchedTruth(nearestIndex)
        truePositives = truePositives + 1;
        matchedTruth(nearestIndex) = true;
    else
        falsePositives = falsePositives + 1;
    end
end
 
falseNegatives = sum(~matchedTruth);
precision = truePositives / max(truePositives + falsePositives, 1);
recall = truePositives / numel(truePotholeTimes);
f1Score = 2*precision*recall / max(precision + recall, eps);
 
%% 6. Display numerical results
fprintf('\n--- Pothole Detection Results ---\n');
fprintf('Actual potholes:       %d\n', numel(truePotholeTimes));
fprintf('Detected events:       %d\n', numel(detectedTimes));
fprintf('True positives:        %d\n', truePositives);
fprintf('False positives:       %d\n', falsePositives);
fprintf('Missed potholes:       %d\n', falseNegatives);
fprintf('Precision:             %.1f %%\n', 100*precision);
fprintf('Recall:                %.1f %%\n', 100*recall);
fprintf('F1-score:              %.1f %%\n', 100*f1Score);
fprintf('Detection threshold:   %.4f (acceleration squared)\n\n', threshold);
 
if isempty(detectedTimes)
    fprintf('No potholes were detected. Try decreasing the threshold multiplier.\n');
else
    fprintf('Detected pothole times (s):\n');
    fprintf('%.2f  ', detectedTimes);
    fprintf('\n');
end
 
%% 7. Plot the complete processing pipeline
figure('Color','w', 'Position',[100 100 1100 800]);
 
subplot(3,1,1)
plot(t, rawAcceleration, 'Color', [0.55 0.55 0.55], 'LineWidth', 0.7);
hold on
plot(t, filteredAcceleration, 'b', 'LineWidth', 1.1);
for k = 1:numel(truePotholeTimes)
    xline(truePotholeTimes(k), '--g', 'LineWidth', 1);
end
grid on
xlim([0 T])
ylabel('Acceleration (g)')
title('Step 1: Raw accelerometer signal and filtered signal')
legend('Raw signal', 'Filtered signal', 'Actual pothole', 'Location','best')
 
subplot(3,1,2)
plot(t, energyEnvelope, 'k', 'LineWidth', 1.1);
hold on
yline(threshold, '--r', 'Threshold', 'LineWidth', 1.3);
if ~isempty(peakLocations)
    plot(detectedTimes, peakValues, 'rv', 'MarkerFaceColor', 'r');
end
grid on
xlim([0 T])
ylabel('Smoothed energy')
title('Step 2: Energy envelope and adaptive detection threshold')
legend('Energy envelope', 'Threshold', 'Detected event', 'Location','best')
 
subplot(3,1,3)
plot(t, filteredAcceleration, 'b', 'LineWidth', 1.0);
hold on
if ~isempty(peakLocations)
    plot(detectedTimes, filteredAcceleration(peakLocations), 'ro', ...
        'MarkerFaceColor', 'r', 'MarkerSize', 7);
end
for k = 1:numel(truePotholeTimes)
    xline(truePotholeTimes(k), '--g', 'LineWidth', 1);
end
grid on
xlim([0 T])
xlabel('Time (seconds)')
ylabel('Acceleration (g)')
title(sprintf('Step 3: Final pothole locations (Precision %.0f%%, Recall %.0f%%)', ...
    100*precision, 100*recall))
legend('Filtered signal', 'Detected pothole', 'Actual pothole', 'Location','best')
 
%% 8. Optional frequency-domain view (explains vibration frequencies)
% The FFT shows which vibration frequencies are present in the journey.
Y = abs(fft(filteredAcceleration));
oneSidedAmplitude = Y(1:floor(N/2)+1)/N;
oneSidedAmplitude(2:end-1) = 2*oneSidedAmplitude(2:end-1);
f = fs*(0:floor(N/2))'/N;
 
figure('Color','w', 'Position',[200 200 900 400]);
plot(f, oneSidedAmplitude, 'm', 'LineWidth', 1.2)
grid on
xlim([0 40])
xlabel('Frequency (Hz)')
ylabel('Amplitude')
title('Frequency Spectrum of the Filtered Vehicle Vibration')