//
//  ContentView.swift
//  OculusVide
//
//  Created by Софья Тащян on 23.02.2026.
//

import SwiftUI

struct MainView: View {
    @State private var showCamera = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "eyeglasses")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("OculusVide")
                    .font(.largeTitle)
                    .bold()
                
                Text("Не можешь найти очки?")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Button(action: { showCamera = true }) {
                    Text("Отсканировать помещение")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(15)
                        .padding(.horizontal, 40)
                }
            }
            .padding()
            .fullScreenCover(isPresented: $showCamera) {
                CameraDetectionView()
            }
        }
    }
}

#Preview {
    MainView()
}
