import SwiftUI

struct CardCenterValue: Sendable, Equatable {
    let cardId: UUID
    let delta: CGFloat
}

struct CenteredCardPreferenceKey: PreferenceKey {
    static let defaultValue: [CardCenterValue] = []
    static func reduce(value: inout [CardCenterValue], nextValue: () -> [CardCenterValue]) {
        value.append(contentsOf: nextValue())
    }
}

struct CoverFlowView: View {
    let cards: [ProjectCard]
    @Binding var selection: ProjectCard?
    var onCardSelected: ((ProjectCard) -> Void)?

    private let cardSize = CGSize(width: 320, height: 420)

    var body: some View {
        GeometryReader { geo in
            let screenMid = geo.size.width / 2

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 32) {
                    ForEach(cards) { card in
                        GeometryReader { cardGeo in
                            let midX = cardGeo.frame(in: .global).midX
                            let delta = midX - screenMid
                            let angle = Angle(degrees: Double(delta / -12))
                            let scale = max(0.8, 1 - abs(delta) / 900)

                            CardView(card: card)
                                .scaleEffect(scale)
                                .rotation3DEffect(angle, axis: (x: 0, y: 1, z: 0))
                                .opacity(Double(scale))
                                .shadow(color: card.accentColor.opacity(0.25), radius: 12, x: 0, y: 8)
                                .onTapGesture {
                                    selection = card
                                    onCardSelected?(card)
                                }
                                .preference(key: CenteredCardPreferenceKey.self, value: [CardCenterValue(cardId: card.id, delta: delta)])
                        }
                        .frame(width: cardSize.width, height: cardSize.height)
                    }
                }
                .padding(.horizontal, (geo.size.width - cardSize.width) / 2)
                .padding(.vertical, 20)
            }
        }
    }
}

private struct CardView: View {
    let card: ProjectCard

    private var isWWDC: Bool { card.previewAssetName == "wwdc" }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let preview = card.previewAssetName {
                Image(preview)
                    .resizable()
                    .aspectRatio(contentMode: isWWDC ? .fit : .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.0),
                                Color.black.opacity(0.55)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .background(isWWDC ? Color(red: 0.06, green: 0.12, blue: 0.22) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [
                                card.accentColor.opacity(0.5),
                                card.accentColor.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .blendMode(.softLight)
                    )
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(card.badgeText, systemImage: card.systemImage)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                    Spacer()
                }
                Spacer()
                Text(card.title)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text(card.subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
                Text(card.prompt)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(3)
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.white.opacity(0.04))
        )
    }
}

#Preview {
    CoverFlowView(cards: ProjectCard.sampleCards, selection: .constant(ProjectCard.sampleCards.first))
        .background(Color.black.opacity(0.8))
}

