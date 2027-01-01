import Foundation

protocol VehicleService: Sendable {
    func fetchVehicles() async throws -> [Vehicle]
}

enum VehicleServiceError: LocalizedError, Equatable {
    case offline
    case server(statusCode: Int)
    case invalidData
    case network

    var errorDescription: String? {
        switch self {
        case .offline: return "You appear to be offline. Check your connection and try again."
        case .server(let code): return "The server returned an error (\(code))."
        case .invalidData: return "The vehicle data could not be read."
        case .network: return "Could not reach the server. Please try again."
        }
    }
}

struct RESTVehicleService: VehicleService {
    let endpoint: URL
    let session: URLSession

    func fetchVehicles() async throws -> [Vehicle] {
        var request = URLRequest(url: endpoint)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 15

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch let error as URLError where error.code == .notConnectedToInternet {
            throw VehicleServiceError.offline
        } catch {
            throw VehicleServiceError.network
        }

        guard let http = response as? HTTPURLResponse else {
            throw VehicleServiceError.network
        }
        guard (200..<300).contains(http.statusCode) else {
            throw VehicleServiceError.server(statusCode: http.statusCode)
        }

        do {
            return try VehicleDecoder.make().decode([Vehicle].self, from: data)
        } catch {
            throw VehicleServiceError.invalidData
        }
    }
}
