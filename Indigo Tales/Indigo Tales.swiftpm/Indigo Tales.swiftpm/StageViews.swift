import SwiftUI
import PencilKit
import SpriteKit
import UIKit

struct CarvingStageView: View {
    @Binding var drawing: PKDrawing
    var maskImageName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Carving plate")
                    .font(.headline)
                Text("In the workshop, artisans carve the design into oiled paper or wood; the cut-out areas will later hold the resist paste. This screen shows your stencil—the white parts are where the paste goes. Tap Next to go to the paste step.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                let w = geo.size.width
                let h = min(420, w * 0.58)
                Group {
                    if let mask = maskImageName {
                        Image(mask)
                            .resizable()
                            .scaledToFit()
                            .frame(width: w, height: h)
                    } else {
                        Color.clear
                            .frame(width: w, height: h)
                            .overlay(Text("No template selected").foregroundStyle(.secondary))
                    }
                }
                .frame(width: w, height: h)
            }
            .frame(height: 420)
        }
    }
}

struct PastingStageView: View {
    let maskImageName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Paste")
                    .font(.headline)
                Text("In real production, resist paste (often soybean flour and lime) is spread through the stencil onto the cloth; only the carved areas receive it, and they will resist the dye. Here: drag your finger to move the scraper and spread paste over the plate. Stay within the template, then tap Next.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                SpriteView(scene: PasteScene(maskImageName: maskImageName))
                    .frame(width: geo.size.width, height: min(420, geo.size.width * 0.58))
            }
            .frame(height: 420)
                .overlay(alignment: .topLeading) {
                    Label("Drag scraper to spread paste", systemImage: "hand.draw.fill")
                        .font(.caption)
                        .padding(8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding()
                }
        }
    }
}

struct DyeingStageView: View {
    @State private var hasStarted = false
    @State private var clothOffset: CGFloat = -80
    @State private var clothOpacity: Double = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Dyeing")
                    .font(.headline)
                Text("In the workshop, the cloth is dipped into the indigo vat. Where the paste covers the fabric, it resists the dye so those areas stay light; the rest turns blue. Here: tap \"Start dyeing\" to watch the cloth sink into the vat, then tap Next.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                let w = geo.size.width
                let h = min(420, w * 0.58)
                ZStack {
                    Image("tub")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w, height: h)
                    Image("cloth")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.52, height: h * 0.62)
                        .offset(y: clothOffset)
                        .opacity(clothOpacity)
                }
                .frame(width: w, height: h)
            }
            .frame(height: 420)

            if !hasStarted {
                Button {
                    hasStarted = true
                    runDyeAnimation()
                } label: {
                    Label("Start dyeing", systemImage: "arrow.down.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.09, green: 0.23, blue: 0.46))
            } else {
                Button {
                    clothOffset = -80
                    clothOpacity = 1
                    runDyeAnimation()
                } label: {
                    Text("Replay")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
            }
        }
        .onAppear {
            if !hasStarted { clothOffset = -80; clothOpacity = 1 }
        }
    }

    private func runDyeAnimation() {
        withAnimation(.easeInOut(duration: 2.0)) {
            clothOffset = 80
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.easeOut(duration: 0.6)) {
                clothOpacity = 0
            }
        }
    }
}

struct DryingStageView: View {
    let card: ProjectCard
    @State private var phase: DryingPhase = .emerging
    @State private var liftOffset: CGFloat = 70
    @State private var liftOpacity: Double = 0
    @State private var hasStartedLift = false

    private enum DryingPhase {
        case emerging   // cloth coming out of vat
        case drying     // hung in sun with drops
    }

    private struct Drop {
        let x: CGFloat
        let delay: Double
        let duration: Double
        let drift: CGFloat
    }

