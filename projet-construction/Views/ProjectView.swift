import SwiftUI

struct ProjectView: View {
    let session: SessionViewModel
    let project: Project

    @State private var todayJournalStatus: JournalStatus?
    @State private var journalError: String?
    @State private var isOpeningJournal = false
    @State private var selectedJournal: Journal?
    @State private var showJournal = false

    private var journalButtonTitle: String {
        switch todayJournalStatus {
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

            Divider()
            
            Button(journalButtonTitle) {
                Task { await openTodayJournal() }
            }
            .disabled(todayJournalStatus == nil || isOpeningJournal)

            if let journalError {
                Text(journalError)
                Button("Réessayer") {
                    Task { await loadTodayJournalStatus() }
                }
            } else if todayJournalStatus == nil || isOpeningJournal {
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
            await loadTodayJournalStatus()
        }
        .navigationDestination(isPresented: $showJournal) {
            if let selectedJournal {
                JournalView(session: session, journal: selectedJournal)
            }
        }
    }

    @MainActor
    private func loadTodayJournalStatus() async {
        todayJournalStatus = nil
        journalError = nil
        do {
            todayJournalStatus = try await session.getTodayJournalStatus(for: project)
        } catch {
            journalError = error.localizedDescription
        }
    }

    @MainActor
    private func openTodayJournal() async {
        isOpeningJournal = true
        journalError = nil
        defer { isOpeningJournal = false }
        do {
            selectedJournal = try await session.getOrCreateTodayJournal(for: project)
            todayJournalStatus = .draft
            showJournal = true
        } catch {
            journalError = error.localizedDescription
        }
    }
}
