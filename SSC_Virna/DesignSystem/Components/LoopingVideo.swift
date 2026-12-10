//
//  LoopingVideo.swift
//  SSC_Virna
//

import AVFoundation
import SwiftUI
import UIKit

/// A muted video that loops forever. Looks for `name.ext` in the bundle, then in an asset catalog data set.
struct LoopingVideo: UIViewRepresentable {
    let name: String
    var ext: String = "mp4"
    /// For videos exported on a black background without alpha: hides the black.
    var blackIsTransparent: Bool = false

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        view.backgroundColor = .clear
        guard let url = Self.url(name: name, ext: ext) else { return view }

        let player = AVQueuePlayer()
        player.isMuted = true
        player.preventsDisplaySleepDuringVideoPlayback = false
        context.coordinator.looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        if blackIsTransparent {
            view.playerLayer.compositingFilter = "screenBlendMode"
        }
        player.play()
        return view
    }

    func updateUIView(_ uiView: PlayerView, context: Context) {}

    static func dismantleUIView(_ uiView: PlayerView, coordinator: Coordinator) {
        uiView.playerLayer.player?.pause()
        coordinator.looper = nil
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var looper: AVPlayerLooper?
    }

    final class PlayerView: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }

    private static func url(name: String, ext: String) -> URL? {
        if let url = Bundle.main.url(forResource: name, withExtension: ext) { return url }
        guard let data = NSDataAsset(name: name)?.data else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).\(ext)")
        try? data.write(to: url)
        return url
    }
}
