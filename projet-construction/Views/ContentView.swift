import SwiftUI
import Playgrounds

struct ContentView: View {
    let session: SessionViewModel

    var body: some View {
        NavigationStack {
            ProjectSelect(session: session)
        }
        .alert("Erreur de base de données", isPresented: Binding(
            get: { session.errorMessage != nil },
            set: { if !$0 { session.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { session.errorMessage = nil }
        } message: {
            Text(session.errorMessage ?? "")
        }
    }
}

#Preview {
    ContentView(session: SessionViewModel())
}

#Playground {
    _ = 1 + 2
}
