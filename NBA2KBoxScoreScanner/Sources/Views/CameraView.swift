import SwiftUI
import AVFoundation

struct CameraView: View {
    @StateObject private var cameraService = CameraService()
    @StateObject private var ocrService = BoxScoreOCRService()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showingImagePicker = false
    @State private var showingManualEntry = false
    @State private var detectedGame: Game?

    var body: some View {
        NavigationStack {
            ZStack {
                if cameraService.isAuthorized {
                    CameraPreviewView(session: cameraService.session)
                        .ignoresSafeArea()

                    VStack {
                        Spacer()

                        if ocrService.isProcessing {
                            ProgressView("Scanning box score...")
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(10)
                        }

                        HStack(spacing: 30) {
                            Button(action: {
                                showingImagePicker = true
                            }) {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.title)
                                    .padding()
                                    .background(.ultraThinMaterial)
                                    .clipShape(Circle())
                            }

                            Button(action: {
                                cameraService.capturePhoto()
                            }) {
                                Circle()
                                    .strokeBorder(.white, lineWidth: 3)
                                    .frame(width: 70, height: 70)
                                    .overlay(
                                        Circle()
                                            .fill(.white)
                                            .frame(width: 60, height: 60)
                                    )
                            }

                            Button(action: {
                                showingManualEntry = true
                            }) {
                                Image(systemName: "keyboard")
                                    .font(.title)
                                    .padding()
                                    .background(.ultraThinMaterial)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.bottom, 30)
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Camera access is required")
                            .font(.headline)
                        Text("Please enable camera access in Settings")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Button("Enter Stats Manually") {
                            showingManualEntry = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
            }
            .navigationTitle("Scan Box Score")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $cameraService.capturedImage)
            }
            .sheet(isPresented: $showingManualEntry) {
                ManualEntryView(game: detectedGame)
            }
            .onChange(of: cameraService.capturedImage) { _, newImage in
                if let image = newImage {
                    ocrService.recognizeText(from: image) { game in
                        if let game = game {
                            detectedGame = game
                            showingManualEntry = true
                        }
                    }
                }
            }
            .onAppear {
                cameraService.start()
            }
            .onDisappear {
                cameraService.stop()
            }
        }
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let layer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            layer.frame = uiView.bounds
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
