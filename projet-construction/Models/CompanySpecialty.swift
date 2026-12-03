import GRDB

struct CompanySpecialty: Codable, FetchableRecord, PersistableRecord {
    var companyId: Int64
    var specialtyId: Int64
}
