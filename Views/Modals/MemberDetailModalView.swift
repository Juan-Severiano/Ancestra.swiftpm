import SwiftUI

struct MemberDetailModalView: View {
    let member: FamilyMember
    @ObservedObject var viewModel: FamilyTreeViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmingRemoval = false

    private var current: FamilyMember { viewModel.members.first { $0.id == member.id } ?? member }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    MemberAvatar(name: current.name, filename: current.photoFilename, size: 112)
                    VStack(spacing: 8) {
                        Text(current.name).font(AncestraStyle.title())
                            .multilineTextAlignment(.center).accessibilityAddTraits(.isHeader)
                        Text(current.lifespan).foregroundStyle(AncestraStyle.secondary)
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Their story", systemImage: "book.closed").font(.headline)
                        Text(current.bio.isEmpty ? String(localized: "A story waiting to be told. Add a memory, a place or something that makes this person special.") : current.bio)
                            .foregroundStyle(AncestraStyle.secondary).lineSpacing(5).textSelection(.enabled)
                        if current.bio.isEmpty { Button("Add a memory") { editing = true } }
                    }.padding(24).frame(maxWidth: .infinity, alignment: .leading)
                        .background(AncestraStyle.surface, in: RoundedRectangle(cornerRadius: 24))
                    relatives("Parents", members: viewModel.members.filter { current.parentIds.contains($0.id) })
                    relatives("Siblings", members: viewModel.getSiblings(of: current))
                    relatives("Children", members: viewModel.getChildren(of: current))
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Grow this branch").font(.headline)
                        ForEach(RelationType.allCases, id: \.self) { relation in
                            Button {
                                dismiss()
                                viewModel.pendingRelation = (current.id, relation)
                            } label: {
                                HStack {
                                    Label(relation.title, systemImage: relation.symbol)
                                    Spacer()
                                    Image(systemName: "plus").accessibilityHidden(true)
                                }.padding(16).frame(minHeight: 52)
                            }
                            .background(AncestraStyle.surface, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    Button("Remove person", role: .destructive) { confirmingRemoval = true }
                        .frame(minHeight: 44).padding(.top, 12)
                }
                .frame(maxWidth: 560).padding(24).frame(maxWidth: .infinity)
            }
            .background(AncestraStyle.background).foregroundStyle(AncestraStyle.ink)
            .navigationTitle("Family story").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } }
                ToolbarItem(placement: .primaryAction) { Button("Edit") { editing = true } }
            }
            .sheet(isPresented: $editing) {
                MemberEditorSheet(title: String(localized: "Edit person"), member: current) { draft, photo in
                    viewModel.saveDraft(draft, photo: photo, editing: current)
                }
            }
            .confirmationDialog("Remove this person?", isPresented: $confirmingRemoval, titleVisibility: .visible) {
                Button("Remove person", role: .destructive) {
                    viewModel.removeMember(current)
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This removes their details and connections from this device. Other people in the tree will be kept.")
            }
        }.tint(AncestraStyle.accent)
    }

    @ViewBuilder private func relatives(_ title: LocalizedStringKey, members: [FamilyMember]) -> some View {
        if !members.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(.headline)
                ForEach(members) { person in
                    HStack(spacing: 12) {
                        MemberAvatar(name: person.name, filename: person.photoFilename, size: 44)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(person.name).font(.headline)
                            Text(person.shortLifespan).font(.subheadline).foregroundStyle(AncestraStyle.secondary)
                        }
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
