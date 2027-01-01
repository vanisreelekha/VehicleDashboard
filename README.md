# Vehicle Dashboard

A two-screen SwiftUI app that lists electric vehicles and shows live details for each.

## Build and run

Requirements: Xcode 16 or later, iOS 17 or later.

1. Open `VehicleDashboard.xcodeproj`.
2. Select the `VehicleDashboard` scheme and an iPhone simulator.
3. Press ⌘R to run, or ⌘U to run the tests.

No server or third-party dependency is needed. GitHub Actions
(`.github/workflows/ios.yml`) builds and tests every push.

### Using a real endpoint (optional)

    cd mock-api && python3 -m http.server 8000

In Xcode, edit the scheme and add the environment variable
`VEHICLE_API_URL=http://localhost:8000/vehicles` under Run.

## Architecture

| Layer | Responsibility |
|---|---|
| `Views` | SwiftUI screens and small reusable components |
| `State/VehicleStore` | `@Observable`, `@MainActor` state shared by both screens |
| `Networking` | `VehicleService` protocol, REST implementation, decoder, mock |
| `Models` | `Vehicle` and `ConnectivityStatus` |

## Engineering decisions

- **One shared store instead of a view model per screen.** Both screens show the
  same data, so a refresh in details also updates the list.
- **Protocol-based service**, so the store is tested with a stub.
- **Mock at the `URLProtocol` level**, so requests, status checks and decoding
  run through real `URLSession` code.
- **Failed refreshes keep the last loaded data** and show a message.
- **No extra layers or libraries**, to suit the size of the problem.

## Assumptions

- Timestamps have no time zone and are read as device local time.
- Range and odometer are in km, speed in km/h.
- An unknown status value is treated as offline.
- Refresh reloads the vehicle list and picks the selected vehicle by `id`.
- For an offline vehicle, speed is labelled "Last known speed".
- Vehicle values are sample data, not real specifications.

## Known limitations

- Data is not saved between launches.
- No automatic polling or push updates; refresh is manual.
- No authentication or localisation.
- iPhone portrait only.
