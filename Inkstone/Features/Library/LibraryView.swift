import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct LibraryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DocumentRecord.createdAt, order: .reverse) private var documents: [DocumentRecord]
    @State private var importing = false
    @State private var scanning = false
    @State private var error: String?
    var body: some View {
        NavigationStack {
            List(documents) { document in
                NavigationLink(document.name) { DocumentPreview(id: document.id) }
            }
            .overlay { if documents.isEmpty { ContentUnavailableView("No documents", systemImage: "doc", description: Text("Scan or import a PDF to get started.")) } }
            .navigationTitle("Inkstone")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Scan", systemImage: "doc.viewfinder") { scanning = true }.disabled(!ScannerView.isSupported)
                    Button("Import", systemImage: "plus") { importing = true }
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf]) { result in
                do {
                    let url = try result.get()
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    try ingest(Data(contentsOf: url), name: url.lastPathComponent)
                } catch { self.error = error.localizedDescription }
            }
            .sheet(isPresented: $scanning) {
                ScannerView { result in
                    scanning = false
                    do { try ingest(result.get(), name: "Scanned document.pdf") }
                    catch { self.error = error.localizedDescription }
                } cancel: { scanning = false }
            }
            .alert("Document error", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) { Button("OK") { error = nil } } message: { Text(error ?? "") }
        }
    }
    private func ingest(_ data: Data, name: String) throws {
        let record = try DocumentStore.save(data, name: name)
        context.insert(record)
        do { try context.save() } catch {
            context.rollback()
            try? FileManager.default.removeItem(at: DocumentStore.url(for: record.id))
            throw error
        }
    }
}
