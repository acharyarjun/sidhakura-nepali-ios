import SwiftUI
import UIKit

struct FieldKitView: View {
    @EnvironmentObject var store: AcademyStore
    @State private var selectedSection: Int = 0
    @State private var editingDraft: StoryDraft?
    @State private var showingNewDraft = false
    @State private var copiedDraftID: UUID?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Field Kit Mode", selection: $selectedSection) {
                    Text(store.languageMode == .english ? "Pre-Publish Checklist" : "प्रकाशनपूर्व जाँच").tag(0)
                    Text(store.languageMode == .english ? "Story Notepad" : "समाचार नोटप्याड").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AcademyTheme.surface)
                .accessibilityIdentifier("fieldKitSegment")

                if selectedSection == 0 {
                    checklistView
                } else {
                    notepadView
                }
            }
            .background(AcademyTheme.surface.ignoresSafeArea())
            .navigationTitle(store.languageMode == .english ? "Field Kit" : "फिल्ड किट")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if selectedSection == 1 {
                        Button {
                            showingNewDraft = true
                        } label: {
                            Label("New Draft", systemImage: "square.and.pencil")
                        }
                        .accessibilityIdentifier("newDraftButton")
                    } else {
                        LanguagePickerPill()
                    }
                }
            }
            .sheet(isPresented: $showingNewDraft) {
                DraftEditorSheet(draft: nil) { newDraft in
                    store.upsertDraft(newDraft)
                }
            }
            .sheet(item: $editingDraft) { draft in
                DraftEditorSheet(draft: draft) { updated in
                    store.upsertDraft(updated)
                }
            }
        }
    }

    private var checklistView: some View {
        ScrollView {
            VStack(spacing: 16) {
                AcademyCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.inlineText(en: "Publish Readiness", ne: "प्रकाशन तयारी"))
                                    .font(.headline)
                                    .foregroundStyle(AcademyTheme.slateNavy)
                                Text("\(store.checkedChecklistCount) of \(store.totalChecklistItems) checks complete")
                                    .font(.caption)
                                    .foregroundStyle(AcademyTheme.slateMuted)
                            }
                            Spacer()
                            Text("\(Int(store.checklistProgress * 100))%")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(store.checklistProgress >= 1 ? AcademyTheme.success : AcademyTheme.crimson)
                        }

                        ProgressView(value: store.checklistProgress)
                            .tint(store.checklistProgress >= 1 ? AcademyTheme.success : AcademyTheme.crimson)
                            .scaleEffect(x: 1, y: 1.5, anchor: .center)

                        if store.checkedChecklistCount > 0 {
                            Button(role: .destructive) {
                                withAnimation {
                                    store.resetChecklist()
                                }
                            } label: {
                                Label(
                                    store.languageMode == .english ? "Reset Checklist" : "चेकलिस्ट रिसेट गर्नुहोस्",
                                    systemImage: "arrow.counterclockwise"
                                )
                                .font(.caption.weight(.semibold))
                            }
                        }
                    }
                }

                ForEach(store.checklistCategories) { category in
                    AcademyCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Label(
                                store.inlineText(en: category.titleEn, ne: category.titleNe),
                                systemImage: category.icon
                            )
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AcademyTheme.crimson)

                            ForEach(category.items) { item in
                                let isChecked = store.checkedChecklistIDs.contains(item.id)
                                Button {
                                    withAnimation(.easeInOut(duration: 0.15)) {
                                        store.toggleChecklistItem(item.id)
                                    }
                                } label: {
                                    HStack(alignment: .top, spacing: 12) {
                                        Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                                            .font(.title3)
                                            .foregroundStyle(isChecked ? AcademyTheme.success : AcademyTheme.slateMuted)
                                            .padding(.top, 1)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(store.text(en: item.titleEn, ne: item.titleNe))
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(isChecked ? AcademyTheme.slateMuted : AcademyTheme.slateNavy)
                                                .strikethrough(isChecked)
                                                .multilineTextAlignment(.leading)

                                            Text(store.languageMode == .english ? item.detailEn : item.detailNe)
                                                .font(.caption)
                                                .foregroundStyle(AcademyTheme.slateMuted)
                                                .multilineTextAlignment(.leading)
                                        }
                                        Spacer()
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)

                                if item.id != category.items.last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
        }
    }

    private var notepadView: some View {
        ScrollView {
            VStack(spacing: 14) {
                Button {
                    showingNewDraft = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text(store.inlineText(en: "New Story Draft", ne: "नयाँ समाचार ड्राफ्ट"))
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(AcademyTheme.crimson)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                if store.drafts.isEmpty {
                    AcademyCard {
                        VStack(spacing: 8) {
                            Image(systemName: "note.text")
                                .font(.largeTitle)
                                .foregroundStyle(AcademyTheme.slateMuted)
                            Text(store.inlineText(en: "No drafts yet", ne: "कुनै ड्राफ्ट छैन"))
                                .font(.headline)
                            Text("Tap 'New Story Draft' to capture 5W1H field notes offline.")
                                .font(.caption)
                                .foregroundStyle(AcademyTheme.slateMuted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    }
                } else {
                    ForEach(store.drafts) { draft in
                        AcademyCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(draft.headline.isEmpty ? "Untitled Draft" : draft.headline)
                                            .font(.headline)
                                            .foregroundStyle(AcademyTheme.slateNavy)
                                        if !draft.location.isEmpty {
                                            Label(draft.location, systemImage: "mappin.and.ellipse")
                                                .font(.caption.weight(.medium))
                                                .foregroundStyle(AcademyTheme.crimson)
                                        }
                                    }
                                    Spacer()
                                    Text(draft.updatedAt, style: .date)
                                        .font(.caption2)
                                        .foregroundStyle(AcademyTheme.slateMuted)
                                }

                                if !draft.fiveWOneH.isEmpty {
                                    Text(draft.fiveWOneH)
                                        .font(.caption)
                                        .foregroundStyle(AcademyTheme.slateDark)
                                        .padding(10)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(AcademyTheme.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }

                                if !draft.body.isEmpty {
                                    Text(draft.body)
                                        .font(.subheadline)
                                        .foregroundStyle(AcademyTheme.slateDark)
                                        .lineLimit(4)
                                }

                                HStack(spacing: 12) {
                                    Button {
                                        editingDraft = draft
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                            .font(.caption.weight(.semibold))
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(AcademyTheme.slateNavy)

                                    Button {
                                        let formatted = """
                                        HEADLINE: \(draft.headline)
                                        LOCATION: \(draft.location)
                                        5W1H: \(draft.fiveWOneH)
                                        SOURCES: \(draft.sources)

                                        \(draft.body)
                                        """
                                        UIPasteboard.general.string = formatted
                                        copiedDraftID = draft.id
                                    } label: {
                                        Label(copiedDraftID == draft.id ? "Copied" : "Copy", systemImage: copiedDraftID == draft.id ? "checkmark" : "doc.on.doc")
                                            .font(.caption.weight(.semibold))
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(AcademyTheme.crimson)

                                    Spacer()

                                    Button(role: .destructive) {
                                        withAnimation {
                                            store.deleteDraft(draft)
                                        }
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption.weight(.semibold))
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
        }
    }
}

struct DraftEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let existingDraft: StoryDraft?
    let onSave: (StoryDraft) -> Void

    @State private var headline: String
    @State private var location: String
    @State private var fiveWOneH: String
    @State private var sources: String
    @State private var bodyText: String

    init(draft: StoryDraft?, onSave: @escaping (StoryDraft) -> Void) {
        self.existingDraft = draft
        self.onSave = onSave
        _headline = State(initialValue: draft?.headline ?? "")
        _location = State(initialValue: draft?.location ?? "")
        _fiveWOneH = State(initialValue: draft?.fiveWOneH ?? "")
        _sources = State(initialValue: draft?.sources ?? "")
        _bodyText = State(initialValue: draft?.body ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Headline & Location / शीर्षक र स्थान") {
                    TextField("Working Headline / समाचार शीर्षक", text: $headline)
                    TextField("Ward, Municipality, District / स्थान", text: $location)
                }

                Section("5W1H Verification Notes") {
                    TextEditor(text: $fiveWOneH)
                        .frame(minHeight: 70)
                }

                Section("Verified Sources / स्रोत विवरण") {
                    TextEditor(text: $sources)
                        .frame(minHeight: 70)
                }

                Section("Story Draft / समाचार विवरण") {
                    TextEditor(text: $bodyText)
                        .frame(minHeight: 140)
                }
            }
            .navigationTitle(existingDraft == nil ? "New Story Draft" : "Edit Story Draft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let saved = StoryDraft(
                            id: existingDraft?.id ?? UUID(),
                            headline: headline.trimmingCharacters(in: .whitespacesAndNewlines),
                            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                            fiveWOneH: fiveWOneH.trimmingCharacters(in: .whitespacesAndNewlines),
                            sources: sources.trimmingCharacters(in: .whitespacesAndNewlines),
                            body: bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(saved)
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}
