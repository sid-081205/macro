import SwiftUI
import AVFoundation
import SwiftData

struct BarcodeScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let settings: UserSettings

    @State private var isScanning = true
    @State private var scannedProduct: FoodProduct?
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var servingSize: String = "100"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let product = scannedProduct {
                ProductDetailView(
                    product: product,
                    settings: settings,
                    servingSize: $servingSize,
                    onSave: { saveProduct(product) },
                    onRescan: { rescan() }
                )
            } else {
                VStack {
                    if isScanning {
                        CameraPreviewView(onBarcodeDetected: handleBarcode)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .cornerRadius(20)
                            .padding(24)
                    }

                    VStack(spacing: 16) {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(1.2)

                            Text("looking up product...")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.gray)
                        } else if let error = errorMessage {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 32))
                                .foregroundColor(.red)

                            Text(error)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)

                            Button("try again") {
                                rescan()
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color(white: 0.15))
                            .cornerRadius(8)
                        } else {
                            Text("scan product barcode")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white)

                            Text("align barcode within frame")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(height: 120)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("scan barcode")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    private func handleBarcode(_ barcode: String) {
        guard !isLoading else { return }

        isScanning = false
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let product = try await OpenFoodFactsService.fetchProduct(barcode: barcode)
                await MainActor.run {
                    scannedProduct = product
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }

    private func saveProduct(_ product: FoodProduct) {
        guard let servingSizeValue = Double(servingSize), servingSizeValue > 0 else { return }

        let multiplier = servingSizeValue / 100.0

        let calories = product.nutriments.caloriesPer100g * multiplier
        let protein = product.nutriments.proteinPer100g * multiplier
        let carbs = product.nutriments.carbsPer100g * multiplier
        let fat = product.nutriments.fatPer100g * multiplier

        let foodEntry = FoodEntry(
            name: product.displayName,
            calories: calories,
            carbs: carbs,
            fat: fat,
            protein: protein
        )

        modelContext.insert(foodEntry)
        updateDailyLog(calories: calories, protein: protein, carbs: carbs, fat: fat)
        try? modelContext.save()
        dismiss()
    }

    private func rescan() {
        isScanning = true
        scannedProduct = nil
        errorMessage = nil
        isLoading = false
    }

    private func updateDailyLog(calories: Double, protein: Double, carbs: Double, fat: Double) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let descriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { log in
                log.date == today
            }
        )

        if let existingLog = try? modelContext.fetch(descriptor).first {
            existingLog.totalCalories += calories
            existingLog.totalCarbs += carbs
            existingLog.totalFat += fat
            existingLog.totalProtein += protein

            existingLog.targetMet = existingLog.totalCalories >= settings.targetCalories &&
                                     existingLog.totalProtein >= settings.targetProtein
        } else {
            let newLog = DailyLog(
                date: today,
                totalCalories: calories,
                totalCarbs: carbs,
                totalFat: fat,
                totalProtein: protein,
                targetMet: calories >= settings.targetCalories &&
                          protein >= settings.targetProtein
            )
            modelContext.insert(newLog)
        }
    }
}

struct ProductDetailView: View {
    let product: FoodProduct
    let settings: UserSettings
    @Binding var servingSize: String
    let onSave: () -> Void
    let onRescan: () -> Void

    var hasNutritionData: Bool {
        product.nutriments.caloriesPer100g > 0 ||
        product.nutriments.proteinPer100g > 0 ||
        product.nutriments.carbsPer100g > 0 ||
        product.nutriments.fatPer100g > 0
    }

