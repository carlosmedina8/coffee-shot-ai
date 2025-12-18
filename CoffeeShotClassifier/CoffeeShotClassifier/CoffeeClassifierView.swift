//
//  CoffeeClassifierView.swift
//  CoffeeShotClassifier
//
//  Created by Carlos Medina on 10/12/25.
//

import SwiftUI
import PhotosUI

struct CoffeeClassifierView: View {

    @State private var showCamera = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?

    @State private var classificationResult: String = ""
    @State private var isLoading = false
    
    // Modelo CoreML con interfaz Vision (Opción A)
    let model = CoffeeClassifier()

    var body: some View {
        NavigationView {
            VStack(spacing: 25) {
                
                // Imagen o placeholder
                Group {
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 300)
                            .cornerRadius(16)
                            .shadow(radius: 5)
                            .padding(.horizontal)
                            .transition(.opacity)
                    } else {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.15))
                            .frame(height: 300)
                            .overlay(
                                Text("Selecciona o toma una foto")
                                    .foregroundColor(.gray)
                            )
                            .padding(.horizontal)
                    }
                }
                .animation(.easeInOut, value: selectedImage)
                
                // Botones
                HStack(spacing: 20) {
                    
                    // Botón de cámara
                    Button(action: {
                        showCamera = true
                    }) {
                        Label("Cámara", systemImage: "camera")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.opacity(0.85))
                            .foregroundColor(.white)
                            .cornerRadius(14)
                    }
                    
                    // Botón galería
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label("Galería", systemImage: "photo")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.85))
                            .foregroundColor(.white)
                            .cornerRadius(14)
                    }
                }
                .padding(.horizontal)

                // RESULTADO
                VStack {
                    if isLoading {
                        ProgressView("Analizando…")
                            .padding(.top)
                    } else {
                        Text(classificationResult)
                            .font(.title3)
                            .bold()
                            .padding(.top)
                            .opacity(classificationResult.isEmpty ? 0 : 1)
                            .animation(.easeInOut, value: classificationResult)
                    }
                }

                Spacer()
            }
            .navigationTitle("Coffee Classifier ☕️")
        }
        // Cámara sheet
        .sheet(isPresented: $showCamera) {
            ImagePicker(image: $selectedImage) { img in
                if let img {
                    selectedImage = img
                    classify(img)
                }
            }
        }
        .onChange(of: selectedItem) { _ in
            Task {
                if let data = try? await selectedItem?.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    selectedImage = img
                    classify(img)
                }
            }
        }
    }

    // MARK: - Clasificación usando Vision wrapper
    func classify(_ image: UIImage) {
        DispatchQueue.main.async {
            isLoading = true
            classificationResult = "Clasificando..."
        }

        model.classify(image: image) { label, confidence in
            let threshold: Float = 0.65    // Ajustable

            let detected: String
            if label.lowercased() == "unknown" || confidence < threshold {
                detected = "No es un Coffee Shot ❌"
            } else {
                detected = "\(label) — \(Int(confidence * 100))%"
            }

            DispatchQueue.main.async {
                withAnimation {
                    self.classificationResult = detected
                    self.isLoading = false
                }
            }
        }
    }
}
