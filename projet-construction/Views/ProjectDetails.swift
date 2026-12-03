import SwiftUI
struct JournalSelect: View {
    let session: SessionViewModel
    let project: Project

    var body: some View {
        VStack {
            
            // todo météo

            // todo remplacer par "Journal d'aujourd'hui" s'il existe
            Button("Commencer un journal") {
                // Action pour ajouter un journal
            }
            Button("Nouvelle déficience") {
                // Action pour ajouter une nouvelle déficience
            }

            // todo détails et autres trucs:
                // 

            Divider()
            Text("Déficiences actuelles")
            
            List {
                // todo afficher les déficiences actuelles ici
            }

            Divider()
            Text("Journaux précédents")
            
            List {
                // todo afficher les journaux précédents ici
            }
        }
    }
}
