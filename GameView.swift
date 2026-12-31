import SwiftUI
import SceneKit
import UIKit

struct GameView: View {
    @EnvironmentObject private var settings: GameSettings
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @State private var cameraMode: GameConfig.CameraMode = .chase
    @State private var isPaused = false
    @State private var speed: Float = 0
    @State private var rpm: Float = 900
    @State private var gear = 1
    @State private var steering: Float = 0
    @State private var throttle: Float = 0
    @State private var brake: Float = 0
    @State private var handbrake = false
    @State private var resetToken = 0
    var body: some View {
        ZStack {
            GameSceneView(settings: settings, cameraMode: $cameraMode, speed: $speed, rpm: $rpm, gear: $gear, steering: $steering, throttle: $throttle, brake: $brake, handbrake: $handbrake, resetToken: $resetToken)
                .ignoresSafeArea()
            hud
            controls
            if isPaused { pauseOverlay }
        }
        .statusBarHidden(true)
        .onChange(of: scenePhase) { phase in if phase != .active { isPaused = true; SoundManager.shared.pause() } }
        .onAppear { SoundManager.shared.startRace(volume: settings.masterVolume) }
        .onDisappear { SoundManager.shared.stopAll() }
    }

    private var hud: some View {
        VStack { HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) { Text("WINTER RACING").font(.caption.weight(.bold)).tracking(2); Text("\(Int(speed * 3.6))").font(.system(size: 42, weight: .heavy, design: .rounded)); Text("KM/H   •   RPM \(Int(rpm))").font(.caption.monospaced()) }
            .foregroundStyle(.white).shadow(radius: 5)
            Spacer()
            VStack(alignment: .trailing) { Text("GEAR").font(.caption); Text("\(gear)").font(.system(size: 38, weight: .bold)); Button { cameraMode = nextCamera() } label: { Image(systemName: "camera.fill").padding(12).background(.black.opacity(0.35), in: Circle()) } }
            .foregroundStyle(.white)
        }; Spacer(); HStack { Spacer(); Button { isPaused.toggle(); if isPaused { SoundManager.shared.pause() } else { SoundManager.shared.resume() } } label: { Image(systemName: isPaused ? "play.fill" : "pause.fill").padding(13).background(.black.opacity(0.35), in: Circle()) }; Button { resetToken += 1 } label: { Image(systemName: "arrow.counterclockwise").padding(13).background(.black.opacity(0.35), in: Circle()) } }.foregroundStyle(.white) }.padding(24)
    }

    private var controls: some View {
        VStack { Spacer(); HStack(alignment: .bottom) {
            if settings.controlMode == .buttons { HStack(spacing: 12) { holdButton("chevron.left", value: -1, binding: $steering); holdButton("chevron.right", value: 1, binding: $steering) } } else { SteeringWheel(value: $steering, sensitivity: settings.sensitivity).frame(width: 128, height: 128) }
            Spacer()
            VStack(spacing: 10) { holdBoolButton("hand.raised.fill", binding: $handbrake); HStack(spacing: 12) { pedal("arrowtriangle.up.fill", binding: $throttle); pedal("arrowtriangle.down.fill", binding: $brake) } }
        }.padding(24) }
    }
    private func holdBoolButton(_ icon: String, binding: Binding<Bool>) -> some View { ControlPad(icon: icon, circular: true).gesture(DragGesture(minimumDistance: 0).onChanged { _ in binding.wrappedValue = true }.onEnded { _ in binding.wrappedValue = false }) }
    private func pedal(_ icon: String, binding: Binding<Float>) -> some View { ControlPad(icon: icon).gesture(DragGesture(minimumDistance: 0).onChanged { _ in binding.wrappedValue = 1 }.onEnded { _ in binding.wrappedValue = 0 }) }
    private func holdButton(_ icon: String, value: Float, binding: Binding<Float>, circular: Bool = false) -> some View { ControlPad(icon: icon, circular: circular).gesture(DragGesture(minimumDistance: 0).onChanged { _ in binding.wrappedValue = value }.onEnded { _ in binding.wrappedValue = 0 }) }
    private func nextCamera() -> GameConfig.CameraMode { let all = GameConfig.CameraMode.allCases; return all[(all.firstIndex(of: cameraMode)! + 1) % all.count] }
    private var pauseOverlay: some View { Color.black.opacity(0.72).ignoresSafeArea().overlay(VStack(spacing: 20) { Text("ПАУЗА").font(.largeTitle.bold()); Button("Продолжить") { isPaused = false; SoundManager.shared.resume() }.buttonStyle(.borderedProminent); Button("В меню") { dismiss() }.buttonStyle(.bordered) }.foregroundStyle(.white)) }
}

private struct ControlPad: View { let icon: String; var circular = false; var body: some View { Image(systemName: icon).font(.title2.bold()).frame(width: circular ? 62 : 70, height: circular ? 62 : 70).background(.black.opacity(0.42), in: circular ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: 18))).foregroundStyle(.white) } }

private struct SteeringWheel: View { @Binding var value: Float; let sensitivity: Double; @State private var angle: Angle = .zero; var body: some View { ZStack { Circle().stroke(.white.opacity(0.75), lineWidth: 8); Circle().stroke(.white.opacity(0.18), lineWidth: 24); Image(systemName: "steeringwheel").font(.system(size: 58)).foregroundStyle(.white) }.rotationEffect(angle).gesture(DragGesture().onChanged { g in let x = max(-1, min(1, g.translation.width / 80)); value = Float(x) * Float(sensitivity); angle = .degrees(Double(x) * 90) }.onEnded { _ in withAnimation(.easeOut(duration: 0.3)) { value = 0; angle = .zero } }) } }

