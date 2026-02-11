import SpriteKit

class MudSplat {

    static func create(at position: CGPoint) -> SKNode {
        let splatNode = SKNode()
        splatNode.position = position

        let mudColor = SKColor(red: 0.40, green: 0.26, blue: 0.13, alpha: 1.0)
        let mudColorLight = SKColor(red: 0.48, green: 0.33, blue: 0.18, alpha: 1.0)
        let mudColorDark = SKColor(red: 0.30, green: 0.18, blue: 0.08, alpha: 1.0)

        // Main splat blob
        let mainBlob = SKShapeNode(circleOfRadius: CGFloat.random(in: 14...20))
        mainBlob.fillColor = mudColor
        mainBlob.strokeColor = mudColorDark
        mainBlob.lineWidth = 1.5
        mainBlob.position = .zero
        splatNode.addChild(mainBlob)

        // Surrounding splatter blobs
        let blobCount = Int.random(in: 5...9)
        for _ in 0..<blobCount {
            let radius = CGFloat.random(in: 4...10)
            let blob = SKShapeNode(circleOfRadius: radius)
            blob.fillColor = [mudColor, mudColorLight, mudColorDark].randomElement()!
            blob.strokeColor = .clear
            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 10...30)
            blob.position = CGPoint(x: cos(angle) * distance, y: sin(angle) * distance)
            splatNode.addChild(blob)
        }

        // Drip trails running down from the splat
        let dripCount = Int.random(in: 1...3)
        for i in 0..<dripCount {
            let dripWidth = CGFloat.random(in: 3...6)
            let dripHeight = CGFloat.random(in: 20...50)
            let drip = SKShapeNode(rectOf: CGSize(width: dripWidth, height: dripHeight), cornerRadius: dripWidth / 2)
            drip.fillColor = mudColor.withAlphaComponent(0.7)
            drip.strokeColor = .clear
            let xOffset = CGFloat(i - dripCount / 2) * 8 + CGFloat.random(in: -3...3)
            drip.position = CGPoint(x: xOffset, y: -15)
            drip.alpha = 0

            splatNode.addChild(drip)

            // Animate drip running down
            let dripAction = SKAction.sequence([
                SKAction.wait(forDuration: Double.random(in: 0.2...0.8)),
                SKAction.group([
                    SKAction.fadeIn(withDuration: 0.2),
                    SKAction.moveBy(x: 0, y: -dripHeight, duration: Double.random(in: 1.0...2.5))
                ])
            ])
            drip.run(dripAction)
        }

        // Impact animation: scale up then settle
        splatNode.setScale(0.3)
        let impactAnimation = SKAction.sequence([
            SKAction.scale(to: 1.3, duration: 0.08),
            SKAction.scale(to: 0.95, duration: 0.06),
            SKAction.scale(to: 1.0, duration: 0.04)
        ])
        splatNode.run(impactAnimation)

        // Particle burst on impact
        addImpactParticles(to: splatNode)

        return splatNode
    }

    private static func addImpactParticles(to parent: SKNode) {
        let particleCount = Int.random(in: 6...12)
        for _ in 0..<particleCount {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.5...4))
            particle.fillColor = SKColor(red: 0.45, green: 0.30, blue: 0.15, alpha: 1.0)
            particle.strokeColor = .clear
            particle.position = .zero
            parent.addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 20...60)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let burst = SKAction.group([
                SKAction.move(by: CGVector(dx: dx, dy: dy), duration: 0.3),
                SKAction.sequence([
                    SKAction.wait(forDuration: 0.15),
                    SKAction.fadeOut(withDuration: 0.15)
                ]),
                SKAction.scale(to: 0.2, duration: 0.3)
            ])
            particle.run(SKAction.sequence([burst, SKAction.removeFromParent()]))
        }
    }
}
