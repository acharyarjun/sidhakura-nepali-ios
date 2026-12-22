import SwiftUI
import PhotosUI
import UIKit

struct FieldLogView: View {
    @EnvironmentObject var store: AppStore
    @State private var showEditor = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(store.t("📔 मेरो बारी डायरी", "📔 My Field Log")).font(.title2).bold()
                    Text(store.t("फोटो र टिपोट तपाईंको फोनमै सुरक्षित रहन्छ — कतै अपलोड हुँदैन।", "Photos and notes stay on your phone only — nothing is uploaded."))
                        .font(.caption).foregroundColor(.secondary)
                    if store.log.isEmpty {
                        Text(store.t("अहिले कुनै टिपोट छैन। ＋ थिचेर बारीको फोटो, बाली र उपचार टिप्नुहोस्।", "No entries yet. Tap ＋ to record a field photo, crop and treatment."))
                            .padding().frame(maxWidth: .infinity, alignment: .leading)
                            .background(CDTheme.cardBg).clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    ForEach(store.log.sorted { $0.date > $1.date }) { e in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(store.cropEmoji(e.cropId) + " " + store.cropName(e.cropId)).fontWeight(.bold)
                                    Text(e.date.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Button(role: .destructive, action: { store.deleteEntry(e) }) { Image(systemName: "trash") }
                            }
                            if let img = store.photoImage(e.photoFile) {
                                Image(uiImage: img).resizable().scaledToFill()
                                    .frame(maxWidth: .infinity).frame(height: 180).clipped()
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            if let p = store.problem(e.problemId) {
                                NavigationLink(value: p) { Text("🔎 " + p.name(store.lang)).font(.subheadline) }
                            }
                            if !e.symptoms.isEmpty {
                                Text(e.symptoms.map { store.tagName($0) }.joined(separator: " • ")).font(.caption)
                            }
                            if !e.notes.isEmpty { Text(store.t("टिपोट: ", "Notes: ") + e.notes).font(.subheadline) }
                            if !e.treatment.isEmpty { Text(store.t("उपचार: ", "Treatment: ") + e.treatment).font(.subheadline) }
                        }
                        .padding(12)
                        .background(CDTheme.cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(12)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.t("डायरी", "Field Log"))
            .navigationDestination(for: Problem.self) { p in ProblemDetailView(problem: p) }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showEditor = true }) { Image(systemName: "plus") }
                        .accessibilityIdentifier("log_add")
                }
            }
            .sheet(isPresented: $showEditor) { LogEditorView(cropId: "paddy", problemId: nil, symptoms: []) }
        }
    }
}

struct LogEditorView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State var cropId: String
    let problemId: String?
    let symptoms: [String]

    @State private var notes = ""
    @State private var treatment = ""
    @State private var image: UIImage? = nil
    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var showCamera = false
    @State private var message: String? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section(store.t("बाली", "Crop")) {
                    ChipFlow(items: store.crops.filter { $0.id != "general" }.map { ChipItem(id: $0.id, label: ($0.emoji ?? "") + " " + $0.name(store.lang)) },
                             selected: [cropId]) { cropId = $0 }
                    if let p = store.problem(problemId) { Text("🔎 " + p.name(store.lang)).font(.caption) }
                }
                Section(store.t("फोटो (फोनमै मात्र)", "Photo (stored on device only)")) {
                    HStack {
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Label(store.t("फोटो छान्नुहोस्", "Pick photo"), systemImage: "photo")
                        }
                        .buttonStyle(.borderless)
                        Spacer()
                        Button(action: {
                            if UIImagePickerController.isSourceTypeAvailable(.camera) { showCamera = true }
                            else { message = store.t("क्यामेरा उपलब्ध छैन — फोटो छान्नुहोस्।", "Camera unavailable — please pick a photo.") }
                        }) { Label(store.t("क्यामेरा", "Camera"), systemImage: "camera") }
                        .buttonStyle(.borderless)
                    }
                    if let img = image {
                        Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: 200)
                    }
                    if let m = message { Text(m).font(.caption).foregroundColor(CDTheme.red) }
                }
                Section(store.t("टिपोट", "Notes")) {
                    TextField(store.t("लक्षण / टिपोट", "Symptoms / notes"), text: $notes, axis: .vertical)
                    TextField(store.t("गरिएको उपचार", "Treatment applied"), text: $treatment, axis: .vertical)
                }
            }
            .navigationTitle(store.t("नयाँ बारी टिपोट", "New Field Log Entry"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(store.t("रद्द", "Cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("सुरक्षित", "Save")) {
                        var photo: String? = nil
                        if let img = image { photo = store.savePhoto(img) }
                        store.log.append(FieldLogEntry(cropId: cropId, problemId: problemId, symptoms: symptoms,
                                                       notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                                                       treatment: treatment.trimmingCharacters(in: .whitespacesAndNewlines),
                                                       photoFile: photo))
                        dismiss()
                    }
                }
            }
            .onChange(of: pickerItem) { newItem in
                guard let item = newItem else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data) {
                        await MainActor.run { image = img }
                    } else {
                        await MainActor.run { message = store.t("फोटो लोड गर्न सकिएन।", "Could not load photo.") }
                    }
                }
            }
            .sheet(isPresented: $showCamera) { CameraPicker(image: $image) }
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = .camera
        p.delegate = context.coordinator
        return p
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.image = img }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}
