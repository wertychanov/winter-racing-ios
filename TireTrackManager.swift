import Foundation
import SceneKit
import UIKit

final class TireTrackManager {
    private struct Segment { var center: SCNVector3; var width: Float; var alpha: CGFloat; var drifting: Bool }
    private var buffers: [[Segment]] = Array(repeating: [], count: 4)
    private let nodes: [SCNNode]
    private let material: SCNMaterial
    private var maxSegments: Int = GameConfig.trackSegmentLimit

    init(scene: SCNScene, settings: GameSettings) {
        maxSegments = settings.graphicsPreset.trackLength
        material = SCNMaterial(); material.diffuse.contents = UIColor(white: 0.08, alpha: 0.62); material.isDoubleSided = true
        material.transparencyMode = .aOne; material.normal.contents = UIImage(named: "snow_normal")
        nodes = (0..<4).map { i in let n = SCNNode(); n.name = "TireTrack_\(i)"; scene.rootNode.addChildNode(n); return n }
    }

    func add(car: SCNNode, slipAngle: Float, speed: Float) {
        let positions = [SCNVector3(-0.74, 0.03, 1.18), SCNVector3(0.74, 0.03, 1.18), SCNVector3(-0.74, 0.03, -1.18), SCNVector3(0.74, 0.03, -1.18)]
        let drifting = abs(slipAngle) > GameConfig.driftSlipStart
        for i in 0..<4 {
            let p = car.convertPosition(positions[i], to: nil)
            buffers[i].append(Segment(center: p, width: drifting ? 0.22 : 0.14, alpha: 1, drifting: drifting))
            if buffers[i].count > maxSegments { buffers[i].removeFirst(buffers[i].count - maxSegments) }
            rebuild(index: i)
        }
    }

    func fade(deltaTime: Float) {
        for i in 0..<4 {
            for j in buffers[i].indices { buffers[i][j].alpha = max(0, buffers[i][j].alpha - CGFloat(deltaTime * 0.012)) }
            rebuild(index: i)
        }
    }

    private func rebuild(index: Int) {
        let segments = buffers[index].filter { $0.alpha > 0.01 }
        guard segments.count > 1 else { nodes[index].geometry = nil; return }
        var vertices: [SCNVector3] = []; var colors: [Float] = []; var indices: [Int32] = []
        for i in segments.indices {
            let s = segments[i]; let next = segments[min(i + 1, segments.count - 1)]
            let dx = next.center.x - s.center.x, dz = next.center.z - s.center.z
            let length = max(0.001, sqrt(dx * dx + dz * dz)); let nx = -dz / length * s.width; let nz = dx / length * s.width
            vertices.append(SCNVector3(s.center.x + nx, s.center.y, s.center.z + nz)); vertices.append(SCNVector3(s.center.x - nx, s.center.y, s.center.z - nz))
            let tint: CGFloat = s.drifting ? 0.16 : 0.45; colors += [Float(tint), Float(tint), Float(tint), Float(s.alpha), Float(tint), Float(tint), Float(tint), Float(s.alpha)]
            if i > 0 { let base = Int32(i * 2); indices += [base - 2, base - 1, base, base - 1, base + 1, base] }
        }
        let source = SCNGeometrySource(vertices: vertices)
        let colorData = colors.withUnsafeBytes { Data($0) }
        let colorSource = SCNGeometrySource(data: colorData, semantic: .color, vectorCount: vertices.count, usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
        let element = SCNGeometryElement(indices: indices, primitiveType: .triangles)
        let geometry = SCNGeometry(sources: [source, colorSource], elements: [element]); geometry.firstMaterial = material
        nodes[index].geometry = geometry
    }
}
