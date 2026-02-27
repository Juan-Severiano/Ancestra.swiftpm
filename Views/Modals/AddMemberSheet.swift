import SwiftUI

struct AddMemberSheet: View {
    @Environment(\.dismiss) var dismiss
    let relationType: RelationType
    let onAdd: (String, String, String?, String, UIImage?) -> Void
    
    @State private var name = ""
    @State private var yearBorn = ""
    @State private var yearPassed = ""
    @State private var includeYearPassed = false
    @State private var bio = ""
    @State private var selectedPhoto: UIImage?
    @State private var showingImagePicker = false
    
    var title: String {
        switch relationType {
        case .parent: return "Add Parent"
        case .sibling: return "Add Sibling"
        case .child: return "Add Child"
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                VintageBackgroundView()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Text(title)
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                            .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                            .padding(.top, 20)
                        
                        Button(action: {
                            showingImagePicker = true
                        }) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.9, green: 0.85, blue: 0.75),
                                                Color(red: 0.85, green: 0.78, blue: 0.68)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                
                                if let photo = selectedPhoto {
                                    Image(uiImage: photo)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipShape(Circle())
                                } else {
                                    VStack(spacing: 8) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 30))
                                        Text("Add Photo")
                                            .font(.system(.caption, design: .serif))
                                    }
                                    .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3).opacity(0.6))
                                }
                                
                                Circle()
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.7, green: 0.6, blue: 0.5),
                                                Color(red: 0.6, green: 0.5, blue: 0.4)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 3
                                    )
                            }
                        }
                        .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
                        
                        VStack(spacing: 20) {
                            inputField(title: "Name *", text: $name, placeholder: "Enter the name")
                            
                            inputField(title: "Year of Birth *", text: $yearBorn,
                                       placeholder: "E.g.: 1950", keyboardType: .numberPad)
                            
                            Toggle(isOn: $includeYearPassed) {
                                Text("Deceased?")
                                    .font(.system(.body, design: .serif, weight: .medium))
                                    .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                            }
                            .tint(Color(red: 0.6, green: 0.5, blue: 0.4))
                            
                            if includeYearPassed {
                                inputField(title: "Year of Death", text: $yearPassed,
                                           placeholder: "E.g.: 2020", keyboardType: .numberPad)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("About (Optional)")
                                    .font(.system(.caption, design: .serif, weight: .medium))
                                    .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                                
                                TextField("A brief description...", text: $bio, axis: .vertical)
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
                        
                        Button(action: {
                            let passed = includeYearPassed && !yearPassed.isEmpty ? yearPassed : nil
                            onAdd(name, yearBorn, passed, bio, selectedPhoto)
                            dismiss()
                        }) {
                            Text("Add")
                                .font(.system(.body, design: .serif, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(name.isEmpty || yearBorn.isEmpty ?
                                            Color.gray : Color(red: 0.5, green: 0.4, blue: 0.35))
                                )
                        }
                        .disabled(name.isEmpty || yearBorn.isEmpty)
                        .padding(.horizontal, 30)
                        .padding(.top, 10)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarItems(leading: Button("Cancel") {
                dismiss()
            }
            .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35)))
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(image: $selectedPhoto)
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