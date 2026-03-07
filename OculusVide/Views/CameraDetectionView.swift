//
//  CameraDetectionView.swift
//  OculusVide
//
//  Created by Софья Тащян on 23.02.2026.
//

import SwiftUI

struct CameraDetectionView: View {
    
    @StateObject private var viewModel = CameraViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            
            CameraPreviewView(viewModel: viewModel)
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Button {
                        viewModel.switchCamera()
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 50)
                
                Spacer()
                
                DetectionOverlayView(viewModel: viewModel)
            }
        }
        .alert("Очки не найдены",
               isPresented: $viewModel.showRoomScannedAlert) {
            
            Button("Фронтальная камера") {
                viewModel.switchCamera()
                viewModel.resetRoomScan()
            }
            
            Button("Другое помещение") {
                viewModel.resetRoomScan()
            }
            
            Button("Сканировать ещё раз", role: .cancel) {
                viewModel.resetRoomScan()
            }
            
        } message: {
            Text("Комната полностью просканирована. Очки не обнаружены.")
        }
    }
}
