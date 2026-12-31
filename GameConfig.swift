import Foundation
import SceneKit

struct GameConfig {
    static let gameTitle = "WINTER RACING"
    static let authorURL = URL(string: "https://t.me/vibecodefreak")!
    static let carResource = "bmw.usdz"
    static let handsResource = "wheel_hands.usdz"
    static let engineResource = "engine.mp3"
    static let tireResource = "tire_skid.mp3"
    static let wheelBase: Float = 2.85
    static let trackWidth: Float = 1.62
    static let carMass: Float = 1_625
    static let wheelRadius: Float = 0.34
    static let maxSteerAngle: Float = .pi / 2
    static let maxSpeed: Float = 82
    static let reverseSpeed: Float = 12
    static let snowGrip: Float = 0.48
    static let iceGrip: Float = 0.31
    static let dryGrip: Float = 0.92
    static let suspensionStiffness: Float = 32
    static let suspensionDamping: Float = 7
    static let weightTransfer: Float = 0.18
    static let driftSlipStart: Float = 0.22
    static let trackSegmentLimit = 500
    static let cameraFollowDistance: Float = 8.5
    static let cameraFollowHeight: Float = 3.2
    static let cabinCamera = SCNVector3(0, 1.16, 0.18)
    static let hoodCamera = SCNVector3(0, 1.05, 1.25)
    static let handsPosition = SCNVector3(0, 0.97, -0.02)

    enum GraphicsPreset: String, CaseIterable, Identifiable {
        case low = "Низкая", medium = "Средняя", high = "Высокая", ultra = "Ультра"
        var id: String { rawValue }
        var fps: Int { self == .low ? 30 : 60 }
        var antialiasing: SCNAntialiasingMode { self == .low ? .none : (self == .medium ? .multisampling2X : .multisampling4X) }
        var zFar: Double { self == .low ? 120 : (self == .medium ? 220 : (self == .high ? 360 : 520)) }
        var snowBirthRate: CGFloat { self == .low ? 90 : (self == .medium ? 180 : (self == .high ? 330 : 520)) }
        var trackLength: Int { self == .low ? 150 : (self == .medium ? 300 : GameConfig.trackSegmentLimit) }
        var shadows: Bool { self == .high || self == .ultra }
    }

    enum CameraMode: String, CaseIterable { case chase = "3-е лицо", cockpit = "1-е лицо", hood = "Капот" }
    enum ControlMode: String, CaseIterable { case buttons = "Кнопки", wheel = "Интерактивный руль" }
}
