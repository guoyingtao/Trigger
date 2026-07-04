//
//  Event.swift
//  SwiftTrigger
//

import Foundation

extension SwiftTrigger {
    /// A triggerable event, identified by `id` and defined by how often it fires.
    ///
    /// The two parameters describe the firing pattern:
    /// - `threshold`: the run count at which the trigger fires. `1` fires on the
    ///   first run, `5` fires on every fifth run.
    /// - `repeatLimit`: how many times the whole cycle may fire before it stops.
    ///   `1` fires a single time then never again; `0` means fire forever.
    ///
    /// The four classic patterns:
    /// ```
    /// Event(id: "x")                                   // first run only
    /// Event(id: "x", threshold: 5)                     // the 5th run only
    /// Event(id: "x", threshold: 5, repeatLimit: 0)     // every 5th run, forever
    /// Event(id: "x", threshold: 5, repeatLimit: 3)     // every 5th run, 3 times total
    /// ```
    public struct Event: Sendable, Hashable {
        public let id: String

        /// The run count at which the trigger fires. Clamped to at least 1.
        public let threshold: UInt

        /// How many firing cycles are allowed. `0` means unlimited.
        public let repeatLimit: UInt

        public init(id: String, threshold: UInt = 1, repeatLimit: UInt = 1) {
            self.id = id
            self.threshold = max(1, threshold)
            self.repeatLimit = repeatLimit
        }
    }

    /// String alias kept for source compatibility with v2.
    public typealias EventId = String
}
