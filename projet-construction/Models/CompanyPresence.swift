import GRDB

struct CompanyPresence: Codable, FetchableRecord, PersistableRecord, Identifiable {
    var id: Int64?
    var companyId: Int64
    var projectId: Int64

    var workforce: Int
    var workDescription: String?
}