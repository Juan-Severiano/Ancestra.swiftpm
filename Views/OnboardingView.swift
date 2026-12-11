import SwiftUI

struct OnboardingView: View {
    let onStart: () -> Void
    let onSkip: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Label("Ancestra", systemImage: "leaf")
                    .font(AncestraStyle.title(.title2))
                    .padding(.top, 24)
                FamilyIllustration()
                VStack(spacing: 16) {
                    Text("Every family has a story.")
                        .font(AncestraStyle.title())
                        .accessibilityAddTraits(.isHeader)
                    Text("Keep the people, memories and connections that make you who you are.")
                        .font(.body).foregroundStyle(AncestraStyle.secondary).lineSpacing(4)
                }.multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: 20) {
                    feature("point.3.connected.trianglepath.dotted", "Connect generations", "Build your tree, one person at a time.")
                    feature("book.closed", "Keep their stories", "Give names and dates a little more meaning.")
                    feature("lock", "Stay close to home", "Your family information stays on this device.")
                }
                .padding(24).frame(maxWidth: .infinity, alignment: .leading)
                .background(AncestraStyle.surface, in: RoundedRectangle(cornerRadius: 24))
            }
            .frame(maxWidth: 480).padding(.horizontal, 24).padding(.bottom, 24).frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button(action: onStart) { Label("Start my tree", systemImage: "arrow.right") }
                    .buttonStyle(PrimaryButtonStyle())
                Button("Explore first", action: onSkip).frame(minHeight: 44)
            }
            .frame(maxWidth: 480).padding(.horizontal, 24).padding(.vertical, 12)
            .frame(maxWidth: .infinity).background(AncestraStyle.background)
        }
        .background(AncestraStyle.background).foregroundStyle(AncestraStyle.ink)
    }

    private func feature(_ icon: String, _ title: LocalizedStringKey, _ description: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon).font(.title3).frame(width: 28, height: 28)
                .foregroundStyle(AncestraStyle.accent).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(description).font(.subheadline).foregroundStyle(AncestraStyle.secondary)
            }
        }
    }
}
