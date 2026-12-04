import Foundation
import GRDB

enum JournalStatus {
    case missing
    case draft
    case signed
}

struct Journal {
    let date: Date
    let weather: Meteo
}

struct Meteo: Codable {
    let temperature: Double?
    let windSpeed: Double?
    let precipitation: Double?
}

struct JournalRecord: Codable, FetchableRecord, PersistableRecord {
    var id: Int64?
    var projectId: Int64
    var date: Date
    var weather: Meteo

    static let databaseTableName = "journal"

    enum CodingKeys: String, CodingKey {
        case id, projectId, date
        case weather = "meteo"
    }
}