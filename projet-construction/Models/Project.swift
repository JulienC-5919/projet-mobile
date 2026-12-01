import CoreLocation
import SwiftUI
import Foundation
import GRDB

struct Project: Codable, FetchableRecord, PersistableRecord, Identifiable {
    var id: Int64?
    var name: String
    //var map: Image
    //var location: CLLocationCoordinate2D
}

