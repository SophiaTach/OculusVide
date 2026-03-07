//
//  CameraViewModel.swift
//  OculusVide
//
//  Created by Софья Тащян on 23.02.2026.
//

import SwiftUI
import AVFoundation
import Vision
import Combine

final class CameraViewModel: ObservableObject {
    @Published var isGlassesDetected = false
    @Published var confidence: Float = 0.0
    @Published var showRoomScannedAlert = false

    private let cameraService = CameraService()
    private var model: VNCoreMLModel?
    private var scanTimer: Timer?
    
    private var detectionCounter = 0
    private let detectionThreshold = 6
    private var isScanning = true
    
    private var lastDetectionTime = Date()
    private let detectionInterval: TimeInterval = 0.25

    init() {
        self.model = Self.loadModel()
        setupCamera()
        startScanTimer()
    }
    
    deinit {
        cameraService.stopSession()
    }
    
    private static func loadModel() -> VNCoreMLModel? {
        guard let mlModel = try? OculusVide(configuration: MLModelConfiguration()).model,
              let visionModel = try? VNCoreMLModel(for: mlModel) else {
            print("❌ Ошибка загрузки модели")
            return nil
        }
        return visionModel
    }

    private func setupCamera() {
        cameraService.startSession { [weak self] pixelBuffer in
            self?.detect(pixelBuffer: pixelBuffer)
        }
    }

    private func detect(pixelBuffer: CVPixelBuffer) {
        guard let model = model, isScanning else { return }
        
        guard Date().timeIntervalSince(lastDetectionTime) > detectionInterval else { return }
        lastDetectionTime = Date()
        
        let request = VNCoreMLRequest(model: model) { [weak self] request, _ in
            guard let self,
                  let results = request.results as? [VNClassificationObservation],
                  let top = results.first else { return }
            
            let detected = top.identifier == "glasses" && top.confidence > 0.75
            
            DispatchQueue.main.async {
                
                if detected {
                    self.detectionCounter += 1
                } else {
                    self.detectionCounter = 0
                }
                
                if self.detectionCounter >= self.detectionThreshold {
                    self.isGlassesDetected = true
                    self.confidence = top.confidence
                    self.stopScanning()
                }
            }
        }
        
        try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:]).perform([request])
    }

    private func stopScanning() {
        isScanning = false
        scanTimer?.invalidate()
        scanTimer = nil
        cameraService.stopSession()
    }
    
    func resetRoomScan() {
        detectionCounter = 0
        isGlassesDetected = false
        confidence = 0
        showRoomScannedAlert = false
        isScanning = true
        
        cameraService.restartSession()
        startScanTimer()
    }
    
    private func startScanTimer() {
        scanTimer?.invalidate()
        
        scanTimer = Timer.scheduledTimer(withTimeInterval: 40, repeats: false) { [weak self] _ in
            guard let self else { return }
            
            if !self.isGlassesDetected {
                self.showRoomScannedAlert = true
            }
        }
        
        RunLoop.main.add(scanTimer!, forMode: .common)
    }

    func switchCamera() {
        cameraService.switchCamera()
    }
    
    func getCaptureSession() -> AVCaptureSession? {
        cameraService.captureSession
    }
}
