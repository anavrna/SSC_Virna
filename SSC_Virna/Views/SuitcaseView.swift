//
//  SuitcaseView.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI



struct SuitcaseView: View {
    
    private let nomeCenario = "cenario2"
    @Environment(\.dismiss) private var dispensar
    @State private var mostrarAjustes = false
    
    var body: some View {
        ZStack {
            Image(nomeCenario)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            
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
        .overlay(alignment: .top) {
            InstructionPaper(instrucao: "Select and drag the items into the suitcase")
                .padding(.top, 60)
        }
    }
}