    private let drops: [Drop] = (0..<10).map { i in
        Drop(
            x: .random(in: -0.42...0.42),
            delay: Double(i) * 0.35,
            duration: Double.random(in: 1.0...1.6),
            drift: .random(in: -10...10)
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Drying")
                    .font(.headline)
                Text("After dyeing, the cloth is lifted out and hung in the sun to dry; the paste dries on the surface and will be scraped off later. Here: tap \"Lift cloth out\" to see the cloth leave the vat, then watch it dry. Tap Next when done.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                let w = geo.size.width
                let h = min(420, w * 0.58)
                ZStack {
                    if phase == .emerging {
                        emergingView(width: w, height: h)
                    } else {
                        dryingView(width: w, height: h)
                    }
                }
                .frame(width: w, height: h)
            }
            .frame(height: 420)

            if phase == .emerging && !hasStartedLift {
                Button {
                    hasStartedLift = true
                    runLiftOutAnimation()
                } label: {
                    Label("Lift cloth out", systemImage: "arrow.up.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.09, green: 0.23, blue: 0.46))
            } else if phase == .drying {
                Button {
                    phase = .emerging
                    liftOffset = 70
                    liftOpacity = 0
                    hasStartedLift = true
                    runLiftOutAnimation()
                } label: {
                    Text("Replay")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
            }
        }
        .onAppear {
            if phase == .emerging {
                liftOffset = 70
                liftOpacity = 0
            }
        }
    }

    private func runLiftOutAnimation() {
        withAnimation(.easeInOut(duration: 2.0)) {
            liftOffset = -100
            liftOpacity = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeInOut(duration: 0.5)) {
                phase = .drying
            }
        }
    }

    @ViewBuilder
    private func emergingView(width w: CGFloat, height h: CGFloat) -> some View {
        ZStack {
            Image("tub")
                .resizable()
                .scaledToFit()
                .frame(width: w, height: h)
            if let productName = card.previewAssetName {
                let clothW = w * 0.52
                let clothH = h * 0.62
                ZStack {
                    Image(productName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: clothW, height: clothH)
                    Image(productName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: clothW, height: clothH)
                        .opacity(0.48)
                        .colorMultiply(Color(red: 0.20, green: 0.42, blue: 0.85))
                }
                .frame(width: clothW, height: clothH)
                .offset(y: liftOffset)
                .opacity(liftOpacity)
            } else {
                Image("cloth")
                    .resizable()
                    .scaledToFit()
                    .frame(width: w * 0.52, height: h * 0.62)
                    .offset(y: liftOffset)
                    .opacity(liftOpacity)
            }
        }
    }

    @ViewBuilder
    private func dryingView(width w: CGFloat, height h: CGFloat) -> some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                Image("sun")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 10)
                    .padding(.top, 6)

                if let productName = card.previewAssetName {
                    let clothW = min(360, w * 0.62)
                    let clothH = clothW * 0.75
                    let clothCenter = CGPoint(x: w / 2, y: h / 2 - 4)
                    ZStack {
                        Image(productName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: clothW, height: clothH)
                        Image(productName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: clothW, height: clothH)
                            .opacity(0.48)
                            .colorMultiply(Color(red: 0.20, green: 0.42, blue: 0.85))
                    }
                    .frame(width: clothW, height: clothH)
                    .position(clothCenter)

                    ForEach(Array(drops.enumerated()), id: \.offset) { idx, d in
                        let local = (t - d.delay).truncatingRemainder(dividingBy: d.duration)
                        let p = max(0, min(1, local / d.duration))
                        let x = clothCenter.x + d.x * clothW + sin((t + Double(idx)) * 3.2) * (d.drift * 0.25)
                        let y0 = clothCenter.y + clothH / 2 - 10
                        let y = y0 + p * 170
                        let alpha = 1 - p
                        Image("drop_")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 34)
                            .opacity(alpha)
                            .position(x: x, y: y)
                    }
                }
            }
        }
    }
}

struct RevealStageView: View {
    let previewImageName: String?
    private let scene: RevealScene

