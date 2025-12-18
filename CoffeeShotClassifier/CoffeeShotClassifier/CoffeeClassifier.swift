import UIKit
import Vision
import CoreML

class CoffeeClassifier {
    private var vnModel: VNCoreMLModel

    init() {
        // 'CoffeeModel' es el nombre de la clase generada por Xcode para tu modelo.
        // Cámbialo por el nombre que veas en tu proyecto (ej: Best, best, CoffeeModel).
        let coreMLModel = try! best().model
        self.vnModel = try! VNCoreMLModel(for: coreMLModel)
    }

    // Clasifica una UIImage y devuelve (label, confidence) en el completion
    func classify(image: UIImage, completion: @escaping (String, Float) -> Void) {
        guard let ciImage = CIImage(image: image) else {
            print("Error: no se pudo crear CIImage")
            return
        }

        let request = VNCoreMLRequest(model: vnModel) { request, error in
            if let results = request.results as? [VNClassificationObservation],
               let top = results.first {
                DispatchQueue.main.async {
                    completion(top.identifier, top.confidence)
                }
                return
            }
            DispatchQueue.main.async {
                completion("unknown", 0)
            }
        }

        // Opciones: puedes setear imageCropAndScaleOption si quieres (centerCrop etc.)
        request.imageCropAndScaleOption = .centerCrop

        let handler = VNImageRequestHandler(ciImage: ciImage, orientation: .up)
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("VNImageRequestHandler error: \(error)")
                DispatchQueue.main.async { completion("error", 0) }
            }
        }
    }
}
