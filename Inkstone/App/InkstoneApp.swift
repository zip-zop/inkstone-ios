import SwiftUI
import SwiftData

@main
struct InkstoneApp: App {
    var body: some Scene {
        WindowGroup { LibraryView() }
            .modelContainer(for: DocumentRecord.self)
    }
}
