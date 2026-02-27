import SwiftUI

struct MemberDetailModalView: View {
    let member: FamilyMember
    let viewModel: FamilyTreeViewModel
    @Environment(\.dismiss) var dismiss
    @State private var memberPhoto: UIImage?
    
    @State private var isEditing = false
    @State private var editedName = ""
    @State private var editedBio = ""
    @State private var editedYearBorn = ""
    @State private var editedYearPassed = ""
    @State private var includeYearPassed = false
    @State private var showingImagePicker = false
    
    var body: some View {
        NavigationView {
            ZStack {
                VintageBackgroundView()
                
                ScrollView {
                    VStack(spacing: 25) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.75, green: 0.65, blue: 0.45),
                                            Color(red: 0.65, green: 0.55, blue: 0.40),
                                            Color(red: 0.70, green: 0.60, blue: 0.45)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 160, height: 160)
                                .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 5)
                            
                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.95, green: 0.92, blue: 0.85),
                                            Color(red: 0.92, green: 0.88, blue: 0.80)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 144, height: 144)
                            
                            Group {
                                if let photo = memberPhoto {
                                    Image(uiImage: photo)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 136, height: 136)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(red: 0.85, green: 0.80, blue: 0.70))
                                        .frame(width: 136, height: 136)
                                        .overlay(
                                            Image(systemName: "person.fill")
                                                .font(.system(size: 60))
                                                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3).opacity(0.4))
                                        )
                                }
                            }
                            
                            if isEditing {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.4))
                                    .frame(width: 136, height: 136)
                                    .overlay(
                                        VStack {
                                            Image(systemName: "camera.fill")
                                                .font(.system(size: 30))
                                            Text("Change")
                                                .font(.caption)
                                        }
                                        .foregroundColor(.white)
                                    )
                                    .onTapGesture {
                                        showingImagePicker = true
                                    }
                            }
                            
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.85, green: 0.75, blue: 0.55).opacity(0.6),
                                            Color.clear,
                                            Color(red: 0.55, green: 0.45, blue: 0.35).opacity(0.4)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                                .frame(width: 160, height: 160)
                        }
                        .padding(.top, 20)
                        
                        if isEditing {
                            VStack(spacing: 16) {
                                inputField(title: "Name", text: $editedName, placeholder: "Name")
                                inputField(title: "Year of Birth", text: $editedYearBorn, placeholder: "Year", keyboardType: .numberPad)
                                
                                Toggle(isOn: $includeYearPassed) {
                                    Text("Deceased?")
                                        .font(.system(.body, design: .serif, weight: .medium))
                                        .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                                }
                                .tint(Color(red: 0.6, green: 0.5, blue: 0.4))
                                
                                if includeYearPassed {
                                    inputField(title: "Year of Death", text: $editedYearPassed, placeholder: "Year", keyboardType: .numberPad)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("About")
                                        .font(.system(.caption, design: .serif, weight: .medium))
                                        .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                                    
                                    TextField("A brief description...", text: $editedBio, axis: .vertical)
                                        .font(.system(.body, design: .serif))
                                        .lineLimit(3...6)
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                                        )
                                }
                            }
                            .padding(.horizontal, 30)
                        } else {
                            Text(member.name)
                                .font(.system(.largeTitle, design: .serif, weight: .bold))
                                .foregroundColor(Color(red: 0.25, green: 0.2, blue: 0.15))
                                .multilineTextAlignment(.center)
                            
                            Divider()
                                .background(Color(red: 0.6, green: 0.5, blue: 0.4))
                                .padding(.horizontal, 40)
                            
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                                    .font(.system(size: 20))
                                Text(member.lifespan)
                                    .font(.system(.title3, design: .serif))
                                    .foregroundColor(Color(red: 0.35, green: 0.3, blue: 0.25))
                            }
                            .padding(.horizontal, 40)
                            
                            if !member.bio.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("About")
                                        .font(.system(.headline, design: .serif))
                                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                                    
                                    Text(member.bio)
                                        .font(.system(.body, design: .serif))
                                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                                        .lineSpacing(6)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(20)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                                )
                                .padding(.horizontal, 30)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if isEditing {
                        Button("Cancel") {
                            isEditing = false
                        }
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if isEditing {
                        Button("Save") {
                            var updatedMember = member
                            updatedMember.name = editedName
                            updatedMember.bio = editedBio
                            updatedMember.yearBorn = editedYearBorn
                            updatedMember.yearPassed = includeYearPassed && !editedYearPassed.isEmpty ? editedYearPassed : nil
                            
                            if let newPhoto = memberPhoto {
                                if let newFilename = DataManager.shared.savePhoto(newPhoto) {
                                    updatedMember.photoFilename = newFilename
                                }
                            }
                            
                            viewModel.updateMember(updatedMember)
                            isEditing = false
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    } else {
                        Menu {
                            Button("Edit") {
                                editedName = member.name
                                editedBio = member.bio
                                editedYearBorn = member.yearBorn
                                editedYearPassed = member.yearPassed ?? ""
                                includeYearPassed = member.yearPassed != nil
                                isEditing = true
                            }
                            
                            Button("Close") {
                                dismiss()
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(image: $memberPhoto)
        }
        .onAppear {
            if let photoFilename = member.photoFilename {
                memberPhoto = DataManager.shared.loadPhoto(photoFilename)
            }
        }
    }
    
    private func inputField(title: String, text: Binding<String>, placeholder: String,
                            keyboardType: UIKeyboardType = .default) -> some View
    {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.caption, design: .serif, weight: .medium))
                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
            
            TextField(placeholder, text: text)
                .font(.system(.body, design: .serif))
                .keyboardType(keyboardType)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                )
        }
    }
}