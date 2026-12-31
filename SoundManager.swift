import Foundation
import AVFoundation

final class SoundManager: NSObject, AVAudioPlayerDelegate {
    static let shared = SoundManager()
    private var enginePlayer: AVAudioPlayer?
    private var tirePlayer: AVAudioPlayer?
    private var uiPlayers: [AVAudioPlayer] = []
    private var loopTimer: Timer?
    private(set) var volume: Float = 0.82
    private var isDriving = false

    private override init() { super.init() }

    func configure(volume: Double) {
        self.volume = Float(volume)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .gameChat, options: [.mixWithOthers, .duckOthers])
            try session.setActive(true)
        } catch { print("Audio session: \(error)") }
        enginePlayer?.volume = self.volume
        tirePlayer?.volume = 0
    }

    func startRace(volume: Double) {
        configure(volume: volume)
        stopAll()
        guard let url = ResourceLocator.url(named: "engine", withExtension: "mp3") else { return }
        do {
            enginePlayer = try AVAudioPlayer(contentsOf: url)
            enginePlayer?.delegate = self
            enginePlayer?.enableRate = true
            enginePlayer?.volume = volumeFloat
            enginePlayer?.currentTime = 0
            enginePlayer?.play()
            loopTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in self?.maintainEngineLoop() }
        } catch { print("Engine: \(error)") }
        if let tireURL = ResourceLocator.url(named: "tire_skid", withExtension: "mp3") {
            tirePlayer = try? AVAudioPlayer(contentsOf: tireURL)
            tirePlayer?.numberOfLoops = -1
            tirePlayer?.volume = 0
            tirePlayer?.prepareToPlay()
        }
    }

    func setDriving(_ driving: Bool) { isDriving = driving }
    func update(rpm: Float, slipAngle: Float, volume: Double) {
        self.volume = Float(volume)
        enginePlayer?.volume = volumeFloat
        let rpmNorm = max(0, min(1, (rpm - 800) / 6500))
        enginePlayer?.rate = 0.85 + rpmNorm * 0.8
        let slip = max(0, min(1, abs(slipAngle) / 0.75))
        tirePlayer?.volume = volumeFloat * slip
        if slip > 0.02 && tirePlayer?.isPlaying == false { tirePlayer?.play() }
        if slip <= 0.02 && tirePlayer?.isPlaying == true { tirePlayer?.pause() }
    }

    func playUI(_ name: String) {
        guard let url = ResourceLocator.url(named: name, withExtension: "wav", subdirectory: "UIAudio") else { return }
        if let p = try? AVAudioPlayer(contentsOf: url) {
            p.volume = volumeFloat
            p.play()
            uiPlayers.append(p)
            uiPlayers.removeAll { !$0.isPlaying }
        }
    }

    func stopAll() {
        loopTimer?.invalidate(); loopTimer = nil
        enginePlayer?.stop(); tirePlayer?.stop()
        uiPlayers.forEach { $0.stop() }; uiPlayers.removeAll()
    }
    func pause() { enginePlayer?.pause(); tirePlayer?.pause() }
    func resume() { if isDriving { enginePlayer?.play() } }
    private var volumeFloat: Float { max(0, min(1, volume)) }
    private func maintainEngineLoop() {
        guard let p = enginePlayer else { return }
        if p.currentTime >= 3.0 { p.currentTime = 14.0; p.play() }
        if p.currentTime >= 18.0 { p.currentTime = 14.0 }
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if player === enginePlayer { player.currentTime = 14; player.play() }
    }
}
