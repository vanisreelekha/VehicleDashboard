import XCTest
@testable import VehicleDashboard

final class VehicleDecodingTests: XCTestCase {
    private func json(status: String) -> Data {
        Data("""
        [{"id":1,"name":"Simple One","model":"3.7 kWh","battery":72,"range":118,
          "speed":45,"odometer":5420,"status":"\(status)","lastUpdated":"2026-09-07T10:30:00"}]
        """.utf8)
    }

    func testDecodesAssignmentExample() throws {
        let utc = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let vehicles = try VehicleDecoder.make(timeZone: utc)
            .decode([Vehicle].self, from: json(status: "ONLINE"))

        let vehicle = try XCTUnwrap(vehicles.first)
        XCTAssertEqual(vehicle.name, "Simple One")
        XCTAssertEqual(vehicle.battery, 72)
        XCTAssertEqual(vehicle.status, .online)
        XCTAssertEqual(vehicle.lastUpdated, ISO8601DateFormatter().date(from: "2026-09-07T10:30:00Z"))
    }

    func testUnknownStatusIsTreatedAsOffline() throws {
        let vehicles = try VehicleDecoder.make().decode([Vehicle].self, from: json(status: "SLEEPING"))
        XCTAssertEqual(vehicles.first?.status, .offline)
    }

    func testMockResponseIsDecodable() throws {
        let data = MockURLProtocol.json(tick: 3, now: Date())
        XCTAssertEqual(try VehicleDecoder.make().decode([Vehicle].self, from: data).count, 3)
    }
}

@MainActor
final class VehicleStoreTests: XCTestCase {
    private actor StubService: VehicleService {
        private var results: [Result<[Vehicle], VehicleServiceError>]
        init(_ results: [Result<[Vehicle], VehicleServiceError>]) { self.results = results }
        func fetchVehicles() async throws -> [Vehicle] { try results.removeFirst().get() }
    }

    private let sample = Vehicle(id: 1, name: "Simple One", model: "3.7 kWh", battery: 72,
                                 range: 118, speed: 45, odometer: 5420, status: .online,
                                 lastUpdated: Date(timeIntervalSince1970: 0))

    func testRefreshPublishesVehicles() async {
        let store = VehicleStore(service: StubService([.success([sample])]))
        await store.refresh()
        XCTAssertEqual(store.vehicles, [sample])
        XCTAssertNil(store.errorMessage)
        XCTAssertFalse(store.isLoading)
    }

    func testFailedRefreshKeepsPreviousData() async {
        let store = VehicleStore(service: StubService([.success([sample]), .failure(.offline)]))
        await store.refresh()
        await store.refresh()
        XCTAssertEqual(store.vehicles, [sample])
        XCTAssertEqual(store.errorMessage, VehicleServiceError.offline.errorDescription)
    }

    func testSuccessfulRetryClearsError() async {
        let store = VehicleStore(service: StubService([.failure(.network), .success([sample])]))
        await store.refresh()
        await store.refresh()
        XCTAssertNil(store.errorMessage)
    }
}