    var calculatedNutrition: (calories: Double, protein: Double, carbs: Double, fat: Double) {
        guard let size = Double(servingSize), size > 0 else {
            return (0, 0, 0, 0)
        }
        let multiplier = size / 100.0
        return (
            product.nutriments.caloriesPer100g * multiplier,
            product.nutriments.proteinPer100g * multiplier,
            product.nutriments.carbsPer100g * multiplier,
            product.nutriments.fatPer100g * multiplier
        )
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                }

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.green)

                        Text("product found")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)

                        Text(product.displayName.lowercased())
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)

                    // Warning if no nutrition data
                    if !hasNutritionData {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.orange)

                            Text("missing nutrition data")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)

                            Text("this product doesn't have complete nutrition information in the database")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .padding(20)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(16)
                    }

                    // Serving Size Input
                    VStack(alignment: .leading, spacing: 12) {
                        Text("how much did you eat?")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        HStack {
                            TextField("100", text: $servingSize)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)

                            Text("grams")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        .padding(16)
                        .background(Color(white: 0.15))
                        .cornerRadius(12)
                    }

                    VStack(alignment: .leading, spacing: 20) {
                        Text("nutrition (per 100g)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)

                        VStack(spacing: 12) {
                            NutritionRow(title: "calories", value: Int(product.nutriments.caloriesPer100g), unit: "kcal")
                            NutritionRow(title: "protein", value: Int(product.nutriments.proteinPer100g), unit: "g")
                            NutritionRow(title: "carbs", value: Int(product.nutriments.carbsPer100g), unit: "g")
                            NutritionRow(title: "fat", value: Int(product.nutriments.fatPer100g), unit: "g")
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(white: 0.08))
                    .cornerRadius(16)

                    if Double(servingSize) ?? 0 > 0 {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("you'll be logging")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)

                            VStack(spacing: 12) {
                                NutritionRow(title: "calories", value: Int(calculatedNutrition.calories), unit: "kcal")
                                NutritionRow(title: "protein", value: Int(calculatedNutrition.protein), unit: "g")
                                NutritionRow(title: "carbs", value: Int(calculatedNutrition.carbs), unit: "g")
                                NutritionRow(title: "fat", value: Int(calculatedNutrition.fat), unit: "g")
                            }
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(16)
                    }

                    VStack(spacing: 12) {
                        Button(action: onSave) {
                            Text("add to diary")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.white)
                                .cornerRadius(16)
                        }
                        .disabled(Double(servingSize) ?? 0 <= 0)
                        .opacity(Double(servingSize) ?? 0 > 0 ? 1.0 : 0.5)

                        Button(action: onRescan) {
                            Text("scan different product")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color(white: 0.15))
                                .cornerRadius(16)
                        }
                    }
                }
                .padding(24)
            }
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct NutritionRow: View {
    let title: String
    let value: Int
    let unit: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)

            Spacer()

            Text("\(value) \(unit)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

// Camera Preview using AVFoundation
struct CameraPreviewView: UIViewRepresentable {
    let onBarcodeDetected: (String) -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        let captureSession = AVCaptureSession()
        context.coordinator.captureSession = captureSession

        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            return view
        }

        guard let videoInput = try? AVCaptureDeviceInput(device: videoCaptureDevice) else {
            return view
        }

        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        }

        let metadataOutput = AVCaptureMetadataOutput()

        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)

            metadataOutput.setMetadataObjectsDelegate(context.coordinator, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.ean8, .ean13, .upce, .code128]
        }

        let previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)

        context.coordinator.previewLayer = previewLayer

        DispatchQueue.global(qos: .userInitiated).async {
            captureSession.startRunning()
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = context.coordinator.previewLayer {
            DispatchQueue.main.async {
                previewLayer.frame = uiView.bounds
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onBarcodeDetected: onBarcodeDetected)
    }

    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        let onBarcodeDetected: (String) -> Void
        var captureSession: AVCaptureSession?
        var previewLayer: AVCaptureVideoPreviewLayer?
        var hasDetected = false

        init(onBarcodeDetected: @escaping (String) -> Void) {
            self.onBarcodeDetected = onBarcodeDetected
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            guard !hasDetected else { return }

            if let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
               let barcode = metadataObject.stringValue {
                hasDetected = true
                captureSession?.stopRunning()
                onBarcodeDetected(barcode)
            }
        }
    }
}
