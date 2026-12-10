//
//  AudioManager.swift
//  SSC_Virna
//

import AVFoundation
import Observation

/// Background music + item sounds, with the volumes the settings sheet controls.
@Observable
final class AudioManager {

    var musicVolume: Float = 0.6 {
        didSet { musicPlayer?.volume = musicVolume }
    }
    var effectsVolume: Float = 0.8

    @ObservationIgnored private var musicPlayer: AVAudioPlayer?
    @ObservationIgnored private var effectPlayers: [AVAudioPlayer] = []

    func playMusic(_ name: String, ext: String = "mp3") {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = musicVolume
        player.play()
        musicPlayer = player
    }

    func playEffect(_ name: String, ext: String = "mp3") {
        guard !name.isEmpty,
              let url = Bundle.main.url(forResource: name, withExtension: ext),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.volume = effectsVolume
        player.play()
        effectPlayers.removeAll { !$0.isPlaying }
        effectPlayers.append(player)
    }
}
