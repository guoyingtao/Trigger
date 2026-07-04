//
//  AllocatedLock.swift
//  SwiftTrigger
//
//  A minimal heap-allocated `os_unfair_lock` wrapper that is safe to share
//  across threads. Heap allocation avoids the value-type aliasing trap that
//  bites naive `os_unfair_lock` usage, while keeping support back to iOS 13
//  (older than `OSAllocatedUnfairLock`, which needs iOS 16 / macOS 13).
//

import os

final class AllocatedLock: @unchecked Sendable {
    private let pointer: os_unfair_lock_t

    init() {
        pointer = .allocate(capacity: 1)
        pointer.initialize(to: os_unfair_lock())
    }

    deinit {
        pointer.deinitialize(count: 1)
        pointer.deallocate()
    }

    @discardableResult
    func withLock<R>(_ body: () throws -> R) rethrows -> R {
        os_unfair_lock_lock(pointer)
        defer { os_unfair_lock_unlock(pointer) }
        return try body()
    }
}
