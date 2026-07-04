import XCTest
@testable import SwiftTrigger

final class SwiftTriggerTests: XCTestCase {
    private var tempDir: URL!
    private var storeURL: URL!
    private var trigger: SwiftTrigger!

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("SwiftTriggerTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        storeURL = tempDir.appendingPathComponent("events.json")
        trigger = SwiftTrigger(storeURL: storeURL)
    }

    override func tearDownWithError() throws {
        trigger = nil
        try? FileManager.default.removeItem(at: tempDir)
    }

    // MARK: - Ported v2 semantics

    func testFirstRun() {
        XCTAssertTrue(trigger.fireOnFirstRun("Event"))
        XCTAssertFalse(trigger.fireOnFirstRun("Event"))
    }

    func testFiniteRunNoRepeat() {
        let target: UInt = 3
        let event = SwiftTrigger.Event(id: "Event", threshold: target)

        for i in 1...target {
            XCTAssertEqual(trigger.fire(event), i == target)
        }
        for _ in 1...100 {
            XCTAssertFalse(trigger.fire(event))
        }
    }

    func testFiniteRunRepeatForever() {
        let target: UInt = 3
        let event = SwiftTrigger.Event(id: "Event", threshold: target, repeatLimit: 0)

        for _ in 1...10 {
            for i in 1...target {
                XCTAssertEqual(trigger.fire(event), i == target)
            }
        }
    }

    func testFiniteRunFiniteRepeat() {
        let target: UInt = 3
        let times: UInt = 3
        let event = SwiftTrigger.Event(id: "Event", threshold: target, repeatLimit: times)

        for cycle in 1...10 {
            for i in 1...target {
                let fired = trigger.fire(event)
                if cycle > times {
                    XCTAssertFalse(fired)
                } else {
                    XCTAssertEqual(fired, i == target)
                }
            }
        }
    }

    func testConvenienceEveryN() {
        for i in 1...9 {
            XCTAssertEqual(trigger.fire("tick", every: 3), i % 3 == 0)
        }
    }

    func testFireOnNthOnly() {
        for i in 1...10 {
            XCTAssertEqual(trigger.fire("promo", on: 4), i == 4)
        }
    }

    // MARK: - Clearing

    func testClear() {
        let e1 = "Event1", e2 = "Event2"
        XCTAssertTrue(trigger.fireOnFirstRun(e1))
        XCTAssertTrue(trigger.fireOnFirstRun(e2))

        trigger.clearAll()
        XCTAssertTrue(trigger.fireOnFirstRun(e1))
        XCTAssertTrue(trigger.fireOnFirstRun(e2))

        trigger.clearEvents(by: [e1, e2])
        XCTAssertTrue(trigger.fireOnFirstRun(e1))
        XCTAssertTrue(trigger.fireOnFirstRun(e2))

        trigger.clearEvents(by: e1, e2)
        XCTAssertTrue(trigger.fireOnFirstRun(e1))
        XCTAssertTrue(trigger.fireOnFirstRun(e2))

        trigger.clearEvent(by: e1)
        XCTAssertTrue(trigger.fireOnFirstRun(e1))
        XCTAssertFalse(trigger.fireOnFirstRun(e2))
    }

    // MARK: - Persistence

    func testCountsSurviveNewInstance() {
        let event = SwiftTrigger.Event(id: "persist", threshold: 3)
        XCTAssertFalse(trigger.fire(event)) // 1
        XCTAssertFalse(trigger.fire(event)) // 2

        // Fresh instance pointed at the same file continues counting.
        let reopened = SwiftTrigger(storeURL: storeURL)
        XCTAssertTrue(reopened.fire(event))  // 3 -> fires
    }

    func testRedefiningEventResetsCounter() {
        XCTAssertFalse(trigger.fire(SwiftTrigger.Event(id: "x", threshold: 5)))
        XCTAssertFalse(trigger.fire(SwiftTrigger.Event(id: "x", threshold: 5))) // count = 2

        // Redefining with a new threshold restarts the count.
        XCTAssertFalse(trigger.fire(SwiftTrigger.Event(id: "x", threshold: 2))) // count = 1
        XCTAssertTrue(trigger.fire(SwiftTrigger.Event(id: "x", threshold: 2)))  // count = 2 -> fires
    }

    // MARK: - Robustness

    func testCorruptFileRecoversToEmpty() throws {
        try "not json at all".data(using: .utf8)!.write(to: storeURL)
        let t = SwiftTrigger(storeURL: storeURL)
        XCTAssertTrue(t.fireOnFirstRun("fresh"))
    }

    func testConcurrentFiresAreSerialized() {
        let event = SwiftTrigger.Event(id: "concurrent", threshold: 1, repeatLimit: 0)
        let iterations = 500
        let group = DispatchGroup()
        let counter = FiredCounter()

        DispatchQueue.concurrentPerform(iterations: iterations) { _ in
            group.enter()
            if trigger.fire(event) { counter.increment() }
            group.leave()
        }
        group.wait()

        // threshold 1 + repeat forever => every call fires exactly once, no lost updates.
        XCTAssertEqual(counter.value, iterations)
    }
}

/// Thread-safe counter for the concurrency test.
final class FiredCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0
    func increment() { lock.lock(); count += 1; lock.unlock() }
    var value: Int { lock.lock(); defer { lock.unlock() }; return count }
}
