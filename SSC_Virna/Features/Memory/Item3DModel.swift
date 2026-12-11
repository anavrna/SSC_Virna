import SwiftUI
import RealityKit
import UIKit

struct Item3DModel: View {
    let item: Item

    var objectSize: Float = 2.0
    var cameraDistance: Float = 0.8
    var sensitivity: Float = 0.012
    var debugMode: Bool = false
    /// Idle spin speed, in radians per second. The spin pauses while the player drags.
    var spinSpeed: Float = 0.5
    /// How long after letting go before the idle spin comes back.
    var spinResumeDelay: TimeInterval = 1.5

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isInteracting = false
    @State private var lastInteraction = Date.distantPast

    @State private var rotation = SIMD2<Float>(0, 0)
    @State private var startRotation = SIMD2<Float>(0, 0)
    @State private var zoom: Float = 1.0
    @State private var startZoom: Float = 1.0

    var body: some View {
        ZStack {
            RealityView { content in
                content.camera = .virtual

                let target: SIMD3<Float> = [0, 0, -cameraDistance]

                let pivot = Entity()
                pivot.name = "pivot"
                pivot.position = target
                content.add(pivot)

                if let model = try? await Entity(named: item.content.modelName) {
                    let bounds = model.visualBounds(relativeTo: nil)
                    let longestSide = max(bounds.extents.x, bounds.extents.y, bounds.extents.z)
                    let factor: Float = longestSide > 0 ? (objectSize / longestSide) : 1

                    model.scale = .one * factor
                    model.position = -bounds.center * factor

                    if debugMode {
                        Self.paintPink(model)
                    }

                    pivot.addChild(model)
                }

                let keyLight = DirectionalLight()
                keyLight.light.intensity = 12000
                keyLight.look(at: target, from: target + [0.6, 1.0, 0.9], relativeTo: nil)
                content.add(keyLight)

                let fillLight = DirectionalLight()
                fillLight.light.intensity = 6000
                fillLight.look(at: target, from: target + [-0.9, 0.3, 0.6], relativeTo: nil)
                content.add(fillLight)

                let frontLight = DirectionalLight()
                frontLight.light.intensity = 4000
                frontLight.look(at: target, from: target + [0, 0, 1], relativeTo: nil)
                content.add(frontLight)

            } update: { content in
                guard let pivot = content.entities.first(where: { $0.name == "pivot" }) else { return }

                let yaw   = simd_quatf(angle: rotation.x, axis: [0, 1, 0])
                let pitch = simd_quatf(angle: rotation.y, axis: [1, 0, 0])

                pivot.orientation = yaw * pitch
                pivot.scale = .one * zoom
            }
            .allowsHitTesting(false)

            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isInteracting = true
                            rotation = startRotation + SIMD2(
                                Float(value.translation.width)  * sensitivity,
                                Float(value.translation.height) * sensitivity
                            )
                        }
                        .onEnded { _ in
                            startRotation = rotation
                            isInteracting = false
                            lastInteraction = .now
                        }
                )
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { value in
                            zoom = min(max(startZoom * Float(value.magnification), 0.3), 4.0)
                        }
                        .onEnded { _ in startZoom = zoom }
                )
        }
        .task { await spin() }
        .accessibilityElement()
        .accessibilityLabel("3D model of \(item.name). Drag to rotate, pinch to zoom.")
    }

    /// Turns the model slowly around its vertical axis while nobody is touching it.
    private func spin() async {
        guard !reduceMotion else { return }
        let frame: Duration = .milliseconds(16)
        var last = ContinuousClock.now
        while !Task.isCancelled {
            try? await Task.sleep(for: frame)
            let now = ContinuousClock.now
            let dt = Float((now - last) / .seconds(1))
            last = now
            guard !isInteracting,
                  Date.now.timeIntervalSince(lastInteraction) > spinResumeDelay else { continue }
            rotation.x += spinSpeed * dt
            startRotation.x = rotation.x
        }
    }

    private static func paintPink(_ entity: Entity) {
        if var modelComponent = entity.components[ModelComponent.self] {
            modelComponent.materials = modelComponent.materials.map { _ in
                UnlitMaterial(color: .systemPink)
            }
            entity.components.set(modelComponent)
        }
        for child in entity.children {
            paintPink(child)
        }
    }
}
