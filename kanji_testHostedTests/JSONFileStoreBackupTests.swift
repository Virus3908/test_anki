import Foundation
import XCTest
@testable import kanji_test

@MainActor
final class JSONFileStoreBackupTests: XCTestCase {
    func testBackupTracksLastSuccessfulSaveAcrossReloadAndRestore() async throws {
        let directory = "backup-tests-" + UUID().uuidString
        let root = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                               appropriateFor: nil, create: true)
            .appendingPathComponent(directory, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("reviews.json")
        let backup = url.appendingPathExtension("backup")
        let initial = JSONFileStore(subdirectory: directory, filename: url.lastPathComponent, emptyValue: [Int]())
        try await initial.save([1])
        let first = try Data(contentsOf: url)
        XCTAssertEqual(try Data(contentsOf: backup), first)

        let store = JSONFileStore(subdirectory: directory, filename: url.lastPathComponent, emptyValue: [Int]())
        try await store.save([2])
        XCTAssertEqual(try Data(contentsOf: backup), first)
        let second = try Data(contentsOf: url)
        try await store.save([3])
        XCTAssertEqual(try Data(contentsOf: backup), second)

        let restored = try await store.restoreBackup()
        XCTAssertEqual(restored, [2])
        let restoredData = try Data(contentsOf: url)
        try await store.save([4])
        XCTAssertEqual(try Data(contentsOf: backup), restoredData)
    }
}