struct GameSceneView: UIViewRepresentable {
    let settings: GameSettings; @Binding var cameraMode: GameConfig.CameraMode; @Binding var speed: Float; @Binding var rpm: Float; @Binding var gear: Int; @Binding var steering: Float; @Binding var throttle: Float; @Binding var brake: Float; @Binding var handbrake: Bool; @Binding var resetToken: Int
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> SCNView { context.coordinator.makeView() }
    func updateUIView(_ view: SCNView, context: Context) { context.coordinator.parent = self; context.coordinator.applyCameraMode(cameraMode); if resetToken != context.coordinator.lastReset { context.coordinator.lastReset = resetToken; context.coordinator.physics?.reset() } }
    final class Coordinator: NSObject, SCNSceneRendererDelegate {
        var parent: GameSceneView; let scene = SCNScene(); var view: SCNView!; var physics: RealisticCarPhysics?; var tracks: TireTrackManager!; var lastTime: TimeInterval = 0; var lastReset = 0; var currentCamera = GameConfig.CameraMode.chase; var chaseCamera = SCNNode(); var cockpitCamera = SCNNode(); var hoodCamera = SCNNode(); var hands: SCNNode?
        init(_ parent: GameSceneView) { self.parent = parent }
        func makeView() -> SCNView {
            view = SCNView(); view.scene = scene; view.delegate = self; view.preferredFramesPerSecond = parent.settings.graphicsPreset.fps; view.antialiasingMode = parent.settings.graphicsPreset.antialiasing; view.backgroundColor = UIColor(red: 0.53, green: 0.64, blue: 0.70, alpha: 1); view.isPlaying = true; view.allowsCameraControl = false
            CityMapBuilder(scene: scene, settings: parent.settings).build(); loadCar(); setupCameras(); tracks = TireTrackManager(scene: scene, settings: parent.settings); return view
        }
        private func loadCar() {
            let car: SCNNode
            if let url = ResourceLocator.url(named: GameConfig.carResource), let loaded = try? SCNScene(url: url, options: nil) { car = SCNNode(); loaded.rootNode.childNodes.forEach { car.addChildNode($0.clone()) } } else { car = fallbackCar() }
            car.name = "PlayerBMWM4CSL"; car.position = SCNVector3(0, 0.42, 0); configureCarMaterials(car); scene.rootNode.addChildNode(car); physics = RealisticCarPhysics(carNode: car)
            if let url = ResourceLocator.url(named: GameConfig.handsResource), let loaded = try? SCNScene(url: url, options: nil) { let h = SCNNode(); loaded.rootNode.childNodes.forEach { child in if !(child.name?.lowercased().contains("wheel") ?? false) { h.addChildNode(child.clone()) } }; h.position = GameConfig.handsPosition; h.name = "DriverHands"; h.isHidden = true; car.addChildNode(h); hands = h }
        }
        private func configureCarMaterials(_ car: SCNNode) { car.enumerateChildNodes { node, _ in node.castsShadow = parent.settings.graphicsPreset.shadows; node.geometry?.materials.forEach { material in material.diffuse.mipFilter = .linear; material.normal.mipFilter = .linear; if node.name?.lowercased().contains("glass") == true { material.transparency = 0.32; material.transparencyMode = .aOne; material.writesToDepthBuffer = false } } } }
        private func fallbackCar() -> SCNNode { let body = SCNBox(width: 1.9, height: 0.55, length: 4.5, chamferRadius: 0.2); body.firstMaterial?.diffuse.contents = UIColor.darkGray; return SCNNode(geometry: body) }
        private func setupCameras() { for (node, pos, name) in [(chaseCamera, SCNVector3(0, 3.2, -8.5), "ChaseCamera"), (cockpitCamera, GameConfig.cabinCamera, "CockpitCamera"), (hoodCamera, GameConfig.hoodCamera, "HoodCamera")] { node.name = name; node.camera = SCNCamera(); node.camera?.zNear = 0.05; node.camera?.zFar = CGFloat(parent.settings.graphicsPreset.zFar); node.position = pos; scene.rootNode.addChildNode(node) }; view.pointOfView = chaseCamera }
        func applyCameraMode(_ mode: GameConfig.CameraMode) { guard mode != currentCamera else { return }; currentCamera = mode; view.pointOfView = mode == .chase ? chaseCamera : (mode == .cockpit ? cockpitCamera : hoodCamera); hands?.isHidden = mode != .cockpit; SoundManager.shared.playUI("switch1") }
        func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) { let dt = lastTime == 0 ? 1.0 / 60.0 : min(0.05, time - lastTime); lastTime = time; let input = DriveInput(throttle: parent.throttle, brake: parent.brake, steering: parent.steering, handbrake: parent.handbrake); physics?.update(deltaTime: Float(dt), input: input); guard let physics else { return }; parent.speed = physics.speed; parent.rpm = physics.rpm; parent.gear = physics.gear; hands?.eulerAngles.y = physics.steeringAngle; SoundManager.shared.update(rpm: physics.rpm, slipAngle: physics.slipAngle, volume: parent.settings.masterVolume); tracks.add(car: physics.carNode, slipAngle: physics.slipAngle, speed: physics.speed); tracks.fade(deltaTime: Float(dt)); updateFollow(car: physics.carNode, dt: Float(dt)) }
        private func updateFollow(car: SCNNode, dt: Float) { let target = car.convertPosition(SCNVector3(0, 2.8, -8.3), to: nil); chaseCamera.position = chaseCamera.position + (target - chaseCamera.position) * min(1, dt * 5); chaseCamera.look(at: car.position + SCNVector3(0, 0.7, 0)) }
    }
}
