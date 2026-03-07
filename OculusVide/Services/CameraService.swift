//
//  CameraService.swift
//  OculusVide
//
//  Created by Софья Тащян on 23.02.2026.
//

import AVFoundation

class CameraService: NSObject {
    
    private(set) var captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let queue = DispatchQueue(label: "camera.queue")
    private var currentCameraPosition: AVCaptureDevice.Position = .back
    
    var onFrame: ((CVPixelBuffer) -> Void)?
    
    override init() {
        super.init()
        setupCamera(position: .back)
    }
    
    private func setupCamera(position: AVCaptureDevice.Position) {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .hd1280x720
        
        captureSession.inputs.forEach { captureSession.removeInput($0) }
        captureSession.outputs.forEach { captureSession.removeOutput($0) }
        
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                   for: .video,
                                                   position: position),
              let input = try? AVCaptureDeviceInput(device: camera),
              captureSession.canAddInput(input) else { return }
        
        captureSession.addInput(input)
        
        if captureSession.canAddOutput(videoOutput) {
            videoOutput.setSampleBufferDelegate(self, queue: queue)
            videoOutput.alwaysDiscardsLateVideoFrames = true
            captureSession.addOutput(videoOutput)
        }
        
        captureSession.commitConfiguration()
    }
    
    func startSession(onFrame: @escaping (CVPixelBuffer) -> Void) {
        self.onFrame = onFrame
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession.startRunning()
        }
    }
    
    func stopSession() {
        queue.async { [weak self] in
            guard let self else { return }
            self.videoOutput.setSampleBufferDelegate(nil, queue: nil)
            self.captureSession.stopRunning()
        }
    }
    
    func restartSession() {
        setupCamera(position: currentCameraPosition)
        startSession(onFrame: onFrame ?? { _ in })
    }
    
    func switchCamera() {
        currentCameraPosition = currentCameraPosition == .back ? .front : .back
        restartSession()
    }
}

extension CameraService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        onFrame?(pixelBuffer)
    }
}
