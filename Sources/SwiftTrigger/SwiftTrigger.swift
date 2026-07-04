//
//  SwiftTrigger.swift
//  SwiftTrigger
//
//  Created by Echo on 1/3/18.
//  Rewritten for v3: dependency-free JSON storage, Sendable, all Apple platforms.
//

import Foundation

/// Fire actions based on how many times an event has occurred: on the first run,
/// on the Nth run, on every Nth run, or on every Nth run for a limited number of
/// cycles. Counters are persisted to a small JSON file, so they survive relaunches.
///
/// Use ``default`` for app-wide counting, or create an instance with a custom
/// ``init(storeURL:)`` (handy for tests or per-feature isolation).
public final class SwiftTrigger: Sendable {

    /// Shared instance, backed by a file in Application Support.
    public static let `default` = SwiftTrigger()

    private let lock = AllocatedLock()
    private let store: TriggerStore

    /// Create a trigger backed by an explicit store file. When `storeURL` is
    /// `nil`, uses `Application Support/<folder>/events.json`.
    public init(storeURL: URL? = nil, folderName: String = "SwiftTrigger") {
        let resolvedURL = storeURL ?? Self.defaultStoreURL(folderName: folderName)
        self.store = TriggerStore(fileURL: resolvedURL)
    }

    private static func defaultStoreURL(folderName: String) -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent(folderName, isDirectory: true)
            .appendingPathComponent("events.json", isDirectory: false)
    }
}

// MARK: - Core API

extension SwiftTrigger {
    /// Record one occurrence of `event` and return whether the trigger fires.
    @discardableResult
    public func fire(_ event: Event) -> Bool {
        lock.withLock { store.fire(event) }
    }

    /// Fire only the first time this id is ever seen.
    @discardableResult
    public func fireOnFirstRun(_ id: EventId) -> Bool {
        fire(Event(id: id, threshold: 1, repeatLimit: 1))
    }

    /// Fire once, on exactly the `nth` occurrence.
    @discardableResult
    public func fire(_ id: EventId, on nth: UInt) -> Bool {
        fire(Event(id: id, threshold: nth, repeatLimit: 1))
    }

    /// Fire on every `n`th occurrence, forever.
    @discardableResult
    public func fire(_ id: EventId, every n: UInt) -> Bool {
        fire(Event(id: id, threshold: n, repeatLimit: 0))
    }

    /// Fire on every `n`th occurrence, for at most `cycles` cycles.
    @discardableResult
    public func fire(_ id: EventId, every n: UInt, upTo cycles: UInt) -> Bool {
        fire(Event(id: id, threshold: n, repeatLimit: cycles))
    }

    /// Runs accumulated in the current (not-yet-fired) cycle for `id`.
    public func currentCount(for id: EventId) -> UInt {
        lock.withLock { store.count(for: id) }
    }
}

// MARK: - Closure sugar (source-compatible with v2)

extension SwiftTrigger {
    /// Run `action` when `event` fires.
    public func monitor(_ event: Event, trigger action: () -> Void) {
        if fire(event) { action() }
    }

    /// Run `action` only the first time `id` is seen.
    public func oneshotCheck(_ id: EventId, trigger action: () -> Void) {
        if fireOnFirstRun(id) { action() }
    }
}

// MARK: - Clearing

extension SwiftTrigger {
    public func clearEvent(by id: EventId) {
        lock.withLock { store.remove(ids: [id]) }
    }

    public func clearEvents(by ids: [EventId]) {
        lock.withLock { store.remove(ids: ids) }
    }

    public func clearEvents(by ids: EventId...) {
        clearEvents(by: ids)
    }

    public func clearAll() {
        lock.withLock { store.removeAll() }
    }
}
