import Foundation

struct Vehicle: Identifiable, Equatable, Hashable, Decodable {
    let id: Int
    let name: String
    let model: String
    let battery: Int      // percent
    let range: Int        // km
    let speed: Int        // km/h
    let odometer: Int     // km
    let status: ConnectivityStatus
    let lastUpdated: Date
}

enum ConnectivityStatus: String, Decodable {
    case online = "ONLINE"
    case offline = "OFFLINE"

    /// An unrecognised value is treated as offline, so one new server state
    /// does not break decoding of the whole list.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ConnectivityStatus(rawValue: raw.uppercased()) ?? .offline
    }

    var title: String { self == .online ? "Online" : "Offline" }
}
