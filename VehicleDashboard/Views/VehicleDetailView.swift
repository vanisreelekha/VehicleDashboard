import SwiftUI

struct VehicleDetailView: View {
    @Environment(VehicleStore.self) private var store
    let vehicleID: Vehicle.ID

    var body: some View {
        Group {
            if let vehicle = store.vehicle(id: vehicleID) {
                details(for: vehicle)
            } else {
                ContentUnavailableView("Vehicle Unavailable", systemImage: "scooter")
            }
        }
        .navigationTitle(store.vehicle(id: vehicleID)?.name ?? "Vehicle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if store.isLoading {
                    ProgressView()
                } else {
                    Button {
                        Task { await store.refresh() }
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                    .accessibilityIdentifier("refreshButton")
                }
            }
        }
    }

    private func details(for vehicle: Vehicle) -> some View {
        List {
            if let message = store.errorMessage {
                ErrorBanner(message: message)
            }

            Section("Vehicle") {
                row("Name", vehicle.name)
                row("Model", vehicle.model)
            }

            Section("Energy") {
                LabeledContent("Battery") { BatteryLabel(percent: vehicle.battery) }
                ProgressView(value: Double(min(max(vehicle.battery, 0), 100)), total: 100)
                    .tint(BatteryLabel.color(for: vehicle.battery))
                    .accessibilityHidden(true)
                row("Estimated range", "\(vehicle.range) km")
            }

            Section("Ride") {
                row(vehicle.status == .online ? "Current speed" : "Last known speed",
                    "\(vehicle.speed) km/h")
                row("Odometer", "\(vehicle.odometer.formatted()) km")
            }

            Section("Connection") {
                LabeledContent("Status") { StatusBadge(status: vehicle.status) }
                row("Last updated",
                    vehicle.lastUpdated.formatted(date: .abbreviated, time: .standard))
            }
        }
        .refreshable { await store.refresh() }
    }

    private func row(_ title: String, _ value: String) -> some View {
        LabeledContent(title, value: value)
    }
}
