import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = FamilyTreeViewModel()
    @State private var selectedMember: FamilyMember?
    @State private var focusedMember: FamilyMember?
    @State private var editor: EditorContext?
    @State private var showingPeople = false
    @State private var showingAbout = false
    @State private var query = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct EditorContext: Identifiable {
        let id = UUID()
        var relative: FamilyMember?
        var relation: RelationType?
        var title: String { relation?.title ?? String(localized: "Start my tree") }
    }

    private var filteredMembers: [FamilyMember] {
        viewModel.members.filter { query.isEmpty || $0.name.localizedStandardContains(query) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        Group {
            if viewModel.showingOnboarding {
                OnboardingView(onStart: { editor = EditorContext() }, onSkip: viewModel.completeOnboarding)
            } else {
                ZStack {
                    if viewModel.members.isEmpty { emptyState }
                    else {
                        TreeCanvasView(viewModel: viewModel, selectedID: focusedMember?.id) { person in
                            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { focusedMember = person }
                        }
                    }
                }
                .overlay(alignment: .top) { floatingTools }
                .overlay(alignment: .bottom) {
                    if let person = focusedMember, let current = viewModel.members.first(where: { $0.id == person.id }) {
                        branchActions(for: current).padding(16)
                    }
                }
                .background(AncestraStyle.background)
            }
        }
        .foregroundStyle(AncestraStyle.ink)
        .sheet(item: $editor) { context in
            MemberEditorSheet(title: context.title) { draft, photo in
                let saved = viewModel.saveDraft(draft, photo: photo, relatedTo: context.relative, relation: context.relation)
                if saved {
                    viewModel.completeOnboarding()
                    focusedMember = nil
                }
                return saved
            }
        }
        .sheet(item: $selectedMember, onDismiss: {
            if let (id, relation) = viewModel.pendingRelation,
               let relative = viewModel.members.first(where: { $0.id == id }) {
                viewModel.pendingRelation = nil
                editor = EditorContext(relative: relative, relation: relation)
            }
            if let person = focusedMember, !viewModel.members.contains(where: { $0.id == person.id }) { focusedMember = nil }
        }) { member in
            MemberDetailModalView(member: member, viewModel: viewModel)
        }
        .sheet(isPresented: $showingAbout) { AboutView() }
        .sheet(isPresented: $showingPeople) { peopleSheet }
    }

    private var floatingTools: some View {
        HStack(spacing: 12) {
            Label("Ancestra", systemImage: "leaf")
                .labelStyle(dynamicTypeSize.isAccessibilitySize ? BrandLabelStyle.icon : BrandLabelStyle.full)
                .font(AncestraStyle.title(.title2))
                .padding(.horizontal, 16).padding(.vertical, 12)
                .background(.regularMaterial, in: Capsule())
            Spacer(minLength: 0)
            Button { showingPeople = true } label: {
                Image(systemName: "magnifyingglass").font(.body.weight(.medium)).frame(width: 48, height: 48)
            }
            .accessibilityLabel("Find a person")
            .background(.regularMaterial, in: Circle())
            Button { showingAbout = true } label: {
                Image(systemName: "ellipsis").font(.body.weight(.medium)).frame(width: 48, height: 48)
            }
            .accessibilityLabel("About Ancestra and privacy")
            .background(.regularMaterial, in: Circle())
        }.padding(.horizontal, 20).padding(.top, 12)
    }

    private func branchActions(for person: FamilyMember) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(person.name).font(AncestraStyle.title(.headline)).lineLimit(2)
                    Button("Read their story") { selectedMember = person }.font(.subheadline)
                }
                Spacer(minLength: 8)
                Button { focusedMember = nil } label: {
                    Image(systemName: "xmark").font(.caption.weight(.semibold)).frame(width: 44, height: 44)
                }.accessibilityLabel("Close person actions")
            }
            HStack(alignment: .top, spacing: 12) {
                relationAction(.parent, title: "Parents", person: person)
                relationAction(.sibling, title: "Siblings", person: person)
                relationAction(.child, title: "Children", person: person)
            }
        }
        .padding(20).frame(maxWidth: 480)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(AncestraStyle.line.opacity(0.4)))
        .transition(.opacity)
    }

    private func relationAction(_ relation: RelationType, title: LocalizedStringKey, person: FamilyMember) -> some View {
        Button { editor = EditorContext(relative: person, relation: relation) } label: {
            VStack(spacing: 8) {
                Image(systemName: relation.symbol).font(.title3)
                Text(title).font(.subheadline.weight(.medium)).multilineTextAlignment(.center)
                Image(systemName: "plus").font(.caption.weight(.semibold))
            }.frame(maxWidth: .infinity, minHeight: 76)
                .padding(.vertical, 12)
                .background(AncestraStyle.softAccent, in: RoundedRectangle(cornerRadius: 18))
        }.accessibilityLabel(relation.title)
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 24) {
                FamilyIllustration()
                Text("Every tree starts with a name.")
                    .font(AncestraStyle.title(.title)).multilineTextAlignment(.center)
                Button { editor = EditorContext() } label: {
                    Label("Add the first person", systemImage: "plus")
                }.buttonStyle(PrimaryButtonStyle())
            }.frame(maxWidth: 400).padding(24).padding(.top, 100).frame(maxWidth: .infinity)
        }.background(AncestraStyle.background)
    }

    private var peopleSheet: some View {
        NavigationStack {
            List {
                if filteredMembers.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    ForEach(filteredMembers) { member in
                        Button {
                            focusedMember = member
                            showingPeople = false
                        } label: {
                            HStack(spacing: 16) {
                                MemberAvatar(name: member.name, filename: member.photoFilename, size: 52)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(member.name).font(.headline).foregroundStyle(AncestraStyle.ink)
                                    Text(member.lifespan).font(.subheadline).foregroundStyle(AncestraStyle.secondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.left").font(.caption).foregroundStyle(AncestraStyle.secondary)
                            }.padding(.vertical, 8).contentShape(Rectangle())
                        }.listRowBackground(AncestraStyle.surface)
                    }
                }
            }
            .navigationTitle("Find a person").navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Find a person")
            .scrollContentBackground(.hidden).background(AncestraStyle.background)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showingPeople = false } } }
        }.tint(AncestraStyle.accent)
    }
}

