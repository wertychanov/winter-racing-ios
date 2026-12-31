import SwiftUI

final class GameSettings: ObservableObject {
    @AppStorage("graphicsPreset") private var presetRaw = GameConfig.GraphicsPreset.high.rawValue
    @AppStorage("controlMode") private var controlRaw = GameConfig.ControlMode.buttons.rawValue
    @AppStorage("masterVolume") var masterVolume: Double = 0.82
    @AppStorage("hapticsEnabled") var hapticsEnabled = true
    @AppStorage("sensitivity") var sensitivity: Double = 0.72

    var graphicsPreset: GameConfig.GraphicsPreset {
        get { GameConfig.GraphicsPreset(rawValue: presetRaw) ?? .high }
        set { presetRaw = newValue.rawValue; objectWillChange.send() }
    }
    var controlMode: GameConfig.ControlMode {
        get { GameConfig.ControlMode(rawValue: controlRaw) ?? .buttons }
        set { controlRaw = newValue.rawValue; objectWillChange.send() }
    }
}
