import CWindows
import Foundation

/// Runs work on the thread that owns the windows, and only when there is some, so an idle Murmur uses no power.
@globalActor
actor Screen {
    static let shared = Screen()
    private static let line = Line()
    nonisolated var unownedExecutor: UnownedSerialExecutor { Self.line.asUnownedSerialExecutor() }

    private final class Line: SerialExecutor, @unchecked Sendable {
        private let lock = NSLock()
        private var jobs: [UnownedJob] = []

        func enqueue(_ job: consuming ExecutorJob) {
            let job = UnownedJob(job)
            lock.withLock { jobs.append(job) }
            mw_wake()
        }

        func work() {
            let now = lock.withLock { () -> [UnownedJob] in
                defer { jobs = [] }
                return jobs
            }
            for job in now { job.runSynchronously(on: asUnownedSerialExecutor()) }
        }
    }

    static func run() { mw_run { Screen.line.work() } }
}
