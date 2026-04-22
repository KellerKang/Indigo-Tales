import Foundation
import SwiftUI

enum ProjectCardType: String, Hashable {
    case new
    case template
    case history
}

struct ProjectCard: Identifiable, Hashable {
    let id: UUID
    let title: String
    let subtitle: String
    let type: ProjectCardType
    let prompt: String
    let accentColor: Color
    let systemImage: String
    let previewAssetName: String?
    let maskAssetName: String?

    init(id: UUID = UUID(),
         title: String,
         subtitle: String,
         type: ProjectCardType,
         prompt: String,
         accentColor: Color = .indigo,
         systemImage: String = "sparkles",
         previewAssetName: String? = nil,
         maskAssetName: String? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.type = type
        self.prompt = prompt
        self.accentColor = accentColor
        self.systemImage = systemImage
        self.previewAssetName = previewAssetName
        self.maskAssetName = maskAssetName
    }

    var badgeText: String {
        switch type {
        case .new: return "DIY"
        case .template: return "Template"
        case .history: return "Saved"
        }
    }
}

enum WorkbenchStage: String, CaseIterable, Hashable, Identifiable {
    case carving
    case pasting
    case dyeing
    case drying
    case reveal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .carving: return "Carving Plate"
        case .pasting: return "Paste"
        case .dyeing: return "Dyeing"
        case .drying: return "Drying"
        case .reveal: return "Reveal"
        }
    }

    var detail: String {
        switch self {
        case .carving:
            return "In the workshop, the stencil is carved from oiled paper or wood; the cut-outs are where the resist paste will go. Here you see your template—tap Next when ready."
        case .pasting:
            return "Artisans spread a resist paste (e.g. soybean and lime) through the stencil onto the cloth; only the carved areas get paste. Drag the scraper to spread paste, then tap Next."
        case .dyeing:
            return "The cloth is dipped in the indigo vat; the paste blocks the dye so those areas stay light. Tap \"Start dyeing\" to watch, then Next."
        case .drying:
            return "After dyeing, the cloth is lifted out and hung in the sun to dry. Tap \"Lift cloth out\" to see it, then Next."
        case .reveal:
            return "The dried resist is scraped off to reveal the pattern. Drag the scraper here, then tap Save to add your cloth to the Gallery."
        }
    }
}

struct WorkbenchChecklistItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let note: String
    var done: Bool = false
}

struct GalleryFrame: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let style: String
}

extension ProjectCard {
    static let sampleCards: [ProjectCard] = [
        ProjectCard(
            title: "WWDC 2026",
            subtitle: "Playful commemorative plate",
            type: .template,
            prompt: "A plate designed for WWDC 2026. Mix classic indigo with a futuristic pattern, then carve, paste, dye, and reveal your own version.",
            accentColor: Color(red: 0.18, green: 0.34, blue: 0.61),
            systemImage: "flame",
            previewAssetName: "wwdc",
            maskAssetName: "wwdcpla"
        ),
        ProjectCard(
            title: "Traditional Plate 1",
            subtitle: "Classic Nantong-style stencil",
            type: .template,
            prompt: "A classic Nantong blue calico stencil. Follow the traditional motif, spread paste in the carved areas, then dye and reveal.",
            accentColor: Color(red: 0.09, green: 0.23, blue: 0.46),
            systemImage: "flame",
            previewAssetName: "final1",
            maskAssetName: "final1paper"
        ),
        ProjectCard(
            title: "Traditional Plate 2",
            subtitle: "Birds and waves",
            type: .template,
            prompt: "Birds and waves in the Nantong tradition. Use this template to experience the full resist-dyeing flow from paste to reveal.",
            accentColor: Color(red: 0.09, green: 0.23, blue: 0.46),
            systemImage: "flame",
            previewAssetName: "final2",
            maskAssetName: "final2paper"
        )
    ]
}

extension GalleryFrame {
    static let presets: [GalleryFrame] = [
        GalleryFrame(name: "Elmwood", style: "Warm brown shadow box"),
        GalleryFrame(name: "Minimal Black", style: "Thin matte frame"),
        GalleryFrame(name: "Bamboo", style: "Lightweight bamboo texture")
    ]
}

