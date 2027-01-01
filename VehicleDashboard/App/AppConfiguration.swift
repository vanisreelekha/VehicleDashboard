import Foundation

/// Chooses the data source. By default requests are answered by an in-app mock,
/// so the app runs with no server. Set the `VEHICLE_API_URL` environment variable
/// in the Xcode scheme to use a real endpoint instead.
enum AppConfiguration {
    static func makeVehicleService(
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> VehicleService {
        if let value = environment["VEHICLE_API_URL"], let url = URL(string: value) {
            return RESTVehicleService(endpoint: url, session: .shared)
        }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return RESTVehicleService(
            endpoint: URL(string: "https://mock.vehicle.api/vehicles")!,
            session: URLSession(configuration: configuration)
        )
    }
}
