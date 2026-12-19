import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct LibraryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @Query(sort: \DocumentRecord.createdAt, order: .reverse) private var documents: [DocumentRecord]
    // state variables
    @State private var importing = false
    @State private var scanning = false
    @State private var error: String?

    private var accent: Color {
        colorScheme == .dark
            ? Color(red: 0.65, green: 0.76, blue: 0.9)
            : Color(red: 0.14, green: 0.25, blue: 0.4)
    }

    private var accentForeground: Color {
        colorScheme == .dark ? Color(red: 0.08, green: 0.14, blue: 0.23) : .white
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("PlainSign", systemImage: "doc.text")
                            .font(.headline)
                            .foregroundStyle(accent)

                        Text("Documents")
                            .font(.title.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text("Your documents, in one quiet place.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) { importButton; scanButton }
                        VStack(spacing: 10) { importButton; scanButton }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recent documents")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        if documents.isEmpty {
                            VStack(spacing: 6) {
                                Image(systemName: "doc")
                                    .font(.title2)
                                    .foregroundStyle(accent)
                                    .accessibilityHidden(true)
                                Text("No documents")
                                    .font(.headline)
                                Text("Scan or import a PDF to get started.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 16)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(documents) { document in
                                    NavigationLink {
                                        DocumentPreview(id: document.id)
                                    } label: {
                                        documentRow(document)
                                    }
                                    .buttonStyle(.plain)

                                    if document.id != documents.last?.id {
                                        Divider().padding(.leading, 64)
                                    }
                                }
                            }
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                        }
                    }

                    Label("Documents are stored on this device. Device backups may include them.", systemImage: "lock")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: 620, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .tint(accent)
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

    private var importButton: some View {
        Button { importing = true } label: {
            Label("Import PDF", systemImage: "plus")
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.horizontal, 12)
                .foregroundStyle(accentForeground)
                .background(accent, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var scanButton: some View {
        Button { scanning = true } label: {
            Label("Scan", systemImage: "doc.viewfinder")
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.horizontal, 12)
                .foregroundStyle(accent)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color(uiColor: .separator).opacity(0.35))
                }
        }
        .buttonStyle(.plain)
        .disabled(!ScannerView.isSupported)
        .opacity(ScannerView.isSupported ? 1 : 0.5)
        .accessibilityHint(ScannerView.isSupported ? "Scan a paper document." : "Document scanning is not available on this device.")
    }

    private func documentRow(_ document: DocumentRecord) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text")
                .font(.title3)
                .foregroundStyle(accent)
                .frame(width: 40, height: 50)
                .background(accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(document.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(document.createdAt, format: .dateTime.year().month(.abbreviated).day())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(12)
        .contentShape(Rectangle())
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
