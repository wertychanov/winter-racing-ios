import SceneKit

func + (lhs: SCNVector3, rhs: SCNVector3) -> SCNVector3 { SCNVector3(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z) }
func - (lhs: SCNVector3, rhs: SCNVector3) -> SCNVector3 { SCNVector3(lhs.x - rhs.x, lhs.y - rhs.y, lhs.z - rhs.z) }
func * (lhs: SCNVector3, rhs: Float) -> SCNVector3 { SCNVector3(lhs.x * rhs, lhs.y * rhs, lhs.z * rhs) }
func * (lhs: Float, rhs: SCNVector3) -> SCNVector3 { rhs * lhs }
func += (lhs: inout SCNVector3, rhs: SCNVector3) { lhs = lhs + rhs }
