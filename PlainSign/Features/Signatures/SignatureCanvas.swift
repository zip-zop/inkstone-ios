import SwiftUI
import PencilKit

// Capture primitive; editor integration is a subsequent milestone.
struct SignatureCanvas: UIViewRepresentable {
    let canvas: PKCanvasView
    func makeUIView(context: Context) -> PKCanvasView {
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvas.backgroundColor = .clear
        return canvas
    }
    func updateUIView(_ view: PKCanvasView, context: Context) {}
}
