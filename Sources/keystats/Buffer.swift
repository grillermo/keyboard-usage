import KeystatsCore

// Only ever touched from the daemon's single run loop (tap callback + timer),
// so the data races Sendable checking guards against can't happen here.
final class FlushBuffer: @unchecked Sendable {
    private let threshold: Int
    private let flush: ([ChordEvent]) -> Void
    private var pending: [ChordEvent] = []

    init(threshold: Int, flush: @escaping ([ChordEvent]) -> Void) {
        self.threshold = threshold
        self.flush = flush
    }

    func add(_ e: ChordEvent) {
        pending.append(e)
        if pending.count >= threshold { drain() }
    }

    func drain() {
        guard !pending.isEmpty else { return }
        flush(pending)
        pending.removeAll(keepingCapacity: true)
    }
}
