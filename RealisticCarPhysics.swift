import Foundation
import SceneKit

struct DriveInput { var throttle: Float = 0; var brake: Float = 0; var steering: Float = 0; var handbrake: Bool = false }

final class RealisticCarPhysics {
    let carNode: SCNNode
    private(set) var speed: Float = 0
    private(set) var rpm: Float = 900
    private(set) var gear = 1
    private(set) var slipAngle: Float = 0
    private(set) var yawRate: Float = 0
    private(set) var steeringAngle: Float = 0
    private var velocity = SCNVector3Zero
    private var yaw: Float = 0
    private var pitch: Float = 0
    private var roll: Float = 0
    private let wheelNodes: [SCNNode]

    init(carNode: SCNNode) {
        self.carNode = carNode
        wheelNodes = ["wheel_front_left", "wheel_front_right", "wheel_rear_left", "wheel_rear_right"].compactMap { carNode.childNode(withName: $0, recursively: true) }
    }

    func reset() { carNode.position = SCNVector3(0, 0.42, 0); carNode.eulerAngles = .zero; velocity = .zero; yaw = 0; speed = 0; rpm = 900; gear = 1 }

    func update(deltaTime dt: Float, input: DriveInput) {
        let step = min(dt, 1.0 / 30.0)
        let forward = SCNVector3(sin(yaw), 0, cos(yaw))
        let right = SCNVector3(cos(yaw), 0, -sin(yaw))
        let longitudinal = velocity.x * forward.x + velocity.z * forward.z
        let lateral = velocity.x * right.x + velocity.z * right.z
        let speedAbs = abs(longitudinal)
        let grip = GameConfig.snowGrip * (input.handbrake ? 0.62 : 1.0)
        let frontLoad = max(0.65, min(1.35, 1.0 - input.brake * GameConfig.weightTransfer + input.throttle * GameConfig.weightTransfer))
        let rearLoad = max(0.65, min(1.35, 1.0 + input.brake * GameConfig.weightTransfer - input.throttle * GameConfig.weightTransfer))
        let engineForce = (input.throttle * (gear == 1 ? 6000 : 4400) - input.brake * 8200 * (longitudinal >= 0 ? 1 : -1))
        let drag = longitudinal * (95 + speedAbs * 1.8)
        var longitudinalAccel = (engineForce - drag) / GameConfig.carMass
        if input.throttle == 0 { longitudinalAccel -= longitudinal.sign == .minus ? -1.2 : 1.2 }
        longitudinalAccel = max(-20, min(15, longitudinalAccel))
        let rearSlip = abs(lateral) / max(4, speedAbs) + abs(input.steering) * 0.14 + (input.handbrake ? 0.32 : 0) + max(0, input.throttle - 0.65) * 0.25
        let lateralDamping = 5.2 * grip * rearLoad * max(0.25, 1 - rearSlip * 0.7)
        let lateralAccel = -lateral * lateralDamping
        velocity += forward * (longitudinalAccel * step)
        velocity += right * (lateralAccel * step)
        speed = sqrt(velocity.x * velocity.x + velocity.z * velocity.z)
        if speed > GameConfig.maxSpeed { velocity = velocity * (GameConfig.maxSpeed / speed); speed = GameConfig.maxSpeed }
        if input.brake > 0.8 && speed < 0.2 { velocity = .zero }
        steeringAngle += (input.steering * GameConfig.maxSteerAngle - steeringAngle) * min(1, step * 9)
        let yawTarget = (steeringAngle * (speedAbs / 9.0)) * (0.85 + rearSlip * 1.8)
        yawRate += (yawTarget - yawRate) * min(1, step * 5)
        yaw += yawRate * step
        slipAngle = atan2(lateral, max(0.1, abs(longitudinal))) + input.steering * 0.12
        carNode.position += velocity * step
        carNode.position.y = 0.42 + (-input.brake * 0.035 + input.throttle * 0.028)
        pitch += ((-input.brake * 0.055 + input.throttle * 0.04) - pitch) * min(1, step * 7)
        roll += ((-input.steering * min(0.09, speedAbs * 0.004)) - roll) * min(1, step * 6)
        carNode.eulerAngles = SCNVector3(pitch, yaw, roll)
        updateRPM(longitudinal: longitudinal, throttle: input.throttle)
        updateWheels()
    }

    private func updateRPM(longitudinal: Float, throttle: Float) {
        let ratios: [Float] = [3.62, 2.19, 1.51, 1.22, 1.0, 0.82]
        let ratio = ratios[max(0, min(5, gear - 1))]
        rpm = max(850, min(7200, 900 + abs(longitudinal) * 41 * ratio + throttle * 900))
        if rpm > 6800 && gear < 6 { gear += 1 }
        if rpm < 2800 && gear > 1 { gear -= 1 }
    }

    private func updateWheels() {
        guard wheelNodes.count == 4 else { return }
        for (index, node) in wheelNodes.enumerated() {
            let isFront = index < 2
            node.eulerAngles.y = isFront ? steeringAngle : 0
            node.eulerAngles.x -= CGFloat(speed * 0.02)
        }
    }
}
