import SwiftUI

/// Uses an icon and text as well as colour, for colour-blind users.
struct StatusBadge: View {
    let status: ConnectivityStatus

    var body: some View {
        Label(status.title, systemImage: status == .online ? "wifi" : "wifi.slash")
            .font(.caption.weight(.semibold))
            .foregroundStyle(status == .online ? Color.green : Color.secondary)
    }
}

struct BatteryLabel: View {
    let percent: Int

    var body: some View {
        Label("\(percent)%", systemImage: symbol)
            .foregroundStyle(Self.color(for: percent))
            .accessibilityLabel("Battery \(percent) percent")
    }

    static func color(for percent: Int) -> Color {
        switch percent {
        case ..<21: return .red
        case ..<51: return .orange
        default: return .green
        }
    }

    private var symbol: String {
        switch percent {
        case ..<13: return "battery.0percent"
        case ..<38: return "battery.25percent"
        case ..<63: return "battery.50percent"
        case ..<88: return "battery.75percent"
        default: return "battery.100percent"
        }
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        Label("\(message) Showing the last loaded data.", systemImage: "exclamationmark.triangle.fill")
            .font(.footnote)
            .foregroundStyle(.orange)
    }
}
