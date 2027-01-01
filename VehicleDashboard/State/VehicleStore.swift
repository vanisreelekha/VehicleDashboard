import Foundation
import Observation

/// Single source of truth shared by both screens, so a refresh on the details
/// screen is reflected in the list too.
@MainActor
@Observable
final class VehicleStore {
    private(set) var vehicles: [Vehicle] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let service: VehicleService

    init(service: VehicleService) {
        self.service = service
    }

    func vehicle(id: Vehicle.ID) -> Vehicle? {
        vehicles.first { $0.id == id }
    }

    func loadIfNeeded() async {
        guard vehicles.isEmpty else { return }
        await refresh()
    }

    /// On failure the previous data is kept and an error message is published.
    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            vehicles = try await service.fetchVehicles()
            errorMessage = nil
        } catch is CancellationError {
            // The view went away; nothing to report.
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
