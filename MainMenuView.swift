import SwiftUI
import SceneKit

struct MainMenuView: View {
    @EnvironmentObject private var settings: GameSettings
    @State private var showGame = false
    @State private var showSettings = false
    @State private var showAbout = false
    var body: some View {
        ZStack {
            MenuSceneView(settings: settings).ignoresSafeArea()
            LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom).ignoresSafeArea()
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 18) {
                    menuButton("Начать заезд") { SoundManager.shared.playUI("click1"); showGame = true }
                    menuButton("Настройки") { SoundManager.shared.playUI("switch1"); showSettings = true }
                    menuButton("Об игре") { SoundManager.shared.playUI("rollover1"); showAbout = true }
                }.padding(.leading, 38).padding(.bottom, 40)
                Spacer()
                VStack(alignment: .trailing, spacing: 14) {
                    if let image = ResourceLocator.image(named: "logo") { Image(uiImage: image).resizable().scaledToFit().frame(width: 350) } else { Text(GameConfig.gameTitle).font(.system(size: 48, weight: .black, design: .rounded)).foregroundStyle(.white) }
                    Text("REALISTIC WINTER DRIFT").font(.caption.weight(.semibold)).tracking(3).foregroundStyle(.white.opacity(0.72))
                }.padding(.trailing, 42).padding(.bottom, 42)
            }
        }
        .statusBarHidden(true)
        .fullScreenCover(isPresented: $showGame) { GameView().environmentObject(settings) }
        .sheet(isPresented: $showSettings) { SettingsView().environmentObject(settings) }
        .sheet(isPresented: $showAbout) { AboutView() }
    }
    private func menuButton(_ title: String, action: @escaping () -> Void) -> some View { Button(action: action) { Text(title).font(.system(size: 27, weight: .bold, design: .rounded)).foregroundStyle(.white).shadow(color: .black.opacity(0.8), radius: 5, y: 3) }.buttonStyle(.plain) }
}

private struct MenuSceneView: UIViewRepresentable {
    let settings: GameSettings
    func makeUIView(context: Context) -> SCNView { let view = SCNView(); let scene = SCNScene(); view.scene = scene; view.preferredFramesPerSecond = settings.graphicsPreset.fps; view.backgroundColor = UIColor(red: 0.43, green: 0.54, blue: 0.61, alpha: 1); CityMapBuilder(scene: scene, settings: settings).build(); addCar(scene: scene); addCamera(scene: scene, view: view); view.isPlaying = true; return view }
    func updateUIView(_ uiView: SCNView, context: Context) { uiView.preferredFramesPerSecond = settings.graphicsPreset.fps; uiView.antialiasingMode = settings.graphicsPreset.antialiasing }
    private func addCar(scene: SCNScene) { guard let url = ResourceLocator.url(named: GameConfig.carResource), let loaded = try? SCNScene(url: url, options: nil) else { return }; let car = SCNNode(); loaded.rootNode.childNodes.forEach { car.addChildNode($0.clone()) }; car.position = SCNVector3(0, 0.42, -4); car.eulerAngles.y = -.25; scene.rootNode.addChildNode(car); let light = SCNLight(); light.type = .omni; light.intensity = 900; light.color = UIColor.white; let l = SCNNode(); l.light = light; l.position = SCNVector3(2, 4, 3); scene.rootNode.addChildNode(l) }
    private func addCamera(scene: SCNScene, view: SCNView) { let cam = SCNNode(); cam.camera = SCNCamera(); cam.camera?.zFar = 400; cam.position = SCNVector3(7, 3.2, 10); scene.rootNode.addChildNode(cam); view.pointOfView = cam; let orbit = SCNAction.repeatForever(.sequence([.rotateBy(x: 0, y: .pi / 2, z: 0, duration: 12), .rotateBy(x: 0, y: -.pi / 2, z: 0, duration: 12)])); cam.runAction(orbit) }
}

private struct AboutView: View { @Environment(\.dismiss) private var dismiss; var body: some View { VStack(spacing: 18) { Text(GameConfig.gameTitle).font(.largeTitle.bold()); Text("Зимняя физика, задний привод и контролируемый дрифт на BMW M4 CSL.").multilineTextAlignment(.center); Link("Автор: @vibecodefreak", destination: GameConfig.authorURL); Button("Закрыть") { dismiss() }.buttonStyle(.borderedProminent) }.padding(40).presentationDetents([.medium]) } }
