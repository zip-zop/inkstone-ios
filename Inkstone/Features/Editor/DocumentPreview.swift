import SwiftUI
import PDFKit

struct DocumentPreview: UIViewRepresentable {
    let id: UUID
    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        if let url = try? DocumentStore.url(for: id) { view.document = PDFDocument(url: url) }
        return view
    }
    func updateUIView(_ view: PDFView, context: Context) {}
}
