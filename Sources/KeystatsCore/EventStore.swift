import Foundation
import SQLite3

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

public enum EventStoreError: Error { case open(String), prepare(String), step(String) }

public final class EventStore {
    private var db: OpaquePointer?

    public init(path: String) throws {
        if sqlite3_open(path, &db) != SQLITE_OK {
            throw EventStoreError.open(String(cString: sqlite3_errmsg(db)))
        }
        do {
            try exec("""
                CREATE TABLE IF NOT EXISTS events (
                  id        INTEGER PRIMARY KEY,
                  ts_utc    INTEGER NOT NULL,
                  tz        TEXT NOT NULL,
                  bundle_id TEXT NOT NULL,
                  app_name  TEXT NOT NULL,
                  chord     TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_events_ts ON events(ts_utc);
                """)
        } catch {
            // init never runs deinit if it throws, so close the handle here
            // to avoid leaking the sqlite3 connection/file descriptor.
            sqlite3_close(db)
            throw error
        }
    }

    deinit { sqlite3_close(db) }

    private func exec(_ sql: String) throws {
        var err: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, sql, nil, nil, &err) != SQLITE_OK {
            let msg = err.map { String(cString: $0) } ?? "unknown"
            sqlite3_free(err)
            throw EventStoreError.step(msg)
        }
    }

    public func insert(_ events: [ChordEvent]) throws {
        guard !events.isEmpty else { return }
        try exec("BEGIN")
        let sql = "INSERT INTO events (ts_utc, tz, bundle_id, app_name, chord) VALUES (?,?,?,?,?)"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw EventStoreError.prepare(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        do {
            for e in events {
                sqlite3_bind_int64(stmt, 1, e.tsUtc)
                sqlite3_bind_text(stmt, 2, e.tz, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 3, e.bundleId, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 4, e.appName, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 5, e.chord, -1, SQLITE_TRANSIENT)
                guard sqlite3_step(stmt) == SQLITE_DONE else {
                    throw EventStoreError.step(String(cString: sqlite3_errmsg(db)))
                }
                sqlite3_reset(stmt)
            }
        } catch {
            // Roll back so the connection isn't left with an open transaction,
            // which would wedge every subsequent BEGIN/insert.
            try? exec("ROLLBACK")
            throw error
        }
        try exec("COMMIT")
    }

    public func fetch(sinceUtc: Int64?, appFilter: String?) throws -> [ChordEvent] {
        var sql = "SELECT ts_utc, tz, bundle_id, app_name, chord FROM events WHERE 1=1"
        if sinceUtc != nil { sql += " AND ts_utc >= ?" }
        if appFilter != nil { sql += " AND lower(app_name) LIKE ?" }
        sql += " ORDER BY ts_utc"

        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw EventStoreError.prepare(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }

        var idx: Int32 = 1
        if let s = sinceUtc { sqlite3_bind_int64(stmt, idx, s); idx += 1 }
        if let a = appFilter {
            sqlite3_bind_text(stmt, idx, "%\(a.lowercased())%", -1, SQLITE_TRANSIENT); idx += 1
        }

        var out: [ChordEvent] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            out.append(ChordEvent(
                tsUtc: sqlite3_column_int64(stmt, 0),
                tz: String(cString: sqlite3_column_text(stmt, 1)),
                bundleId: String(cString: sqlite3_column_text(stmt, 2)),
                appName: String(cString: sqlite3_column_text(stmt, 3)),
                chord: String(cString: sqlite3_column_text(stmt, 4))))
        }
        return out
    }
}
