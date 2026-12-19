import SwiftUI
import SwiftData

@main
struct PlainSignApp: App {
    var body: some Scene {
        WindowGroup { LibraryView() }
            .modelContainer(for: DocumentRecord.self)
    }
}
