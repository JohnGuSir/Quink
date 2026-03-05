import Foundation

class PersistenceService {
    static let shared = PersistenceService()

    private let fileManager = FileManager.default
    private let recordsFileName = "records.json"

    private var appSupportDir: URL {
        let dir = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("MyWisprFlow", isDirectory: true)
        try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    var audioDir: URL {
        let dir = appSupportDir.appendingPathComponent("audio", isDirectory: true)
        try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private var recordsFileURL: URL {
        appSupportDir.appendingPathComponent(recordsFileName)
    }

    func loadRecords() -> [Record] {
        guard fileManager.fileExists(atPath: recordsFileURL.path) else { return [] }
        do {
            let data = try Data(contentsOf: recordsFileURL)
            return try JSONDecoder().decode([Record].self, from: data)
        } catch {
            print("[Persistence] Failed to load records: \(error)")
            return []
        }
    }

    func saveRecords(_ records: [Record]) {
        do {
            let data = try JSONEncoder().encode(records)
            try data.write(to: recordsFileURL, options: .atomic)
        } catch {
            print("[Persistence] Failed to save records: \(error)")
        }
    }

    func audioFilePath(for id: UUID) -> URL {
        audioDir.appendingPathComponent("\(id.uuidString).m4a")
    }

    func deleteAudioFile(for record: Record) {
        if let path = record.audioFilePath {
            try? fileManager.removeItem(atPath: path)
        }
    }

    func clearAllData() {
        try? fileManager.removeItem(at: recordsFileURL)
        try? fileManager.removeItem(at: audioDir)
        try? fileManager.createDirectory(at: audioDir, withIntermediateDirectories: true)
    }

    func storageSize() -> String {
        var totalSize: Int64 = 0
        if let enumerator = fileManager.enumerator(at: appSupportDir, includingPropertiesForKeys: [.fileSizeKey]) {
            for case let fileURL as URL in enumerator {
                if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                    totalSize += Int64(size)
                }
            }
        }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: totalSize)
    }
}
