import SpriteKit

struct PhysicsCategory {
    static let none: UInt32    = 0
    static let mud: UInt32     = 0b1
    static let wall: UInt32    = 0b10
}

class GameScene: SKScene, SKPhysicsContactDelegate {

    private var monkey: MonkeyNode!
    private var wallNode: SKSpriteNode!
    private var scoreLabel: SKLabelNode!
    private var score: Int = 0
    private var isDragging = false
    private var dragStart: CGPoint = .zero
    private var aimLine: SKShapeNode?

    // MARK: - Scene Setup

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.53, green: 0.81, blue: 0.98, alpha: 1.0) // sky blue

        physicsWorld.gravity = CGVector(dx: 0, dy: -4.0)
        physicsWorld.contactDelegate = self

        SoundManager.shared.preloadSounds()

        setupBackground()
        setupWall()
        setupMonkey()
        setupUI()
    }

    private func setupBackground() {
        // Ground
        let ground = SKSpriteNode(color: SKColor(red: 0.36, green: 0.70, blue: 0.20, alpha: 1.0), size: CGSize(width: size.width, height: size.height * 0.15))
        ground.position = CGPoint(x: size.width / 2, y: ground.size.height / 2)
        ground.zPosition = -1
        addChild(ground)

        // Sun
        let sun = SKShapeNode(circleOfRadius: 40)
        sun.fillColor = SKColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0)
        sun.strokeColor = SKColor(red: 1.0, green: 0.8, blue: 0.1, alpha: 1.0)
        sun.lineWidth = 3
        sun.position = CGPoint(x: size.width - 60, y: size.height - 80)
        sun.zPosition = -1
        addChild(sun)

        // Cloud
        addCloud(at: CGPoint(x: size.width * 0.3, y: size.height * 0.85))
        addCloud(at: CGPoint(x: size.width * 0.7, y: size.height * 0.78))
    }

    private func addCloud(at position: CGPoint) {
        let cloud = SKNode()
        let colors: SKColor = .white

        let c1 = SKShapeNode(circleOfRadius: 20)
        c1.fillColor = colors
        c1.strokeColor = .clear
        c1.position = CGPoint(x: -15, y: 0)
        cloud.addChild(c1)

        let c2 = SKShapeNode(circleOfRadius: 28)
        c2.fillColor = colors
        c2.strokeColor = .clear
        c2.position = CGPoint(x: 10, y: 8)
        cloud.addChild(c2)

        let c3 = SKShapeNode(circleOfRadius: 22)
        c3.fillColor = colors
        c3.strokeColor = .clear
        c3.position = CGPoint(x: 30, y: -2)
        cloud.addChild(c3)

        cloud.position = position
        cloud.zPosition = -1

        let drift = SKAction.sequence([
            SKAction.moveBy(x: 30, y: 0, duration: 4.0),
            SKAction.moveBy(x: -30, y: 0, duration: 4.0)
        ])
        cloud.run(SKAction.repeatForever(drift))

        addChild(cloud)
    }

    private func setupWall() {
        let wallHeight = size.height * 0.55
        let wallWidth: CGFloat = 30

        wallNode = SKSpriteNode(color: SKColor(red: 0.65, green: 0.45, blue: 0.30, alpha: 1.0), size: CGSize(width: wallWidth, height: wallHeight))
        wallNode.position = CGPoint(x: size.width - 60, y: size.height * 0.15 + wallHeight / 2)
        wallNode.zPosition = 1

        wallNode.physicsBody = SKPhysicsBody(rectangleOf: wallNode.size)
        wallNode.physicsBody?.isDynamic = false
        wallNode.physicsBody?.categoryBitMask = PhysicsCategory.wall
        wallNode.physicsBody?.contactTestBitMask = PhysicsCategory.mud
        wallNode.name = "wall"

        // Add brick pattern
        let brickSize = CGSize(width: wallWidth - 2, height: 14)
        let rows = Int(wallHeight / (brickSize.height + 2))
        for row in 0..<rows {
            let brick = SKSpriteNode(
                color: SKColor(red: 0.72, green: 0.52, blue: 0.35, alpha: 1.0),
                size: brickSize
            )
            let yOffset = -wallHeight / 2 + CGFloat(row) * (brickSize.height + 2) + brickSize.height / 2 + 2
            brick.position = CGPoint(x: row % 2 == 0 ? 0 : 2, y: yOffset)
            brick.zPosition = 0.1
            wallNode.addChild(brick)
        }

        addChild(wallNode)
    }

    private func setupMonkey() {
        monkey = MonkeyNode()
        monkey.position = CGPoint(x: 80, y: size.height * 0.15 + 50)
        monkey.zPosition = 5
        addChild(monkey)
    }

    private func setupUI() {
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.text = "Splats: 0"
        scoreLabel.fontSize = 24
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 50)
        scoreLabel.zPosition = 10
        addChild(scoreLabel)

        let instructions = SKLabelNode(fontNamed: "AvenirNext-Medium")
        instructions.text = "Drag from monkey to throw mud!"
        instructions.fontSize = 16
        instructions.fontColor = SKColor(white: 1.0, alpha: 0.8)
        instructions.position = CGPoint(x: size.width / 2, y: size.height - 78)
        instructions.zPosition = 10
        addChild(instructions)

        let fadeOut = SKAction.sequence([
            SKAction.wait(forDuration: 3.0),
            SKAction.fadeOut(withDuration: 1.0),
            SKAction.removeFromParent()
        ])
        instructions.run(fadeOut)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        let monkeyArea = CGRect(
            x: monkey.position.x - 60,
            y: monkey.position.y - 60,
            width: 120,
            height: 120
        )

        if monkeyArea.contains(location) {
            isDragging = true
            dragStart = location
            monkey.startWindup()
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isDragging, let touch = touches.first else { return }
        let location = touch.location(in: self)

        aimLine?.removeFromParent()

        let dx = dragStart.x - location.x
        let dy = dragStart.y - location.y

        // Draw aim trajectory (opposite to drag direction)
        let launchDx = dx * 3.0
        let launchDy = dy * 3.0

        let path = CGMutablePath()
        path.move(to: monkey.position)

        let steps = 20
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps) * 0.8
            let px = monkey.position.x + launchDx * t
            let py = monkey.position.y + launchDy * t + (-4.0 * 100) * t * t / 2
            path.addLine(to: CGPoint(x: px, y: py))
        }

        let line = SKShapeNode(path: path)
        line.strokeColor = SKColor(white: 1.0, alpha: 0.4)
        line.lineWidth = 2
        line.zPosition = 3
        line.lineDashPattern = [6, 4]
        aimLine = line
        addChild(line)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isDragging, let touch = touches.first else { return }
        isDragging = false
        aimLine?.removeFromParent()
        aimLine = nil

        let location = touch.location(in: self)

        let dx = dragStart.x - location.x
        let dy = dragStart.y - location.y
        let magnitude = sqrt(dx * dx + dy * dy)

        guard magnitude > 20 else {
            monkey.cancelWindup()
            return
        }

        monkey.throwAnimation()
        launchMud(dx: dx, dy: dy, magnitude: magnitude)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        isDragging = false
        aimLine?.removeFromParent()
        aimLine = nil
        monkey.cancelWindup()
    }

    // MARK: - Mud Launching

    private func launchMud(dx: CGFloat, dy: CGFloat, magnitude: CGFloat) {
        let mud = SKShapeNode(circleOfRadius: 12)
        mud.fillColor = SKColor(red: 0.40, green: 0.26, blue: 0.13, alpha: 1.0)
        mud.strokeColor = SKColor(red: 0.30, green: 0.18, blue: 0.08, alpha: 1.0)
        mud.lineWidth = 2
        mud.position = CGPoint(x: monkey.position.x + 30, y: monkey.position.y + 20)
        mud.zPosition = 4
        mud.name = "mud"

        // Add some lumpy texture
        let lump1 = SKShapeNode(circleOfRadius: 5)
        lump1.fillColor = SKColor(red: 0.45, green: 0.30, blue: 0.15, alpha: 1.0)
        lump1.strokeColor = .clear
        lump1.position = CGPoint(x: 6, y: 4)
        mud.addChild(lump1)

        let lump2 = SKShapeNode(circleOfRadius: 4)
        lump2.fillColor = SKColor(red: 0.35, green: 0.22, blue: 0.10, alpha: 1.0)
        lump2.strokeColor = .clear
        lump2.position = CGPoint(x: -5, y: -5)
        mud.addChild(lump2)

        mud.physicsBody = SKPhysicsBody(circleOfRadius: 12)
        mud.physicsBody?.categoryBitMask = PhysicsCategory.mud
        mud.physicsBody?.contactTestBitMask = PhysicsCategory.wall
        mud.physicsBody?.collisionBitMask = PhysicsCategory.wall
        mud.physicsBody?.restitution = 0.0
        mud.physicsBody?.friction = 1.0
        mud.physicsBody?.mass = 0.3

        let speedMultiplier: CGFloat = 3.0
        let impulse = CGVector(dx: dx * speedMultiplier, dy: dy * speedMultiplier)
        mud.physicsBody?.applyImpulse(impulse)

        // Spin the mud ball
        mud.physicsBody?.applyAngularImpulse(0.05)

        addChild(mud)

        // Remove mud after a few seconds if it misses
        let cleanup = SKAction.sequence([
            SKAction.wait(forDuration: 5.0),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ])
        mud.run(cleanup)
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let bodyA = contact.bodyA
        let bodyB = contact.bodyB

        let mudBody: SKPhysicsBody
        let contactPoint = contact.contactPoint

        if bodyA.categoryBitMask == PhysicsCategory.mud && bodyB.categoryBitMask == PhysicsCategory.wall {
            mudBody = bodyA
        } else if bodyB.categoryBitMask == PhysicsCategory.mud && bodyA.categoryBitMask == PhysicsCategory.wall {
            mudBody = bodyB
        } else {
            return
        }

        // Play squish sound
        SoundManager.shared.playSquish(on: self)

        // Create splat on wall
        let splat = MudSplat.create(at: contactPoint)
        splat.zPosition = 2
        addChild(splat)

        // Screen shake
        shakeScreen()

        // Update score
        score += 1
        scoreLabel.text = "Splats: \(score)"

        let scorePopup = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scorePopup.text = "+1"
        scorePopup.fontSize = 20
        scorePopup.fontColor = .yellow
        scorePopup.position = CGPoint(x: contactPoint.x + 20, y: contactPoint.y + 20)
        scorePopup.zPosition = 15
        addChild(scorePopup)

        let popAction = SKAction.group([
            SKAction.moveBy(x: 0, y: 40, duration: 0.6),
            SKAction.sequence([
                SKAction.fadeIn(withDuration: 0.1),
                SKAction.wait(forDuration: 0.3),
                SKAction.fadeOut(withDuration: 0.3)
            ])
        ])
        scorePopup.run(SKAction.sequence([popAction, SKAction.removeFromParent()]))

        // Remove mud ball
        mudBody.node?.removeFromParent()
    }

    private func shakeScreen() {
        let shakeAmount: CGFloat = 4.0
        let shakeDuration: TimeInterval = 0.05
        let shakeAction = SKAction.sequence([
            SKAction.moveBy(x: shakeAmount, y: shakeAmount, duration: shakeDuration),
            SKAction.moveBy(x: -shakeAmount * 2, y: -shakeAmount, duration: shakeDuration),
            SKAction.moveBy(x: shakeAmount, y: -shakeAmount, duration: shakeDuration),
            SKAction.moveBy(x: 0, y: shakeAmount, duration: shakeDuration)
        ])

        let camera = SKCameraNode()
        if self.camera == nil {
            self.camera = camera
            camera.position = CGPoint(x: size.width / 2, y: size.height / 2)
            addChild(camera)
        }
        self.camera?.run(shakeAction)
    }
}
