//
//  TriggerStore.swift
//  SwiftTrigger
//
//  The persistence + counting engine. Not thread-safe on its own; every
//  method is expected to be called while holding `SwiftTrigger`'s lock.
//

import Foundation
import os

/// One persisted counter, keyed by event id in the store file.
struct EventRecord: Codable, Equatable {
    /// Runs accumulated in the current cycle.
    var count: UInt
    /// How many full cycles have already fired.
    var completedCycles: UInt
    var threshold: UInt
    var repeatLimit: UInt
    /// Set once the event has fired its allowed number of cycles.
    var exhausted: Bool
}

/// On-disk shape of the whole store. Versioned so the format can evolve.
struct StoreFile: Codable {
    var version: Int
    var events: [String: EventRecord]
}

/// Access is serialized externally by `SwiftTrigger`'s lock, so this is safe to
/// share even though it holds mutable state.
final class TriggerStore: @unchecked Sendable {
    private static let currentVersion = 1
    private static let logger = Logger(subsystem: "com.guoyingtao.SwiftTrigger", category: "store")

    let fileURL: URL
    private var records: [String: EventRecord] = [:]
    private var loaded = false

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    // MARK: - Loading & saving

    private func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true

        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            let file = try JSONDecoder().decode(StoreFile.self, from: data)
            records = file.events
        } catch {
            // A corrupt or unreadable file must never crash the host app;
            // start from empty state and log for diagnosis.
            Self.logger.error("Failed to read store, starting empty: \(error.localizedDescription)")
            records = [:]
        }
    }

    private func persist() {
        let file = StoreFile(version: Self.currentVersion, events: records)
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(file)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            Self.logger.error("Failed to persist store: \(error.localizedDescription)")
        }
    }

    // MARK: - Core operation

    /// Record one run of `event` and report whether the trigger fires.
    func fire(_ event: SwiftTrigger.Event) -> Bool {
        loadIfNeeded()

        var record = records[event.id] ?? EventRecord(
            count: 0,
            completedCycles: 0,
            threshold: event.threshold,
            repeatLimit: event.repeatLimit,
            exhausted: false
        )

        // If the caller redefined the event with different parameters, adopt the
        // new definition and start over rather than silently using the old one.
        if record.threshold != event.threshold || record.repeatLimit != event.repeatLimit {
            if records[event.id] != nil {
                Self.logger.notice("Event \"\(event.id, privacy: .public)\" redefined; resetting counter.")
            }
            record.count = 0
            record.completedCycles = 0
            record.threshold = event.threshold
            record.repeatLimit = event.repeatLimit
            record.exhausted = false
        }

        guard !record.exhausted else {
            records[event.id] = record
            return false
        }

        record.count += 1
        var fired = false

        if record.count >= record.threshold {
            record.completedCycles += 1
            if record.repeatLimit != 0 && record.completedCycles >= record.repeatLimit {
                record.exhausted = true
            } else {
                record.count = 0 // start the next cycle
            }
            fired = true
        }

        records[event.id] = record
        persist()
        return fired
    }

    /// Runs accumulated in the current (not-yet-fired) cycle for `id`.
    func count(for id: String) -> UInt {
        loadIfNeeded()
        return records[id]?.count ?? 0
    }

    // MARK: - Clearing

    func remove(ids: [String]) {
        loadIfNeeded()
        for id in ids { records[id] = nil }
        persist()
    }

    func removeAll() {
        loadIfNeeded()
        records.removeAll()
        persist()
    }
}
