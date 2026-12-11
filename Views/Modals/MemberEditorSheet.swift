import SwiftUI
import PhotosUI

struct MemberEditorSheet: View {
    let title: String
    var member: FamilyMember?
    let onSave: (MemberDraft, UIImage?) -> Bool
    @Environment(\.dismiss) private var dismiss
    @State private var draft: MemberDraft
    @State private var photoItem: PhotosPickerItem?
    @State private var showingPhotoPicker = false
    @State private var photo: UIImage?
    @State private var error: String?
    @State private var loadingPhoto = false
    @State private var hasChanges = false
    @State private var confirmingDiscard = false

    init(title: String, member: FamilyMember? = nil, onSave: @escaping (MemberDraft, UIImage?) -> Bool) {
        self.title = title
        self.member = member
        self.onSave = onSave
        _draft = State(initialValue: MemberDraft(member: member))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        Button { showingPhotoPicker = true } label: { photoLabel }
                        .photosPicker(isPresented: $showingPhotoPicker, selection: $photoItem, matching: .images)
                        .disabled(loadingPhoto).buttonStyle(.plain).foregroundStyle(AncestraStyle.accent)
                        Spacer()
                    }
                }.listRowBackground(Color.clear)
                Section {
                    Text(title).font(AncestraStyle.title(.title2)).foregroundStyle(AncestraStyle.ink)
                        .accessibilityAddTraits(.isHeader)
                }.listRowBackground(Color.clear)
                Section {
                    LabeledContent("Name") {
                        TextField("Required", text: $draft.name)
                            .multilineTextAlignment(.trailing).accessibilityLabel("Name")
                            .textContentType(.name).textInputAutocapitalization(.words)
                    }
                    LabeledContent("Birth year") {
                        TextField("Unknown", text: $draft.yearBorn)
                            .multilineTextAlignment(.trailing).keyboardType(.numberPad).accessibilityLabel("Birth year")
                    }
                    Toggle("This person has passed away", isOn: $draft.isDeceased)
                    if draft.isDeceased {
                        LabeledContent("Year of death") {
                            TextField("Unknown", text: $draft.yearPassed)
                                .multilineTextAlignment(.trailing).keyboardType(.numberPad).accessibilityLabel("Year of death")
                        }
                    }
                } header: { Text("The person") } footer: {
                    Text("Only a name is needed. You can add dates and memories later.")
                }
                Section("Their story") {
                    TextField("A favorite memory, a place, a little of their story…", text: $draft.bio, axis: .vertical)
                        .lineLimit(5...10).accessibilityLabel("Their story")
                }
                if let error {
                    Section { Label(error, systemImage: "exclamationmark.circle").foregroundStyle(.red) }
                        .accessibilityIdentifier("editorError")
                }
                Section {
                    Button(action: save) { Text("Save person") }
                        .buttonStyle(PrimaryButtonStyle()).disabled(loadingPhoto)
                }.listRowBackground(Color.clear).listRowInsets(EdgeInsets())
            }
            .scrollContentBackground(.hidden).background(AncestraStyle.background)
            .navigationTitle(member == nil ? String(localized: "New person") : String(localized: "Edit person"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { if hasChanges { confirmingDiscard = true } else { dismiss() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).fontWeight(.semibold).disabled(loadingPhoto)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
                }
            }
            .confirmationDialog("Discard these changes?", isPresented: $confirmingDiscard, titleVisibility: .visible) {
                Button("Discard changes", role: .destructive) { dismiss() }
                Button("Keep editing", role: .cancel) { }
            }
            .interactiveDismissDisabled(hasChanges)
            .onChange(of: draft.name) { hasChanges = true }
            .onChange(of: draft.yearBorn) { hasChanges = true }
            .onChange(of: draft.yearPassed) { hasChanges = true }
            .onChange(of: draft.isDeceased) { hasChanges = true }
            .onChange(of: draft.bio) { hasChanges = true }
            .onChange(of: error) { _, message in
                if let message { UIAccessibility.post(notification: .announcement, argument: message) }
            }
            .task(id: photoItem) {
                guard let photoItem else { return }
                loadingPhoto = true
                defer { loadingPhoto = false }
                do {
                    guard let data = try await photoItem.loadTransferable(type: Data.self), let loaded = UIImage(data: data) else {
                        error = String(localized: "This photo could not be opened. Choose another photo.")
                        return
                    }
                    photo = loaded
                    hasChanges = true
                    error = nil
                } catch { self.error = String(localized: "This photo could not be opened. Choose another photo.") }
            }
        }.tint(AncestraStyle.accent)
    }

    private func save() {
        if let message = draft.validationError { error = message; return }
        if onSave(draft, photo) { dismiss() }
        else { error = String(localized: "The photo could not be saved. Choose another photo and try again.") }
    }

    private var photoLabel: some View {
        VStack(spacing: 12) {
            MemberAvatar(name: draft.cleanName.isEmpty ? "?" : draft.cleanName,
                         filename: member?.photoFilename, image: photo, size: 96)
            Label(loadingPhoto ? "Loading photo…" : "Choose photo", systemImage: "photo")
                .font(.subheadline.weight(.semibold))
        }.padding(.vertical, 12)
    }
}
