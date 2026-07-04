//
//  Deprecated.swift
//  SwiftTrigger
//
//  Source-compatibility shims for code written against v2. These emit
//  deprecation warnings and will be removed in a future major version.
//

import Foundation

extension SwiftTrigger {
    public enum Config {
        @available(*, deprecated, message: "Storage location is now set per-instance. Use SwiftTrigger(folderName:) or SwiftTrigger(storeURL:).")
        public nonisolated(unsafe) static var containerFolder = "SwiftTrigger"
    }
}

extension SwiftTrigger.Event {
    /// v2 initializer label names.
    @available(*, deprecated, message: "Use init(id:threshold:repeatLimit:).")
    public init(id: String, targetRunningTimes: UInt, repeatTimes: UInt = 1) {
        self.init(id: id, threshold: targetRunningTimes, repeatLimit: repeatTimes)
    }

    @available(*, deprecated, renamed: "threshold")
    public var targetRunningTimes: UInt { threshold }

    @available(*, deprecated, renamed: "repeatLimit")
    public var repeatTimes: UInt { repeatLimit }
}

extension SwiftTrigger {
    /// v2 spelling; forwards to ``monitor(_:trigger:)``.
    @available(*, deprecated, renamed: "monitor(_:trigger:)")
    public func oneshotCheck(_ event: Event, trigger action: () -> Void) {
        oneshotCheck(event.id, trigger: action)
    }
}
