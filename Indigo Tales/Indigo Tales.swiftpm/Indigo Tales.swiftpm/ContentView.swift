import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: IndigoProjectStore
    @State private var selection: ProjectCard? = ProjectCard.sampleCards.first
    @State private var centeredCard: ProjectCard? = ProjectCard.sampleCards.first
    @State private var path: [ProjectCard] = []
    @State private var showHintSheet = false
    @State private var showOrientationTip = true

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.03, green: 0.08, blue: 0.16),
                        Color(red: 0.06, green: 0.13, blue: 0.23)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 16) {
                    header
                    Group {
                        CoverFlowView(
                            cards: ProjectCard.sampleCards,
                            selection: $selection
                        ) { card in
                            store.activeCard = card
                            path.append(card)
                        }
                        .frame(height: 460)
                    }
                    .onPreferenceChange(CenteredCardPreferenceKey.self) { (values: [CardCenterValue]) in
                        guard let best = values.min(by: { abs($0.delta) < abs($1.delta) }),
                              let card = ProjectCard.sampleCards.first(where: { $0.id == best.cardId }) else { return }
                        centeredCard = card
                    }
                    actionBar
                    storySnippet
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top,46)
                .padding(.bottom, 10)
            }
            .overlay {
                if showOrientationTip {
                    orientationTipOverlay
                }
            }
            .navigationDestination(for: ProjectCard.self) { card in
                WorkbenchView(card: card)
            }
        }
        .sheet(isPresented: $showHintSheet) {
            NantongHintSheet()
        }
    }

    private var orientationTipOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    showOrientationTip = false
                    showHintSheet = true
                }
            VStack(spacing: 16) {
                Image(systemName: "ipad.and.iphone")
                    .font(.system(size: 44))
                    .foregroundStyle(.white)
                Text("Best experience")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text("The author recommends using an iPad in landscape.")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(28)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(.ultraThinMaterial))
            .padding(40)
            VStack {
                HStack {
                    Spacer()
            Button {
                showOrientationTip = false
                showHintSheet = true
            } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.9))
                            .symbolRenderingMode(.hierarchical)
                    }
                    .padding(.trailing, 24)
                    .padding(.top, 24)
                }
                Spacer()
            }
        }
    }


    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Indigo Tales：Experience Making Nantong Blue Calico")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Carve, paste, dye, reveal — then hang your blue stories on any wall.")
                .font(.callout)
                .foregroundStyle(.white.opacity(0.85))
            Text("Choose a template card below to start. You’ll go through carving the plate, spreading resist paste, dyeing in the vat, drying, and scraping to reveal your pattern. Save your cloth and place it in AR on a wall.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            Spacer()

            Button {
                showHintSheet = true
            } label: {
                Label("Hint", systemImage: "info.circle")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.bordered)

            NavigationLink {
                GalleryView(card: selection ?? ProjectCard.sampleCards.first!)
            } label: {
                Label("Gallery Preview", systemImage: "photo.on.rectangle.angled")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(.white.opacity(0.8))
        }
        .padding(.horizontal, 4)
    }

    private var storySnippet: some View {
        Group {
            if let card = centeredCard ?? selection {
                VStack(alignment: .leading, spacing: 12) {
                    Text("About this template")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.7))
                    Text(card.subtitle)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(card.prompt)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.88))
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial.opacity(0.9))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(card.accentColor.opacity(0.25), lineWidth: 1)
                        )
                )
                .animation(.easeOut(duration: 0.2), value: card.id)
            } else {
                Text("Pick a card above to start your indigo story.")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
    }
}

struct NantongHintSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Nantong blue calico")
                        .font(.title.bold())
                    Text("Nantong blue calico is a traditional resist-dyeing craft from Nantong, Jiangsu. Artisans carve stencils on oiled paper or boards, spread a paste resist through the cut-outs onto cloth, then dye the cloth in indigo vats. Where the paste covers the fabric, it stays white or light; the rest turns deep blue. After drying, the resist is scraped off to reveal the pattern.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    Text("The author's goal")
                        .font(.title2.bold())
                    Text("Indigo Tales lets you experience this process on screen: choose a template, spread paste, watch the cloth sink into the vat, lift it out to dry, then scrape to reveal your design. We hope it sparks curiosity about this heritage craft and inspires you to try it in real life.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("Hint")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