    init(previewImageName: String?) {
        self.previewImageName = previewImageName
        self.scene = RevealScene(previewImageName: previewImageName)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Reveal")
                    .font(.headline)
                Text("In the workshop, the dried resist is scraped off to reveal the white or light pattern on blue. Here: drag the scraper to remove the paste layer and reveal your design. Tap Save (bottom left) to add your cloth to the Gallery, then try AR to hang it on a wall.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                SpriteView(scene: scene)
                    .frame(width: geo.size.width, height: min(420, geo.size.width * 0.58))
            }
            .frame(height: 420)
        }
    }
}

private struct PencilCanvas: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    var allowsFinger: Bool

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.drawingPolicy = allowsFinger ? .anyInput : .pencilOnly
        canvas.delegate = context.coordinator
        canvas.tool = PKInkingTool(.pen, color: .black, width: 8)
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        uiView.drawing = drawing
        uiView.drawingPolicy = allowsFinger ? .anyInput : .pencilOnly
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(drawing: $drawing)
    }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        @Binding var drawing: PKDrawing

        init(drawing: Binding<PKDrawing>) {
            _drawing = drawing
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            drawing = canvasView.drawing
        }
    }
}

final class PasteScene: SKScene {
    private let maskImageName: String?
    private let pasteNode = SKNode()
    private let cropNode = SKCropNode()
    private var pasteShape: SKShapeNode?
    private var pasteDabPoints: [CGPoint] = []
    private var scraperNode: SKSpriteNode?
    private var lastDabPosition: CGPoint?
    private let dabSpacing: CGFloat = 7
    private let dabRadius: CGFloat = 26

    init(maskImageName: String?) {
        self.maskImageName = maskImageName
        super.init(size: CGSize(width: 640, height: 360))
        scaleMode = .resizeFill
        backgroundColor = SKColor(white: 0.94, alpha: 1.0)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        setupScene()
    }

    private func setupScene() {
        removeAllChildren()
        pasteDabPoints = []

        if let name = maskImageName, let uiImage = UIImage(named: name) {
            let tex = SKTexture(image: uiImage)
            let (fitSize, center) = aspectFitSizeAndCenter(textureSize: tex.size(), in: size)
            let bg = SKSpriteNode(texture: tex)
            bg.size = fitSize
            bg.position = center
            bg.zPosition = 0
            addChild(bg)
        }

        cropNode.maskNode = makePlateRectMask()
        cropNode.addChild(pasteNode)
        cropNode.zPosition = 1
        addChild(cropNode)

        let shape = SKShapeNode()
        shape.fillColor = .clear
        shape.strokeColor = SKColor(red: 0.96, green: 0.94, blue: 0.88, alpha: 0.28)
        shape.lineWidth = dabRadius * 2
        shape.lineCap = .round
        shape.lineJoin = .round
        shape.zPosition = 0
        pasteNode.addChild(shape)
        pasteShape = shape

        if let scraperImage = UIImage(named: "scraper") {
            let scraper = SKSpriteNode(texture: SKTexture(image: scraperImage))
            scraper.zPosition = 10
            scraper.setScale(0.22)
            scraper.position = CGPoint(x: size.width * 0.2, y: size.height * 0.75)
            addChild(scraper)
            scraperNode = scraper
        }
    }

    /// 蒙版为刻板图片的矩形范围，浆画在刻板上方且不超出图片
    private func makePlateRectMask() -> SKNode? {
        guard let name = maskImageName, let uiImage = UIImage(named: name) else { return nil }
        let (fitSize, center) = aspectFitSizeAndCenter(textureSize: uiImage.size, in: size)
        let rect = SKShapeNode(rectOf: fitSize)
        rect.position = center
        rect.fillColor = .white
        rect.strokeColor = .clear
        return rect
    }

