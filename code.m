clc; close all;

%% 1) Load ECG signal
load('ECG.mat')
ecg = ECG(:);
figure ('Name','ECG signal, R peak detected ')
subplot(2,1,1);plot(ecg);title('original signal')
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
fs  = 200;                   
N=length(ecg);
t=(0:N-1)/fs;
%% 3) R-peak detection
% MUST tune MinPeakHeight and MinPeakDistance for your signal.
% Start with this, then adjust after you see the peaks.
minDist   = round(0.5*fs);                 % at least 300 ms between beats
peakHeight = 0.1 * max(ecg);        % threshold based on signal

[~, locs_R] = findpeaks(ecg, ...
    'MinPeakHeight', peakHeight, ...
    'MinPeakDistance', minDist);

% sanity check: overlay R-peaks on original
subplot(2,1,2);
plot(t, ecg); hold on;
plot(t(locs_R), ecg(locs_R), 'ro');
title(' ECG with Detected R-peaks');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

%% 4) Segment ECG beats into a matrix
% Choose a window around each R-peak (e.g. 200 ms before, 400 ms after)
win_before = round(0.2*fs);   % 200 ms
win_after  = round(0.4*fs);   % 400 ms
beat_len   = win_before + win_after + 1;

beats = [];       % will be [num_beats x beat_len]

for k = 1:length(locs_R)
    idx_start = locs_R(k) - win_before;
    idx_end   = locs_R(k) + win_after;
    
    % skip beats that go out of bounds
    if idx_start < 1 || idx_end > N
        continue;
    end
    
    beat = ecg(idx_start:idx_end);
    
    % enforce exact length (safety)
    if length(beat) == beat_len
        beats = [beats; beat.'];   % row = one beat
    end
end

num_beats = size(beats, 1)
if num_beats < 3
    warning('Very few beats detected. Adjust peak detection parameters.');
end

%% 5) Ensemble averaging and median beat
ensemble_avg = mean(beats, 1);     % mean across beats
median_beat  = median(beats, 1);   % median across beats

time_beat = (-win_before:win_after)/fs;   % time relative to R-peak

%% 6) Plot everything clearly

figure('Name','ECG Beat Segmentation, Ensemble Average, and Median Filtering');

% (1) Original signal
subplot(2,2,1);
plot(t, ecg, 'k');
title('Original Signal');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% (2) Extracted beats
subplot(2,2,2);
plot(time_beat, beats.', 'Color', [0.7 0.7 0.7]);
title(sprintf('Extracted ECG Beats (N = %d)', num_beats));
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% (3) Ensemble-averaged beat
subplot(2,2,3);
plot(time_beat, ensemble_avg, 'r', 'LineWidth', 2);
title('Ensemble Averaged ECG Beat');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% (4) Median beat
subplot(2,2,4);
plot(time_beat, median_beat, 'b', 'LineWidth', 2);
title('Median Filtered ECG Beat (Across Beats)');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

sgtitle('ECG Beat Segmentation, Ensemble Average, and Median Filtering');
