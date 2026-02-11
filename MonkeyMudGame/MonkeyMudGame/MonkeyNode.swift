import SpriteKit

class MonkeyNode: SKNode {

    private var body: SKShapeNode!
    private var head: SKShapeNode!
    private var leftEye: SKShapeNode!
    private var rightEye: SKShapeNode!
    private var mouth: SKShapeNode!
    private var leftArm: SKShapeNode!
    private var rightArm: SKShapeNode!
    private var tail: SKShapeNode!

    private let brownColor = SKColor(red: 0.55, green: 0.33, blue: 0.14, alpha: 1.0)
    private let lightBrown = SKColor(red: 0.76, green: 0.60, blue: 0.42, alpha: 1.0)
    private let darkBrown = SKColor(red: 0.40, green: 0.22, blue: 0.08, alpha: 1.0)

    override init() {
        super.init()
        buildMonkey()
        idleAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildMonkey() {
        // Body
        body = SKShapeNode(ellipseOf: CGSize(width: 40, height: 50))
        body.fillColor = brownColor
        body.strokeColor = darkBrown
        body.lineWidth = 2
        body.position = CGPoint(x: 0, y: 0)
        addChild(body)

        // Belly
        let belly = SKShapeNode(ellipseOf: CGSize(width: 26, height: 32))
        belly.fillColor = lightBrown
        belly.strokeColor = .clear
        belly.position = CGPoint(x: 0, y: -2)
        body.addChild(belly)

        // Head
        head = SKShapeNode(circleOfRadius: 22)
        head.fillColor = brownColor
        head.strokeColor = darkBrown
        head.lineWidth = 2
        head.position = CGPoint(x: 0, y: 38)
        addChild(head)

        // Face
        let face = SKShapeNode(ellipseOf: CGSize(width: 28, height: 20))
        face.fillColor = lightBrown
        face.strokeColor = .clear
        face.position = CGPoint(x: 0, y: -4)
        head.addChild(face)

        // Left eye
        leftEye = SKShapeNode(circleOfRadius: 5)
        leftEye.fillColor = .white
        leftEye.strokeColor = darkBrown
        leftEye.lineWidth = 1
        leftEye.position = CGPoint(x: -8, y: 4)
        head.addChild(leftEye)

        let leftPupil = SKShapeNode(circleOfRadius: 2.5)
        leftPupil.fillColor = .black
        leftPupil.strokeColor = .clear
        leftPupil.position = CGPoint(x: 1, y: 0)
        leftEye.addChild(leftPupil)

        // Right eye
        rightEye = SKShapeNode(circleOfRadius: 5)
        rightEye.fillColor = .white
        rightEye.strokeColor = darkBrown
        rightEye.lineWidth = 1
        rightEye.position = CGPoint(x: 8, y: 4)
        head.addChild(rightEye)

        let rightPupil = SKShapeNode(circleOfRadius: 2.5)
        rightPupil.fillColor = .black
        rightPupil.strokeColor = .clear
        rightPupil.position = CGPoint(x: 1, y: 0)
        rightEye.addChild(rightPupil)

        // Mouth (smile)
        let mouthPath = CGMutablePath()
        mouthPath.move(to: CGPoint(x: -6, y: -9))
        mouthPath.addQuadCurve(to: CGPoint(x: 6, y: -9), control: CGPoint(x: 0, y: -14))
        mouth = SKShapeNode(path: mouthPath)
        mouth.strokeColor = darkBrown
        mouth.lineWidth = 2
        mouth.fillColor = .clear
        head.addChild(mouth)

        // Left ear
        let leftEar = SKShapeNode(circleOfRadius: 8)
        leftEar.fillColor = lightBrown
        leftEar.strokeColor = darkBrown
        leftEar.lineWidth = 1.5
        leftEar.position = CGPoint(x: -20, y: 6)
        head.addChild(leftEar)

        // Right ear
        let rightEar = SKShapeNode(circleOfRadius: 8)
        rightEar.fillColor = lightBrown
        rightEar.strokeColor = darkBrown
        rightEar.lineWidth = 1.5
        rightEar.position = CGPoint(x: 20, y: 6)
        head.addChild(rightEar)

        // Left arm
        let leftArmPath = CGMutablePath()
        leftArmPath.move(to: CGPoint(x: 0, y: 0))
        leftArmPath.addQuadCurve(to: CGPoint(x: -25, y: -15), control: CGPoint(x: -20, y: 5))
        leftArm = SKShapeNode(path: leftArmPath)
        leftArm.strokeColor = brownColor
        leftArm.lineWidth = 8
        leftArm.lineCap = .round
        leftArm.position = CGPoint(x: -15, y: 12)
        leftArm.zPosition = -0.1
        addChild(leftArm)

        // Right arm (throwing arm)
        let rightArmPath = CGMutablePath()
        rightArmPath.move(to: CGPoint(x: 0, y: 0))
        rightArmPath.addQuadCurve(to: CGPoint(x: 25, y: -10), control: CGPoint(x: 20, y: 8))
        rightArm = SKShapeNode(path: rightArmPath)
        rightArm.strokeColor = brownColor
        rightArm.lineWidth = 8
        rightArm.lineCap = .round
        rightArm.position = CGPoint(x: 15, y: 12)
        rightArm.zPosition = -0.1
        addChild(rightArm)

        // Legs
        let leftLeg = SKShapeNode(ellipseOf: CGSize(width: 14, height: 18))
        leftLeg.fillColor = brownColor
        leftLeg.strokeColor = darkBrown
        leftLeg.lineWidth = 1.5
        leftLeg.position = CGPoint(x: -10, y: -30)
        addChild(leftLeg)

        let rightLeg = SKShapeNode(ellipseOf: CGSize(width: 14, height: 18))
        rightLeg.fillColor = brownColor
        rightLeg.strokeColor = darkBrown
        rightLeg.lineWidth = 1.5
        rightLeg.position = CGPoint(x: 10, y: -30)
        addChild(rightLeg)

        // Tail
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: 0, y: 0))
        tailPath.addCurve(
            to: CGPoint(x: -30, y: 20),
            control1: CGPoint(x: -15, y: -20),
            control2: CGPoint(x: -35, y: 5)
        )
        tail = SKShapeNode(path: tailPath)
        tail.strokeColor = brownColor
        tail.lineWidth = 5
        tail.lineCap = .round
        tail.position = CGPoint(x: -15, y: -15)
        tail.zPosition = -0.2
        addChild(tail)
    }

    func idleAnimation() {
        // Gentle bobbing
        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 3, duration: 0.8),
            SKAction.moveBy(x: 0, y: -3, duration: 0.8)
        ])
        body.run(SKAction.repeatForever(bob), withKey: "idle")

        // Tail sway
        let sway = SKAction.sequence([
            SKAction.rotate(byAngle: 0.15, duration: 0.6),
            SKAction.rotate(byAngle: -0.15, duration: 0.6)
        ])
        tail.run(SKAction.repeatForever(sway), withKey: "tailSway")

        // Blink
        let blink = SKAction.sequence([
            SKAction.wait(forDuration: 2.5, withRange: 2.0),
            SKAction.scaleY(to: 0.1, duration: 0.08),
            SKAction.scaleY(to: 1.0, duration: 0.08)
        ])
        leftEye.run(SKAction.repeatForever(blink), withKey: "blink")
        rightEye.run(SKAction.repeatForever(blink), withKey: "blink")
    }

    func startWindup() {
        rightArm.removeAction(forKey: "idle")

        let windUp = SKAction.rotate(toAngle: -CGFloat.pi / 3, duration: 0.2)
        rightArm.run(windUp, withKey: "windup")

        // Excited expression - widen eyes
        let widen = SKAction.scale(to: 1.3, duration: 0.2)
        leftEye.run(widen)
        rightEye.run(widen)
    }

    func throwAnimation() {
        // Arm throw forward
        let throwForward = SKAction.sequence([
            SKAction.rotate(toAngle: CGFloat.pi / 4, duration: 0.1),
            SKAction.rotate(toAngle: 0, duration: 0.3)
        ])
        rightArm.run(throwForward)

        // Body lunge
        let lunge = SKAction.sequence([
            SKAction.moveBy(x: 8, y: 0, duration: 0.1),
            SKAction.moveBy(x: -8, y: 0, duration: 0.2)
        ])
        body.run(lunge)

        // Head follows
        let headFollow = SKAction.sequence([
            SKAction.moveBy(x: 5, y: 0, duration: 0.1),
            SKAction.moveBy(x: -5, y: 0, duration: 0.2)
        ])
        head.run(headFollow)

        // Reset eyes
        let resetEyes = SKAction.sequence([
            SKAction.wait(forDuration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        leftEye.run(resetEyes)
        rightEye.run(resetEyes)
    }

    func cancelWindup() {
        let reset = SKAction.rotate(toAngle: 0, duration: 0.2)
        rightArm.run(reset)

        let resetEyes = SKAction.scale(to: 1.0, duration: 0.1)
        leftEye.run(resetEyes)
        rightEye.run(resetEyes)
    }
}
