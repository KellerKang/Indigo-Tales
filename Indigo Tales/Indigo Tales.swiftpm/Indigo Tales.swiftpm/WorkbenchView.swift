import SwiftUI
import PencilKit
import UIKit

struct WorkbenchView: View {
    let card: ProjectCard
    @EnvironmentObject private var store: IndigoProjectStore

    @State private var stage: WorkbenchStage = .carving
    @State private var carvingDrawing = PKDrawing()
    @State private var showSavedAlert = false
    @State private var checklist: [WorkbenchChecklistItem] = [
        WorkbenchChecklistItem(title: "Pick a tool", note: "Select pencil or finger input for carving."),
        WorkbenchChecklistItem(title: "Add template", note: "Overlay a motif; carve extra details."),
        WorkbenchChecklistItem(title: "Haptics & audio", note: "Light scrape feedback on strokes.")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.systemGroupedBackground),
                    Color(.secondarySystemBackground)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)

            VStack(spacing: 12) {
                ZStack(alignment: .trailing) {
                    stageWorkspace
                        .frame(maxWidth: .infinity)
                    stepRail
                        .padding(.trailing, 10)
                }
                .frame(maxHeight: .infinity, alignment: .top)

                navigationButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
        }
        .navigationTitle(card.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Saved", isPresented: $showSavedAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your cloth has been saved. You can view it in the Gallery.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(card.subtitle)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            Text(card.prompt)
                .font(.callout)
            TagCapsule(text: stage.title)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(card.accentColor.opacity(0.1))
        )
    }

    private var stagePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(WorkbenchStage.allCases) { item in
                    Button {
                        stage = item
                    } label: {
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(item == stage ? card.accentColor.opacity(0.2) : Color.secondary.opacity(0.08))
                            )
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var stageDetail: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(stage.title)
                .font(.title2.bold())
            Text(stage.detail)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private var stageWorkspace: some View {
        Group {
            switch stage {
            case .carving:
                CarvingStageView(drawing: $carvingDrawing, maskImageName: card.maskAssetName)
            case .pasting:
                PastingStageView(maskImageName: card.maskAssetName)
            case .dyeing:
                DyeingStageView()
            case .drying:
                DryingStageView(card: card)
            case .reveal:
                RevealStageView(previewImageName: card.previewAssetName)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private var navigationButtons: some View {
        HStack {
            if stage == .reveal {
                Button {
                    saveFinalCloth()
                } label: {
                    Text("Save")
                        .bold()
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(card.accentColor))
                        .foregroundStyle(.white)
                }
                .accessibilityLabel("Save finished cloth")
            } else {
                Button {
                    advanceStage()
                } label: {
                    Text("Next")
                        .bold()
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(card.accentColor))
                        .foregroundStyle(.white)
                }
                .accessibilityLabel("Advance to \(nextLabel)")
            }
            Spacer()
            NavigationLink("Gallery") {
                GalleryView(card: card)
            }
            .buttonStyle(.bordered)
        }
    }

    private func saveFinalCloth() {
        guard let name = card.previewAssetName,
              let image = UIImage(named: name),
              let data = image.pngData() else { return }
        store.finalClothImageData = data
        showSavedAlert = true
    }

    private var nextLabel: String {
        switch stage {
        case .carving: return "Next: Paste"
        case .pasting: return "Next: Dyeing"
        case .dyeing: return "Next: Drying"
        case .drying: return "Next: Reveal"
        case .reveal: return "Done"
        }
    }

    private func advanceStage() {
        let stages = WorkbenchStage.allCases
        if let index = stages.firstIndex(of: stage), index < stages.count - 1 {
            stage = stages[index + 1]
        }
    }

    private var stepRail: some View {
        VStack(spacing: 12) {
            Spacer()
            ForEach(WorkbenchStage.allCases) { s in
                VStack(spacing: 4) {
                    Text(s == stage ? "Step \(WorkbenchStage.allCases.firstIndex(of: s)! + 1)" : "")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Circle()
                        .strokeBorder(Color.white.opacity(0.6), lineWidth: 2)
                        .background(Circle().fill(s == stage ? card.accentColor : Color.clear))
                        .frame(width: 14, height: 14)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

private struct StagePreview: View {
    let stage: WorkbenchStage
    let accentColor: Color

    var body: some View {
        switch stage {
        case .carving:
            Canvas { context, size in
                context.fill(
                    Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 20),
                    with: .color(Color(red: 0.82, green: 0.72, blue: 0.58))
                )
                let stroke = Path { path in
                    path.move(to: CGPoint(x: size.width * 0.2, y: size.height * 0.8))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.9, y: size.height * 0.2),
                        control1: CGPoint(x: size.width * 0.4, y: size.height * 0.6),
                        control2: CGPoint(x: size.width * 0.7, y: size.height * 0.4)
                    )
                }
                context.stroke(stroke, with: .color(.black), lineWidth: 6)
            }
        case .pasting:
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(colors: [.gray.opacity(0.8), .gray.opacity(0.5)], startPoint: .top, endPoint: .bottom)
                )
                .overlay(
                    Image(systemName: "hand.draw.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.9))
                )
        case .dyeing:
            ZStack {
                Color(.systemBackground)
                Image("tub")
                    .resizable()
                    .scaledToFit()
                    .opacity(0.9)
            }
        case .drying:
            ZStack {
                Color(.systemBackground)
                Image("sun")
                    .resizable()
                    .scaledToFit()
                    .padding(28)
                Image("drop_")
                    .resizable()
                    .scaledToFit()
                    .padding(60)
            }
        case .reveal:
            ZStack {
                Color(red: 0.07, green: 0.23, blue: 0.46)
                VStack(spacing: 12) {
                    Text("Scratch to reveal white motifs")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Image(systemName: "sparkles")
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

private struct TagCapsule: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(Color.secondary.opacity(0.12))
            )
    }
}

#Preview {
    NavigationStack {
        WorkbenchView(card: ProjectCard.sampleCards.first!)
    }
}

