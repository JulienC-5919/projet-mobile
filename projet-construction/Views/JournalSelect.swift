import SwiftUI
struct JournalSelect: View {
    let session: SessionViewModel
    let project: Project

    var body: some View {
        VStack {
            Text("Journaux")
                .navigationTitle(project.name)
        }
    }
}
