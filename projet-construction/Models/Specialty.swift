import GRDB

struct Specialty: Codable, FetchableRecord, PersistableRecord, Identifiable {
    var id: Int64?
    var name: String
}
