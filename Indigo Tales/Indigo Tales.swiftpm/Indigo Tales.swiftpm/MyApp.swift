import SwiftUI

@main
struct MyApp: App {
    @StateObject private var store = IndigoProjectStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
