import GRDB

struct Company: Codable, FetchableRecord, PersistableRecord, Identifiable {
    var id: Int64?
    var name: String
    var email: String?
    var address: String?
    var phoneNumber: String?
}