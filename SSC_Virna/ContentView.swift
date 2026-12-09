import SwiftUI
import Playgrounds

extension Image {
    static func tamanhoDoAsset(_ nome: String) -> CGSize {
        #if canImport(UIKit)
        UIImage(named: nome)?.size ?? CGSize(width: 1, height: 1)
        #else
        NSImage(named: nome)?.size ?? CGSize(width: 1, height: 1)
        #endif
    }
}

struct ContentView: View {
    @State private var selecionado: Item?
    @State private var mostrarAjustes = false
    private let nomeCenario = "cenario1"

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let arte = Image.tamanhoDoAsset(nomeCenario)
                let escala = max(geo.size.width / arte.width,
                                 geo.size.height / arte.height)
                let largura = arte.width * escala
                let altura = arte.height * escala

                ZStack {
                    Image(nomeCenario)
                        .resizable()
                        .frame(width: largura, height: altura)

                    ForEach(Item.allCases) { item in
                        CollectibleItem(item: item) {
                            selecionado = item
                        }
                        .position(x: item.posicao.x * largura,
                                  y: item.posicao.y * altura)
                    }
                }
                .frame(width: largura, height: altura)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                .clipped()
                .overlay(alignment: .top) {
                    InstructionPaper(instrucao: "Pick up the necklace and discover its story")
                        .padding(.top, 60)
                }
                .overlay(alignment: .topTrailing) {
                    CircleButton(simbolo: "config", rotulo: "Ajustes") {
                        mostrarAjustes = true
                    }
                    .padding(70)
                }
            }
            .ignoresSafeArea()
            .navigationDestination(item: $selecionado) { item in
                MemoryView(item: item)
            }
        }
    }
}

#Preview {
    ContentView()
}

