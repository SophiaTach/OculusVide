//
//  DetectionOverlayView.swift
//  OculusVide
//
//  Created by Софья Тащян on 23.02.2026.
//

import SwiftUI

struct DetectionOverlayView: View {
    @ObservedObject var viewModel: CameraViewModel
    
    var body: some View {
        ZStack {
            
            if viewModel.isGlassesDetected {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                
                Rectangle()
                    .stroke(Color.green, lineWidth: 4)
                    .frame(width: 250, height: 100)
                    .shadow(color: .green, radius: 20)
                    .scaleEffect(1.1)
                    .animation(.easeInOut(duration: 0.3), value: viewModel.isGlassesDetected)
            }
            
            VStack {
                Spacer()
                
                if viewModel.isGlassesDetected {
                    Label("Очки найдены! \(Int(viewModel.confidence * 100))%",
                          systemImage: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .padding()
                        .background(Color.black.opacity(0.8))
                        .cornerRadius(20)
                        .padding(.bottom, 50)
                } else {
                    HStack {
                        ProgressView()
                            .tint(.white)
                        Text("Сканирую помещение...")
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

