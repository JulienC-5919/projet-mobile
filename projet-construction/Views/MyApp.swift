import SwiftUI
import GRDB

@main struct MyApp: App {
    
    @State private var session = SessionViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView(session: session)
        }
    }
}
