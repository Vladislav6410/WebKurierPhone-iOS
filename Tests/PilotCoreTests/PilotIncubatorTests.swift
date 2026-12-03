import XCTest
@testable import PilotCore

final class PilotIncubatorTests: XCTestCase {
    func testOwnerConfirmationChangesOnlyDisputedRequest() {
        let requests = PilotIncubator.requests
        XCTAssertEqual(requests.map(\.id), [101, 104, 108])
        XCTAssertEqual(requests.map { $0.outcome(alternateConfirmed: false) },
                       [.ready, .needsReview, .excluded])
        XCTAssertEqual(requests.map { $0.outcome(alternateConfirmed: true) },
                       [.ready, .ready, .excluded])
    }
}
