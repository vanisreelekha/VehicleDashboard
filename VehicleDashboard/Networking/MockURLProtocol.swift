import Foundation

/// Answers `URLSession` requests with mock JSON, so the real networking and
/// decoding code runs without a server. Each request returns slightly newer
/// readings for online vehicles, which makes Refresh visible.
final class MockURLProtocol: URLProtocol {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var requestCount = 0

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        Self.lock.lock()
        let tick = Self.requestCount
        Self.requestCount += 1
        Self.lock.unlock()

        guard let url = request.url,
              let response = HTTPURLResponse(
                url: url,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
              ) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }

        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.json(tick: tick, now: Date()))
        client?.urlProtocolDidFinishLoading(self)
    }

    static func json(tick: Int, now: Date) -> Data {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        let live = formatter.string(from: now)
        let drop = tick % 20
        let speed = 45 - (tick % 5) * 3

        let body = """
        [
          {"id": 1, "name": "Simple One", "model": "3.7 kWh", "battery": \(72 - drop),
           "range": \(118 - drop * 2), "speed": \(speed), "odometer": \(5420 + drop),
           "status": "ONLINE", "lastUpdated": "\(live)"},
          {"id": 2, "name": "Simple OneS", "model": "3.7 kWh", "battery": 18,
           "range": 29, "speed": 0, "odometer": 2105,
           "status": "OFFLINE", "lastUpdated": "2026-09-06T18:05:00"},
          {"id": 3, "name": "Simple Ultra", "model": "6.5 kWh", "battery": \(91 - drop),
           "range": \(260 - drop * 2), "speed": 0, "odometer": 860,
           "status": "ONLINE", "lastUpdated": "\(live)"}
        ]
        """
        return Data(body.utf8)
    }
}
