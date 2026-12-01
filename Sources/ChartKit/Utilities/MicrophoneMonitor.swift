// Copyright © 2022 ChartKit.
// Open Source - MIT License

import Foundation
import AVFoundation

#if canImport(UIKit)
@MainActor
final class MicrophoneMonitor: ObservableObject {
    @Published private(set) var sample: Float?
    @Published private(set) var isRequested = false
    private var monitoring: Task<Void, Never>?
    private var recorder: AVAudioRecorder?
    private var output: URL?
    private let requestPermission: @MainActor () async -> Bool

    init(requestPermission: @escaping @MainActor () async -> Bool = {
        if #available(iOS 17, *) {
            return await AVAudioApplication.requestRecordPermission()
        }
        return await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }) {
        self.requestPermission = requestPermission
    }

    func toggle() {
        if isRequested {
            stopMonitoring()
            return
        }
        isRequested = true
        let requestPermission = self.requestPermission
        monitoring = Task { [weak self] in
            guard !Task.isCancelled else { return }
            let granted = await requestPermission()
            guard !Task.isCancelled else { return }
            guard granted, self?.startRecording() == true else {
                self?.stopMonitoring()
                return
            }
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }
                guard let self, let recorder = self.recorder, recorder.isRecording else {
                    self?.stopMonitoring()
                    return
                }
                recorder.updateMeters()
                let power = recorder.averagePower(forChannel: 0)
                let floor: Float = -80
                let minimum = pow(10, floor * 0.05)
                self.sample = power < floor ? 0 : power >= 0 ? 1 :
                    sqrt((pow(10, power * 0.05) - minimum) / (1 - minimum)) * 2
            }
        }
    }

    private func startRecording() -> Bool {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathExtension("caf")
        output = url
        do {
            try AVAudioSession.sharedInstance().setCategory(.record, mode: .measurement)
            let recorder = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: kAudioFormatAppleLossless,
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.min.rawValue
            ])
            self.recorder = recorder
            recorder.isMeteringEnabled = true
            return recorder.record()
        } catch {
            return false
        }
    }

    func stopMonitoring() {
        monitoring?.cancel()
        monitoring = nil
        recorder?.stop()
        recorder = nil
        if let output {
            try? FileManager.default.removeItem(at: output)
        }
        output = nil
        sample = nil
        isRequested = false
    }
}
#endif
