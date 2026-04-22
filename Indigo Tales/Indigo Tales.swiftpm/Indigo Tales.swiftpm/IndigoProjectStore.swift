import Foundation
import SwiftUI
import PencilKit
import UIKit

@MainActor
final class IndigoProjectStore: ObservableObject {
    @Published var activeCard: ProjectCard? = ProjectCard.sampleCards.first

    /// Final rendered cloth image data (PNG or JPEG) to be used in Gallery and AR.
    @Published var finalClothImageData: Data?

    /// Convenience UIImage for platforms that support UIKit.
    var finalClothImage: UIImage? {
        guard let data = finalClothImageData else { return nil }
        return UIImage(data: data)
    }

    func reset() {
        activeCard = ProjectCard.sampleCards.first
        finalClothImageData = nil
    }
}

extension Image {
    /// Create a SwiftUI Image from stored cloth data when available, falling back to a placeholder.
    static func indigoClothPlaceholder(from data: Data?) -> Image {
        #if canImport(UIKit)
        if let data, let uiImage = UIImage(data: data) {
            return Image(uiImage: uiImage)
        }
        #endif
        return Image(systemName: "square.fill.on.square.fill")
    }
}

