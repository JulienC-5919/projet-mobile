import SwiftUI

struct ProjectSelect: View {
    let session: SessionViewModel
    @State private var searchText = ""

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Projets")
                    .bold()
                Spacer()
                NavigationLink {
                    NewProject(session: session)
                } label: {
                    Text("+")
                }
            }
            .font(.largeTitle)
            
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField("Rechercher un projet", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .padding(10)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            
            ScrollView(.vertical) {
                LazyVStack {
                    ForEach(session.projects) { project in
                        NavigationLink {
                            Text("Journaux")
                                .navigationTitle(project.name)
                        } label: {
                            VStack {
                                Text(project.name).bold()
                            }
                            .padding()
                            .background(Color("CardColor"))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}