    private func makeMaskNode() -> SKNode? {
        guard let name = maskImageName,
              let uiImage = UIImage(named: name),
              let maskImage = makeBinaryAlphaMask(from: uiImage, threshold: 0.86) else {
            return nil
        }
        let texture = SKTexture(image: maskImage)
        let (fitSize, center) = aspectFitSizeAndCenter(textureSize: texture.size(), in: size)
        let sprite = SKSpriteNode(texture: texture)
        sprite.size = fitSize
        sprite.position = center
        sprite.blendMode = .replace
        return sprite
    }

    private func makeBinaryAlphaMask(from image: UIImage, threshold: CGFloat) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let width = cg.width
        let height = cg.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var rgba = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let ctx = CGContext(
            data: &rgba,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let t = UInt8(max(0, min(255, Int(threshold * 255))))
        for y in 0..<height {
            for x in 0..<width {
                let i = y * bytesPerRow + x * bytesPerPixel
                let r = rgba[i]; let g = rgba[i + 1]; let b = rgba[i + 2]
                let lum = (UInt16(r) * 54 + UInt16(g) * 183 + UInt16(b) * 19) / 256
                let alpha: UInt8 = lum >= UInt16(t) ? 255 : 0
                rgba[i] = 255; rgba[i + 1] = 255; rgba[i + 2] = 255; rgba[i + 3] = alpha
            }
        }
        guard let out = ctx.makeImage() else { return nil }
        return UIImage(cgImage: out)
    }

    private func aspectFitSizeAndCenter(textureSize: CGSize, in sceneSize: CGSize) -> (CGSize, CGPoint) {
        let scale = min(sceneSize.width / textureSize.width, sceneSize.height / textureSize.height)
        let fitSize = CGSize(width: textureSize.width * scale, height: textureSize.height * scale)
        let center = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        return (fitSize, center)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        lastDabPosition = location
        pasteDabPoints.append(location)
        updatePastePath()
        scraperNode?.position = location
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouches(touches)
    }

    private func handleTouches(_ touches: Set<UITouch>) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        scraperNode?.position = location

        let spacingOK: Bool
        if let last = lastDabPosition {
            spacingOK = hypot(location.x - last.x, location.y - last.y) >= dabSpacing
        } else {
            spacingOK = true
        }
        let notOverlapping: Bool = pasteDabPoints.allSatisfy { p in
            hypot(location.x - p.x, location.y - p.y) >= dabRadius * 1.6
        }
        if spacingOK && notOverlapping {
            lastDabPosition = location
            pasteDabPoints.append(location)
            updatePastePath()
        }
    }

    private func updatePastePath() {
        guard let shape = pasteShape else { return }
        let path = CGMutablePath()
        guard !pasteDabPoints.isEmpty else {
            shape.path = path
            return
        }
        if pasteDabPoints.count == 1 {
            let p = pasteDabPoints[0]
            path.addEllipse(in: CGRect(x: p.x - dabRadius, y: p.y - dabRadius, width: dabRadius * 2, height: dabRadius * 2))
            shape.path = path
            shape.fillColor = SKColor(red: 0.96, green: 0.94, blue: 0.88, alpha: 0.28)
            shape.strokeColor = .clear
            shape.lineWidth = 0
        } else {
            shape.fillColor = .clear
            shape.strokeColor = SKColor(red: 0.96, green: 0.94, blue: 0.88, alpha: 0.28)
            shape.lineWidth = dabRadius * 2
            path.move(to: pasteDabPoints[0])
            for i in 1..<pasteDabPoints.count {
                path.addLine(to: pasteDabPoints[i])
            }
            shape.path = path
        }
    }
}

final class RevealScene: SKScene {
    private let previewImageName: String?
    private let revealNode = SKNode()
    private var scraperNode: SKSpriteNode?
    private var lastRevealPosition: CGPoint?
    private let revealSpacing: CGFloat = 14

    init(previewImageName: String?) {
        self.previewImageName = previewImageName
        super.init(size: CGSize(width: 640, height: 360))
        scaleMode = .resizeFill
        backgroundColor = SKColor(white: 0.95, alpha: 1.0)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        setupScene()
    }

