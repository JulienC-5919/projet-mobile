import SwiftUI

struct ProjectSelect: View {
    @State private var searchText = ""

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Projets")
                    .bold()
                Spacer()
                Button("+", action: {})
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
                LazyHStack {
                    
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}
