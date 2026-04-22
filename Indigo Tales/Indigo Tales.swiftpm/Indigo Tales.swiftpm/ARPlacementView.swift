import SwiftUI
import ARKit
import RealityKit
import UIKit

extension Notification.Name {
    static let arPlaceCloth = Notification.Name("arPlaceCloth")
}

struct ARPlacementView: View {
    @EnvironmentObject private var store: IndigoProjectStore

    var body: some View {
        Group {
            if ARWorldTrackingConfiguration.isSupported {
                ZStack(alignment: .bottom) {
                    ARViewContainer(imageData: store.finalClothImageData)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea(.all)
                    VStack(spacing: 16) {
                        Text("Stay about 1 m from the wall you want to hang on, aim at the spot, then tap to place.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.95))
                        Button {
                            NotificationCenter.default.post(name: .arPlaceCloth, object: nil)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "square.and.arrow.down.fill")
                                    .font(.body.weight(.semibold))
                                Text("Place here")
                                    .font(.headline.weight(.semibold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Capsule().fill(Color(red: 0.25, green: 0.35, blue: 0.55)))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            } else {
                unsupported
            }
        }
        .navigationTitle("AR wall placement")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var unsupported: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text("AR not supported on this device.")
                .font(.headline)
            Text("Try running on an A9 or later device with iOS 16+.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

private struct ARViewContainer: UIViewRepresentable {
    let imageData: Data?

    func makeCoordinator() -> Coordinator {
        Coordinator(imageData: imageData)
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        context.coordinator.arView = arView
        context.coordinator.observePlaceButton()
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.didTap(_:)))
        arView.addGestureRecognizer(tap)
        arView.session.delegate = context.coordinator
        DispatchQueue.main.async {
            startSession(on: arView, coordinator: context.coordinator)
        }
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.imageData = imageData
        let coordinator = context.coordinator
        guard !coordinator.sessionStarted else { return }
        guard uiView.bounds.width > 0, uiView.bounds.height > 0 else { return }
        startSession(on: uiView, coordinator: coordinator)
    }

    private func startSession(on view: ARView, coordinator: Coordinator) {
        guard !coordinator.sessionStarted else { return }
        coordinator.sessionStarted = true
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.environmentTexturing = .automatic
        view.session.run(config, options: [.resetTracking, .removeExistingAnchors])
    }
}

@MainActor
private final class Coordinator: NSObject, ARSessionDelegate {
    var sessionStarted = false
    weak var arView: ARView?
    var imageData: Data?

    init(imageData: Data?) {
        self.imageData = imageData
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func observePlaceButton() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(onPlaceButtonTapped),
            name: .arPlaceCloth,
            object: nil
        )
    }

    @objc private func onPlaceButtonTapped() {
        placeInFrontOfCamera()
    }

    func placeInFrontOfCamera() {
        guard let view = arView else { return }
        var t = view.cameraTransform
        let col2 = t.matrix.columns.2
        let forward = simd_normalize(SIMD3<Float>(-col2.x, -col2.y, -col2.z))
        t.translation += forward * 1.0
        let anchor = AnchorEntity(world: t.matrix)
        let entity = makeClothEntity()
        anchor.addChild(entity)
        view.scene.addAnchor(anchor)
    }

    @objc func didTap(_ gesture: UITapGestureRecognizer) {
        placeInFrontOfCamera()
    }

    private func makeClothEntity() -> ModelEntity {
        let width: Float = 0.20
        let height: Float = 0.28
        let depth: Float = 0.005
        let mesh = MeshResource.generateBox(width: width, height: height, depth: depth)
        let material: RealityKit.Material
        if let data = imageData, let mat = makeClothMaterial(from: data) {
            material = mat
        } else {
            material = SimpleMaterial(color: UIColor(red: 0.2, green: 0.35, blue: 0.55, alpha: 1), isMetallic: false)
        }
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.generateCollisionShapes(recursive: true)
        return entity
    }

    private func makeClothMaterial(from data: Data) -> SimpleMaterial? {
        guard let image = UIImage(data: data),
              let pngData = image.pngData() else { return nil }
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".png")
        do {
            try pngData.write(to: tempURL)
            defer { try? FileManager.default.removeItem(at: tempURL) }
            let texture = try TextureResource.load(contentsOf: tempURL)
            var mat = SimpleMaterial()
            mat.color = SimpleMaterial.BaseColor(tint: .white, texture: .init(texture))
            return mat
        } catch {
            return nil
        }
    }
}

#Preview {
    NavigationStack {
        ARPlacementView()
            .environmentObject(IndigoProjectStore())
    }
}