    private func setupScene() {
        removeAllChildren()

        if let name = previewImageName, let uiImage = UIImage(named: name) {
            let tex = SKTexture(image: uiImage)
            let (fitSize, center) = aspectFitSizeAndCenter(textureSize: tex.size(), in: size)
            let product = SKSpriteNode(texture: tex)
            product.size = fitSize
            product.position = center
            product.zPosition = 0
            addChild(product)

            // A tinted "paste layer" on top (simulates slight blue after dyeing/drying).
            let tinted = SKSpriteNode(texture: tex)
            tinted.size = fitSize
            tinted.position = center
            tinted.zPosition = 1
            tinted.color = SKColor(red: 0.20, green: 0.42, blue: 0.85, alpha: 1.0)
            tinted.colorBlendFactor = 0.45
            tinted.alpha = 0.72
            addChild(tinted)

            // Revealed areas are drawn as small crops of the product above the tinted layer.
            revealNode.zPosition = 2
            addChild(revealNode)
        }

        if let scraperImage = UIImage(named: "scraper") {
            let scraper = SKSpriteNode(texture: SKTexture(image: scraperImage))
            scraper.zPosition = 15
            scraper.setScale(0.22)
            scraper.position = CGPoint(x: size.width * 0.2, y: size.height * 0.75)
            addChild(scraper)
            scraperNode = scraper
        }
    }

    private func aspectFitSizeAndCenter(textureSize: CGSize, in sceneSize: CGSize) -> (CGSize, CGPoint) {
        let scale = min(sceneSize.width / textureSize.width, sceneSize.height / textureSize.height)
        let fitSize = CGSize(width: textureSize.width * scale, height: textureSize.height * scale)
        let center = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        return (fitSize, center)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        lastRevealPosition = nil
        handleTouches(touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouches(touches)
    }

    private func handleTouches(_ touches: Set<UITouch>) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        scraperNode?.position = location

        let shouldReveal: Bool
        if let last = lastRevealPosition {
            shouldReveal = hypot(location.x - last.x, location.y - last.y) >= revealSpacing
        } else {
            shouldReveal = true
        }
        guard shouldReveal else { return }
        lastRevealPosition = location

        // Reveal: add an ellipse aligned with scraper movement direction.
        let radius: CGFloat = 22
        let dir: CGVector
        if let last = lastRevealPosition {
            dir = CGVector(dx: location.x - last.x, dy: location.y - last.y)
        } else {
            dir = CGVector(dx: 1, dy: 0)
        }
        let angle = atan2(dir.dy, dir.dx)
        let crop = SKCropNode()
        let maskSize = CGSize(width: radius * 2.6, height: radius * 1.4)
        let mask = SKShapeNode(rectOf: maskSize, cornerRadius: radius * 0.7)
        mask.fillColor = .white
        mask.strokeColor = .clear
        mask.zRotation = angle
        crop.maskNode = mask
        crop.position = location
        crop.zPosition = 2

        if let name = previewImageName, let uiImage = UIImage(named: name) {
            let tex = SKTexture(image: uiImage)
            let (fitSize, center) = aspectFitSizeAndCenter(textureSize: tex.size(), in: size)
            let sprite = SKSpriteNode(texture: tex)
            sprite.size = fitSize
            sprite.position = CGPoint(x: center.x - location.x, y: center.y - location.y)
            crop.addChild(sprite)
        }
        revealNode.addChild(crop)
    }

    func snapshotCloth() -> UIImage? {
        guard let view = self.view,
              let texture = view.texture(from: self) else { return nil }
        let cgImage = texture.cgImage()
        return UIImage(cgImage: cgImage)
    }
}

#Preview {
    ScrollView {
        CarvingStageView(drawing: .constant(PKDrawing()), maskImageName: "final1paper")
        PastingStageView(maskImageName: "final1paper")
        DyeingStageView()
        DryingStageView(card: ProjectCard.sampleCards.first!)
        RevealStageView(previewImageName: "final1")
    }
    .padding()
}

