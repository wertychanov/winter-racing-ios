import Foundation
import SceneKit
import UIKit

final class CityMapBuilder {
    let scene: SCNScene
    private let settings: GameSettings
    private let roadsRoot = SCNNode()
    private let decorRoot = SCNNode()
    init(scene: SCNScene, settings: GameSettings) { self.scene = scene; self.settings = settings }

    func build() {
        roadsRoot.name = "KenneyRoadTiles"
        decorRoot.name = "WinterDecor"
        scene.rootNode.addChildNode(roadsRoot); scene.rootNode.addChildNode(decorRoot)
        addSnowFloor(); buildLoop(); addDecor(); addSnowfall()
        scene.fogColor = UIColor(red: 0.58, green: 0.68, blue: 0.75, alpha: 1)
        scene.fogStartDistance = 35
        scene.fogEndDistance = CGFloat(settings.graphicsPreset.zFar * 0.72)
        scene.lightingEnvironment.contents = UIColor(red: 0.30, green: 0.40, blue: 0.48, alpha: 1)
        scene.lightingEnvironment.intensity = 0.45
    }

    private func addSnowFloor() {
        let floor = SCNFloor(); floor.reflectivity = 0.08; floor.firstMaterial?.diffuse.contents = UIColor(white: 0.92, alpha: 1)
        floor.firstMaterial?.roughness.contents = 0.96
        let node = SCNNode(geometry: floor); node.name = "SnowPhysicsFloor"
        node.physicsBody = SCNPhysicsBody(type: .static, shape: nil); node.physicsBody?.categoryBitMask = 1
        scene.rootNode.addChildNode(node)
    }

    private func buildLoop() {
        let straight = loadTile("road-straight")
        let bend = loadTile("road-bend")
        let cross = loadTile("road-crossroad")
        let placements: [(SCNNode, SCNVector3, Float)] = [
            (straight, SCNVector3(0, 0.015, 0), 0), (straight, SCNVector3(0, 0.015, -18), 0),
            (straight, SCNVector3(0, 0.015, -36), 0), (bend, SCNVector3(10, 0.015, -46), .pi / 2),
            (straight, SCNVector3(28, 0.015, -46), .pi / 2), (straight, SCNVector3(46, 0.015, -46), .pi / 2),
            (bend, SCNVector3(56, 0.015, -36), .pi), (straight, SCNVector3(56, 0.015, -18), .pi),
            (straight, SCNVector3(56, 0.015, 0), .pi), (bend, SCNVector3(46, 0.015, 10), -.pi / 2),
            (straight, SCNVector3(28, 0.015, 10), -.pi / 2), (straight, SCNVector3(10, 0.015, 10), -.pi / 2),
            (cross, SCNVector3(0, 0.02, 0), 0)
        ]
        for (prototype, position, rotation) in placements {
            let tile = prototype.clone(); tile.position = position; tile.eulerAngles.y = rotation
            roadsRoot.addChildNode(tile.flattenedClone())
        }
    }

    private func addDecor() {
        let assets = ["light-square", "traffic-light", "road-sign-warning", "electricity-pole", "construction-cone"]
        for i in 0..<18 {
            let name = assets[i % assets.count]
            let n = loadTile(name)
            n.position = SCNVector3(Float((i % 6) * 13 - 20), 0, Float((i / 6) * -16 - 4))
            n.scale = SCNVector3(1.1, 1.1, 1.1)
            decorRoot.addChildNode(n.flattenedClone())
        }
    }

    private func loadTile(_ name: String) -> SCNNode {
        guard let url = ResourceLocator.url(named: name, withExtension: "obj", subdirectory: "Roads"),
              let loaded = try? SCNScene(url: url, options: [.checkConsistency: true]) else {
            return fallbackTile(name)
        }
        let node = SCNNode(); for child in loaded.rootNode.childNodes { node.addChildNode(child.clone()) }
        node.name = name
        let texture = ResourceLocator.image(named: "colormap", subdirectory: "Roads/Textures")
            ?? ResourceLocator.image(named: "colormap", subdirectory: "Roads")
            ?? ResourceLocator.image(named: "colormap")
        node.enumerateChildNodes { child, _ in
            if let texture { child.geometry?.firstMaterial?.diffuse.contents = texture }
            child.geometry?.firstMaterial?.diffuse.wrapS = .repeat
            child.geometry?.firstMaterial?.diffuse.wrapT = .repeat
            child.geometry?.firstMaterial?.mipFilter = .linear
            child.castsShadow = settings.graphicsPreset.shadows
        }
        return node
    }

    private func fallbackTile(_ name: String) -> SCNNode {
        let width: CGFloat = name.contains("bend") ? 18 : 8
        let box = SCNBox(width: width, height: 0.08, length: 18, chamferRadius: 0.02)
        box.firstMaterial?.diffuse.contents = UIColor(white: 0.20, alpha: 1)
        return SCNNode(geometry: box)
    }

    private func addSnowfall() {
        let p = SCNParticleSystem(); p.birthRate = settings.graphicsPreset.snowBirthRate; p.particleLifeSpan = 7; p.particleLifeSpanVariation = 3
        p.particleSize = 0.035; p.particleSizeVariation = 0.03; p.particleColor = .white
        p.emissionDuration = 0; p.emitterShape = SCNBox(width: 20, height: 0.1, length: 20, chamferRadius: 0)
        p.particleVelocity = 1.2; p.particleVelocityVariation = 0.8; p.acceleration = SCNVector3(0, -0.5, 0)
        p.isAffectedByGravity = true; p.particleImage = UIImage(named: "snowflake")
        let node = SCNNode(); node.name = "CameraSnowVolume"; node.addParticleSystem(p); scene.rootNode.addChildNode(node)
    }
}
