import SwiftUI
import CoreText

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(AncestraStyle.accent)
        }
    }
    
    init() {
        if let font = Bundle.main.url(forResource: "Fraunces", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(font as CFURL, .process, nil)
        }
    }
}
