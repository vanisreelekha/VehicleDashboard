import Foundation

enum VehicleDecoder {
    /// The API sends timestamps without a time zone (`2026-09-07T10:30:00`),
    /// so they are read in the given zone (the device's zone by default).
    static func make(timeZone: TimeZone = .current) -> JSONDecoder {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(formatter)
        return decoder
    }
}
