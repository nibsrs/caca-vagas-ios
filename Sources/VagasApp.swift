import SwiftUI

@main
struct VagasApp: App {
    var body: some Scene {
        WindowGroup {
            WebContainer()
                .ignoresSafeArea()
                .background(Color(red: 0.961, green: 0.937, blue: 0.886).ignoresSafeArea())
        }
    }
}
