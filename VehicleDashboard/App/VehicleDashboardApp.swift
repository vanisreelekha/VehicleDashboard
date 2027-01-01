import SwiftUI

@main
struct VehicleDashboardApp: App {
    @State private var store = VehicleStore(service: AppConfiguration.makeVehicleService())

    var body: some Scene {
        WindowGroup {
            VehicleListView()
                .environment(store)
        }
    }
}
