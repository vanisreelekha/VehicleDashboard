import SwiftUI

struct VehicleListView: View {
    @Environment(VehicleStore.self) private var store

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("My Vehicles")
                .navigationDestination(for: Vehicle.ID.self) { id in
                    VehicleDetailView(vehicleID: id)
                }
                .task { await store.loadIfNeeded() }
        }
    }

    @ViewBuilder
    private var content: some View {
        if !store.vehicles.isEmpty {
            List {
                if let message = store.errorMessage {
                    ErrorBanner(message: message)
                }
                ForEach(store.vehicles) { vehicle in
                    NavigationLink(value: vehicle.id) {
                        VehicleRow(vehicle: vehicle)
                    }
                    .accessibilityIdentifier("vehicleRow_\(vehicle.id)")
                }
            }
            .refreshable { await store.refresh() }
        } else if store.isLoading {
            ProgressView("Loading vehicles…")
        } else if let message = store.errorMessage {
            ContentUnavailableView {
                Label("Couldn’t Load Vehicles", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") { Task { await store.refresh() } }
                    .buttonStyle(.borderedProminent)
            }
        } else {
            ContentUnavailableView("No Vehicles", systemImage: "scooter")
        }
    }
}

private struct VehicleRow: View {
    let vehicle: Vehicle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(vehicle.name).font(.headline)
                    Text(vehicle.model).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                StatusBadge(status: vehicle.status)
            }
            HStack(spacing: 16) {
                BatteryLabel(percent: vehicle.battery)
                Label("\(vehicle.range) km", systemImage: "road.lanes")
            }
            .font(.subheadline)
        }
        .padding(.vertical, 4)
    }
}
