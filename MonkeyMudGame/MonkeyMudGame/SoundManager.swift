import SpriteKit
import AVFoundation

class SoundManager {

    static let shared = SoundManager()

    private var squishAction: SKAction?
    private var audioPlayer: AVAudioPlayer?

    private init() {}

    func preloadSounds() {
        // Try to load bundled sound first
        if let url = Bundle.main.url(forResource: "squish", withExtension: "wav", subdirectory: "Sounds") {
            squishAction = SKAction.playSoundFileNamed("Sounds/squish.wav", waitForCompletion: false)
            return
        }

        // Generate procedural squish sound and save it
        if let url = generateSquishSound() {
            squishAction = SKAction.playSoundFileNamed(url.lastPathComponent, waitForCompletion: false)
        }
    }

    func playSquish(on scene: SKScene) {
        if let action = squishAction {
            scene.run(action)
        } else {
            // Fallback: play a synthesized tone via AVAudioPlayer
            playProceduralSquish()
        }
    }

    // MARK: - Procedural Squish Sound Generation

    private func generateSquishSound() -> URL? {
        let sampleRate: Double = 44100
        let duration: Double = 0.35
        let totalSamples = Int(sampleRate * duration)

        var samples = [Float](repeating: 0, count: totalSamples)

        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate

            // Low frequency "thud" component
            let thudFreq = 80.0 * exp(-t * 8.0)
            let thud = sin(2.0 * .pi * thudFreq * t) * exp(-t * 10.0) * 0.6

            // Mid-range "squash" component with frequency sweep down
            let squashFreq = 400.0 * exp(-t * 12.0)
            let squash = sin(2.0 * .pi * squashFreq * t) * exp(-t * 8.0) * 0.3

            // Noise burst for the "wet" quality
            let noise = (Double.random(in: -1...1)) * exp(-t * 15.0) * 0.4

            // High frequency "splat" transient
            let splatFreq = 1200.0 * exp(-t * 20.0)
            let splat = sin(2.0 * .pi * splatFreq * t) * exp(-t * 25.0) * 0.2

            // Bubble/squelch modulation
            let bubbleFreq = 6.0
            let bubble = 1.0 + 0.3 * sin(2.0 * .pi * bubbleFreq * t) * exp(-t * 5.0)

            let combined = (thud + squash + noise + splat) * bubble

            // Soft clip
            let clipped = tanh(combined * 1.5)
            samples[i] = Float(clipped * 0.8)
        }

        return writeWavFile(samples: samples, sampleRate: Int(sampleRate), filename: "squish_generated.wav")
    }

    private func writeWavFile(samples: [Float], sampleRate: Int, filename: String) -> URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsPath.appendingPathComponent(filename)

        let numChannels: Int16 = 1
        let bitsPerSample: Int16 = 16
        let byteRate = Int32(sampleRate) * Int32(numChannels) * Int32(bitsPerSample / 8)
        let blockAlign = numChannels * (bitsPerSample / 8)
        let dataSize = Int32(samples.count) * Int32(bitsPerSample / 8)

        var data = Data()

        // RIFF header
        data.append(contentsOf: [UInt8]("RIFF".utf8))
        appendInt32(&data, value: 36 + dataSize)
        data.append(contentsOf: [UInt8]("WAVE".utf8))

        // fmt chunk
        data.append(contentsOf: [UInt8]("fmt ".utf8))
        appendInt32(&data, value: 16)
        appendInt16(&data, value: 1) // PCM
        appendInt16(&data, value: numChannels)
        appendInt32(&data, value: Int32(sampleRate))
        appendInt32(&data, value: byteRate)
        appendInt16(&data, value: blockAlign)
        appendInt16(&data, value: bitsPerSample)

        // data chunk
        data.append(contentsOf: [UInt8]("data".utf8))
        appendInt32(&data, value: dataSize)

        for sample in samples {
            let clamped = max(-1.0, min(1.0, sample))
            let intSample = Int16(clamped * Float(Int16.max))
            appendInt16(&data, value: intSample)
        }

        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Failed to write WAV file: \(error)")
            return nil
        }
    }

    private func appendInt16(_ data: inout Data, value: Int16) {
        var v = value.littleEndian
        data.append(Data(bytes: &v, count: 2))
    }

    private func appendInt32(_ data: inout Data, value: Int32) {
        var v = value.littleEndian
        data.append(Data(bytes: &v, count: 4))
    }

    private func playProceduralSquish() {
        guard let url = generateSquishSound() else { return }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            print("Could not play squish: \(error)")
        }
    }
}
