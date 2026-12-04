import SwiftUI
struct JournalSelect: View {
    let session: SessionViewModel
    let project: Project

    @State private var journalStatus: JournalStatus?
    @State private var journalError: String?

    private var journalButtonTitle: String {
        switch journalStatus {
        case .missing: return "Journal du jour (créer)"
        case .draft: return "Journal du jour (brouillon)"
        case .signed: return "Journal du jour (signé)"
        case nil: return "Journal du jour"
        }
    }

    var body: some View {
        VStack {
            Text(project.name)
            // todo carte ici
            // todo déficiences en attente et en retard
            Button(journalButtonTitle) {}
            .disabled(journalStatus == nil)
            if let journalError {
                Text(journalError)
                Button("Réessayer") {
                    Task { await loadJournalStatus() }
                }
            } else if journalStatus == nil {
                ProgressView()
            }
            Button("Journaux précédents") {} // désactiver si aucun journal précédent disponible

            Divider()

            Button("Ajouter une déficience") {}

            Text("Déficiences")
            List {
                // todo afficher la liste des journaux précédents
            }
        }
        .task(id: project.id) {
            await loadJournalStatus()
        }
    }

    @MainActor
    private func loadJournalStatus() async {
        journalStatus = nil
        journalError = nil
        do {
            journalStatus = try await session.getTodayJournalStatus(for: project)
        } catch {
            journalError = error.localizedDescription
        }
    }
}
