import SwiftUI

struct JournalView: View {
    let session: SessionViewModel
    let journal: Journal

    var body: some View {
        VStack {
            Text(journal.date.formatted())
                .font(.headline)
            
            Text("MÉTÉO")
                .font(.subheadline)
            HStack {
                if let temperature = journal.weather.temperature {
                    Text("\(temperature.formatted())°C").bold()
                } else {
                    Text("??°C").bold()
                }

                VStack(alignment: .leading) {
                    Text("Vent: \((journal.weather.windSpeed ?? 0).formatted(.number.precision(.fractionLength(0)))) km/h")
                    Text("Précipitations: \((journal.weather.precipitation ?? 0).formatted(.number.precision(.fractionLength(0)))) mm")
                }
            }
            .padding()
            .background(Color("CardColor"), in: RoundedRectangle(cornerRadius: 10))

            Divider()

            Text("EFFECTIFS")
                .font(.subheadline)

            // todo List

            Divider()

            Text("TRAVAUX RÉALISÉS")
                .font(.subheadline)

            // todo TextArea
        }

        
    }
}
