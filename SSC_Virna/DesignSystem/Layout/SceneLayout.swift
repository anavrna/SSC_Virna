//
//  SceneLayout.swift
//  SSC_Virna
//

import SwiftUI

extension Image {
    static func assetSize(_ name: String) -> CGSize {
        UIImage(named: name)?.size ?? CGSize(width: 1, height: 1)
    }
}

/// A rect expressed as fractions (0...1) of a scene artwork, so layouts survive any iPad size.
struct NormalizedArea {
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat = 0

    func rect(in area: CGRect) -> CGRect {
        CGRect(
            x: area.minX + x * area.width,
            y: area.minY + y * area.height,
            width: width * area.width,
            height: height * area.height
        )
    }

    func rect(in area: CGRect, aspectRatio: CGFloat) -> CGRect {
        let finalWidth = width * area.width
        return CGRect(
            x: area.minX + x * area.width,
            y: area.minY + y * area.height,
            width: finalWidth,
            height: aspectRatio > 0 ? finalWidth / aspectRatio : finalWidth
        )
    }
}

enum SceneLayout {
    /// Primary buttons on full-scene screens, as fractions of the artwork.
    /// "Next step" actions (Pack, Finish) go bottom-right; going back (Room) goes bottom-left.
    static let nextButtonPoint = UnitPoint(x: 0.87, y: 0.91)
    static let returnButtonPoint = UnitPoint(x: 0.13, y: 0.91)

    static func nextButtonPosition(in scene: CGRect) -> CGPoint {
        position(of: nextButtonPoint, in: scene)
    }

    static func returnButtonPosition(in scene: CGRect) -> CGPoint {
        position(of: returnButtonPoint, in: scene)
    }

    private static func position(of point: UnitPoint, in scene: CGRect) -> CGPoint {
        CGPoint(x: scene.minX + point.x * scene.width,
                y: scene.minY + point.y * scene.height)
    }

    /// Rect occupied by an "aspect fill" artwork inside the available size.
    static func imageRect(_ name: String, in available: CGSize) -> CGRect {
        let image = Image.assetSize(name)
        guard image.width > 0, image.height > 0 else {
            return CGRect(origin: .zero, size: available)
        }
        let scale = max(available.width / image.width, available.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(
            x: (available.width - size.width) / 2,
            y: (available.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
    }
}
