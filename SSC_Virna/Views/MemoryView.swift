//
//  MemoryView.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI
import RealityKit



struct MemoryView: View {
    let item: Item

    @State private var mostrarMala = false
    @State private var mostrarAjustes = false
    private let blurDoFundo: CGFloat = 14
    private let nomeCenario = "cenario1"
    
    
    @Environment(\.accessibilityReduceMotion) private var semMovimento
    @State private var brilhando = false

    @Environment(\.dismiss) private var dispensar

    var body: some View {
        ZStack {
            Image(nomeCenario)
                .resizable()
                .scaledToFill()
                .blur(radius: blurDoFundo, opaque: true)
                .drawingGroup()
                .ignoresSafeArea()

            Color.black.opacity(0.18)
                .ignoresSafeArea()

        
            HStack(alignment: .center,spacing: 70) {
                VStack (alignment: .leading, spacing: 50) {
                    MemoryPaper(item: item)
                    PrimaryButton(action: .pack) {
                        mostrarMala = true
                    }
                    
                }
                .padding(.top, 200)
                .padding(.leading, 100)
                Item3DModel(item: item)
                    .ignoresSafeArea()
                
            }
            
            
            
        }
        
        .navigationDestination(isPresented: $mostrarMala) {
            SuitcaseView()
        }
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .topLeading) {
            CircleButton(simbolo: "leftArrow", rotulo: "Voltar ao quarto") {
                dispensar()
            }
            .padding(60)
        }
        .overlay(alignment: .topTrailing) {
            CircleButton(simbolo: "config", rotulo: "Ajustes") {
                mostrarAjustes = true
            }
            .padding(60)
        }
    }
}

