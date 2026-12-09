import SwiftUI
import RealityKit
import UIKit

struct Item3DModel: View {
    let item: Item

    var tamanhoDoObjeto: Float = 2.0
    var distanciaDaCamera: Float = 0.8
    var sensibilidade: Float = 0.012
    var modoDebug: Bool = false

    @State private var rotacao = SIMD2<Float>(0, 0)
    @State private var rotacaoInicial = SIMD2<Float>(0, 0)
    @State private var zoom: Float = 1.0
    @State private var zoomInicial: Float = 1.0

    var body: some View {
        ZStack {
            RealityView { content in
                content.camera = .virtual

                let alvo: SIMD3<Float> = [0, 0, -distanciaDaCamera]

                let pivo = Entity()
                pivo.name = "pivo"
                pivo.position = alvo
                content.add(pivo)

                if let modelo = try? await Entity(named: item.modelo3D) {
                    let caixa = modelo.visualBounds(relativeTo: nil)
                    let maiorLado = max(caixa.extents.x, caixa.extents.y, caixa.extents.z)
                    let fator: Float = maiorLado > 0 ? (tamanhoDoObjeto / maiorLado) : 1

                    modelo.scale = .one * fator
                    modelo.position = -caixa.center * fator

                    if modoDebug {
                        Self.pintarDeRosa(modelo)
                    }

                    pivo.addChild(modelo)
                }

                let luzPrincipal = DirectionalLight()
                luzPrincipal.light.intensity = 12000
                luzPrincipal.look(at: alvo, from: alvo + [0.6, 1.0, 0.9], relativeTo: nil)
                content.add(luzPrincipal)

                let luzPreenchimento = DirectionalLight()
                luzPreenchimento.light.intensity = 6000
                luzPreenchimento.look(at: alvo, from: alvo + [-0.9, 0.3, 0.6], relativeTo: nil)
                content.add(luzPreenchimento)

                let luzFrontal = DirectionalLight()
                luzFrontal.light.intensity = 4000
                luzFrontal.look(at: alvo, from: alvo + [0, 0, 1], relativeTo: nil)
                content.add(luzFrontal)

            } update: { content in
                guard let pivo = content.entities.first(where: { $0.name == "pivo" }) else { return }

                let yaw   = simd_quatf(angle: rotacao.x, axis: [0, 1, 0])
                let pitch = simd_quatf(angle: rotacao.y, axis: [1, 0, 0])

                pivo.orientation = yaw * pitch
                pivo.scale = .one * zoom
            }
            .allowsHitTesting(false)

            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { valor in
                            rotacao = rotacaoInicial + SIMD2(
                                Float(valor.translation.width)  * sensibilidade,
                                Float(valor.translation.height) * sensibilidade
                            )
                        }
                        .onEnded { _ in rotacaoInicial = rotacao }
                )
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { valor in
                            zoom = min(max(zoomInicial * Float(valor.magnification), 0.3), 4.0)
                        }
                        .onEnded { _ in zoomInicial = zoom }
                )
        }
        .accessibilityElement()
        .accessibilityLabel("Modelo 3D de \(item.nome). Arraste para girar, belisque para aproximar.")
    }

    private static func pintarDeRosa(_ entidade: Entity) {
        if var modelComponent = entidade.components[ModelComponent.self] {
            modelComponent.materials = modelComponent.materials.map { _ in
                UnlitMaterial(color: .systemPink)
            }
            entidade.components.set(modelComponent)
        }
        for filho in entidade.children {
            pintarDeRosa(filho)
        }
    }
}