private enum BrandLabelStyle: LabelStyle {
    case icon, full
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon
            if self == .full { configuration.title }
        }.accessibilityLabel("Ancestra")
    }
}
private struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showingLicense = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Ancestra", systemImage: "leaf").font(AncestraStyle.title(.title))
                    Text("A place to keep your family connected, across generations.")
                }
                Section("Privacy") {
                    Label("Stored on your device", systemImage: "lock")
                    Text("Names, dates, stories and chosen photos are saved locally. Ancestra has no account, advertising or tracking, and does not send your family information to a server.")
                    Text("Your device backup may include this information, depending on your Apple settings. Removing the app also removes its local data.")
                    Link(destination: URL(string: "https://juansev.dev/ancestra/privacy")!) {
                        Label("Read privacy policy", systemImage: "hand.raised")
                    }
                }
                Section("Support") {
                    Link(destination: URL(string: "https://juansev.dev/ancestra/support")!) {
                        Label("Get help with Ancestra", systemImage: "questionmark.circle")
                    }
                }
                Section("Explore your tree") {
                    Text("Tap a portrait to add a relative or open their story. Drag to explore, pinch to zoom, and use the search button to find a person.")
                }
                Section("Typography") {
                    Text("Fraunces by Undercase Type. SIL Open Font License 1.1.")
                    Button("Font license") { showingLicense = true }
                }
                Section { Text("Version 1.0").foregroundStyle(AncestraStyle.secondary) }
            }
            .scrollContentBackground(.hidden).background(AncestraStyle.background)
            .navigationTitle("About Ancestra").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .sheet(isPresented: $showingLicense) {
                NavigationStack {
                    ScrollView {
                        Text(fontLicense)
                            .font(.footnote).textSelection(.enabled).padding(24)
                    }
                    .navigationTitle("Font license").navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showingLicense = false } } }
                }
            }
        }.tint(AncestraStyle.accent)
    }

    private var fontLicense: String {
        guard let url = Bundle.main.url(forResource: "OFL", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return "SIL Open Font License 1.1" }
        return text
    }
}
