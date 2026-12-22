import SwiftUI
import PhotosUI
import Vision
import UIKit

struct ScanContractView: View {
    @EnvironmentObject private var store: AppStore

    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var isScanning: Bool = false
    @State private var parsedResult: ParsedOCRContract? = nil
    @State private var errorMessage: String? = nil
    @State private var showCameraSheet: Bool = false

    private var lang: AppLanguage { store.language }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    privacyBannerCard
                    pickerActionsCard

                    if isScanning {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text(lang == .nepali ? "डिभाइसमै OCR स्क्यान हुँदैछ..." : "Running on-device OCR...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .appCard()
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(AppTheme.danger)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .appCard()
                    }

                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 220)
                            .cornerRadius(12)
                            .appCard()
                    }

                    if let parsed = parsedResult {
                        parsedResultsCard(parsed)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.pageBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "करार स्क्यान" : "Scan Contract")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    LanguageToggleButton()
                }
            }
            .onChange(of: selectedItem) { newItem in
                guard let newItem else { return }
                loadPhotoAndScan(item: newItem)
            }
            .sheet(isPresented: $showCameraSheet) {
                CameraPickerView { image in
                    selectedImage = image
                    runVisionOCR(on: image)
                }
            }
        }
    }

    private var privacyBannerCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.title2)
                .foregroundColor(AppTheme.emerald)
            VStack(alignment: .leading, spacing: 4) {
                Text(lang == .nepali ? "१००% डिभाइसमै OCR • शून्य अपलोड" : "100% On-Device OCR • Zero Upload")
                    .font(.headline)
                    .foregroundColor(AppTheme.navy)
                Text(lang == .nepali
                     ? "Apple Vision ले तपाईंको फोनमै करारको फोटो पढ्छ। कुनै पनि फोटो वा पाठ इन्टरनेटमा पठाइँदैन।"
                     : "Apple Vision reads your contract photo directly on your iPhone/iPad. Your documents never leave your device.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer(minLength: 0)
        }
        .appCard()
    }

    private var pickerActionsCard: some View {
        VStack(spacing: 12) {
            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label(
                    lang == .nepali ? "फोटो लाइब्रेरीबाट करार छान्नुहोस्" : "Choose Contract Photo",
                    systemImage: "photo.on.rectangle.angled"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppTheme.emerald)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .accessibilityIdentifier("choose_photo_button")

            HStack(spacing: 10) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button {
                        showCameraSheet = true
                    } label: {
                        Label(
                            lang == .nepali ? "क्यामेराबाट खिच्नुहोस्" : "Take Photo",
                            systemImage: "camera.fill"
                        )
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(AppTheme.navy)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }

                Button {
                    runSampleOCRDemo()
                } label: {
                    Label(
                        lang == .nepali ? "नमुना करार परीक्षण" : "Try Sample Contract",
                        systemImage: "doc.text.magnifyingglass"
                    )
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(AppTheme.navy.opacity(0.08))
                    .foregroundColor(AppTheme.navy)
                    .cornerRadius(12)
                }
                .accessibilityIdentifier("sample_ocr_button")
            }
        }
        .appCard()
    }

    private func parsedResultsCard(_ parsed: ParsedOCRContract) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(
                    lang == .nepali ? "निकालिएको विवरण" : "Extracted Contract Details",
                    systemImage: "text.viewfinder"
                )
                .font(.headline)
                .foregroundColor(AppTheme.navy)
                Spacer()
            }

            VStack(spacing: 8) {
                if let salary = parsed.detectedSalary {
                    detailRow(
                        label: lang == .nepali ? "पहिचान भएको तलब" : "Detected Salary",
                        value: "\(Int(salary).formatted()) \(parsed.detectedCurrency?.rawValue ?? "")"
                    )
                }
                if let hours = parsed.detectedWeeklyHours {
                    detailRow(
                        label: lang == .nepali ? "साप्ताहिक कार्यसमय" : "Detected Weekly Hours",
                        value: "\(hours) hrs/week"
                    )
                }
                if let fee = parsed.detectedRecruitmentFeeNPR {
                    detailRow(
                        label: lang == .nepali ? "भर्ना/भिसा शुल्क" : "Detected Fee",
                        value: "NPR \(Int(fee).formatted())"
                    )
                }
                detailRow(
                    label: lang == .nepali ? "पासपोर्ट राख्ने शर्त" : "Passport Retention Clause",
                    value: parsed.detectedPassportRetention
                        ? (lang == .nepali ? "भेटियो (खतरा!)" : "Detected (Red Flag!)")
                        : (lang == .nepali ? "भेटिएन" : "Not detected")
                )
            }

            if !parsed.matchedFlags.isEmpty {
                Divider()
                Text(lang == .nepali ? "भेटिएका खतरा शब्दहरू" : "Detected Red-Flag Keywords")
                    .font(.subheadline.bold())
                    .foregroundColor(AppTheme.danger)
                ForEach(Array(parsed.matchedFlags.enumerated()), id: \.offset) { _, flag in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(AppTheme.danger)
                            .font(.caption)
                            .padding(.top, 2)
                        Text(flag.text(lang))
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                }
            }

            Button {
                store.applyParsedOCR(parsed)
            } label: {
                Label(
                    lang == .nepali ? "करार जाँच क्याल्कुलेटरमा लागू गर्नुहोस्" : "Apply to Contract Check",
                    systemImage: "arrow.right.circle.fill"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(AppTheme.navy)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("apply_ocr_button")

            DisclosureGroup(lang == .nepali ? "स्क्यान गरिएको पूरा पाठ हेर्नुहोस्" : "View Raw Extracted Text") {
                Text(parsed.rawText)
                    .font(.caption.monospaced())
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 6)
            }
            .font(.caption.bold())
            .tint(AppTheme.emerald)
        }
        .appCard()
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.bold())
                .foregroundColor(AppTheme.navy)
        }
    }

    private func loadPhotoAndScan(item: PhotosPickerItem) {
        isScanning = true
        errorMessage = nil
        Task {
            do {
                if let data = try await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        self.selectedImage = image
                    }
                    runVisionOCR(on: image)
                } else {
                    await MainActor.run {
                        self.isScanning = false
                        self.errorMessage = lang == .nepali ? "फोटो लोड गर्न सकिएन।" : "Could not load selected image."
                    }
                }
            } catch {
                await MainActor.run {
                    self.isScanning = false
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func runVisionOCR(on image: UIImage) {
        guard let cgImage = image.cgImage else {
            isScanning = false
            errorMessage = lang == .nepali ? "अमान्य फोटो ढाँचा।" : "Unsupported image format."
            return
        }
        isScanning = true
        errorMessage = nil

        DispatchQueue.global(qos: .userInitiated).async {
            let request = VNRecognizeTextRequest { req, err in
                if let err {
                    DispatchQueue.main.async {
                        self.isScanning = false
                        self.errorMessage = err.localizedDescription
                    }
                    return
                }
                let observations = (req.results as? [VNRecognizedTextObservation]) ?? []
                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                let fullText = lines.joined(separator: "\n")

                DispatchQueue.main.async {
                    self.isScanning = false
                    if fullText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        self.errorMessage = self.lang == .nepali
                            ? "फोटोमा स्पष्ट पाठ भेटिएन। उज्यालो र स्पष्ट फोटो छान्नुहोस्।"
                            : "No readable text found. Try a clearer, well-lit photo."
                    } else {
                        self.parsedResult = ContractAnalyzer.parseOCRText(fullText)
                    }
                }
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    self.isScanning = false
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func runSampleOCRDemo() {
        let sampleText = """
        EMPLOYMENT OFFER LETTER - DOHA, QATAR
        Position: Logistics & Warehouse Helper
        Basic Salary: QAR 950 per month
        Working Hours: 10 hours per day (60 hours/week)
        Overtime: No overtime paid separately; included in basic.
        Recruitment Fee: NPR 135,000 payable before departure.
        Clause 7: Employer will hold passport for safekeeping during contract.
        Food deduction: QAR 250 monthly.
        """
        selectedImage = nil
        errorMessage = nil
        parsedResult = ContractAnalyzer.parseOCRText(sampleText)
    }
}

struct CameraPickerView: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    let onImageCaptured: (UIImage) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPickerView
        init(parent: CameraPickerView) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImageCaptured(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
