import Foundation
import CryptoKit
import PDFKit

enum DocumentStore {
    enum Failure: Error { case invalidPDF }
    static func digest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
    static func url(for id: UUID) throws -> URL {
        let root = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("Documents", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root.appendingPathComponent(id.uuidString).appendingPathExtension("pdf")
    }
    @MainActor static func save(_ data: Data, name: String) throws -> DocumentRecord {
        guard let pdf = PDFDocument(data: data), !pdf.isLocked, pdf.pageCount > 0 else { throw Failure.invalidPDF }
        let id = UUID()
        try data.write(to: url(for: id), options: [.atomic, .completeFileProtection])
        return DocumentRecord(id: id, name: name, originalHash: digest(data))
    }
}
