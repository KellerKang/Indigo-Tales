import SwiftUI

struct GalleryView: View {
    let card: ProjectCard
    @EnvironmentObject private var store: IndigoProjectStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Gallery")
                    .font(.title2.bold())
                Text("Preview your cloth, then place it on a wall in AR.")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                previewArea
                arCallout
            }
            .padding()
        }
        .navigationTitle("Gallery")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var previewArea: some View {
        VStack(spacing: 16) {
            Image.indigoClothPlaceholder(from: store.finalClothImageData)
                .resizable()
                .scaledToFit()
                .frame(height: 220)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.12, green: 0.26, blue: 0.48),
                                    Color(red: 0.07, green: 0.18, blue: 0.36)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    VStack {
                        Spacer()
                        HStack {
                            Text(card.title)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Spacer()
                        }
                        .padding()
                    }
                )
            Text("This preview will show your rendered cloth once the SpriteKit pipeline exports an image.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var arCallout: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arkit")
                Text("AR Wall Placement")
                    .font(.headline)
                Spacer()
            }
            Text("Detect a vertical plane, show a dotted guide, tap to pin the framed cloth. This view will connect to ARKit/RealityKit.")
                .font(.callout)
                .foregroundStyle(.secondary)
            NavigationLink {
                ARPlacementView()
            } label: {
                Label("Launch AR preview", systemImage: "camera.viewfinder")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(card.accentColor)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.secondary.opacity(0.08)))
    }
}

#Preview {
    NavigationStack {
        GalleryView(card: ProjectCard.sampleCards.first!)
    }
}

