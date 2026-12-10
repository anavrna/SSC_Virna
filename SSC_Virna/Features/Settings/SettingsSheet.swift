//
//  SettingsSheet.swift
//  SSC_Virna
//

import SwiftUI

struct SettingsSheet: View {
    @Environment(AudioManager.self) private var audio
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var audio = audio

        NavigationStack {
            Form {
                Section("Sound") {
                    LabeledContent("Music") {
                        Slider(value: $audio.musicVolume, in: 0...1)
                    }
                    LabeledContent("Objects") {
                        Slider(value: $audio.effectsVolume, in: 0...1)
                    }
                }
            }
            .font(Typography.body)
            .navigationTitle("Settings")
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }
}
