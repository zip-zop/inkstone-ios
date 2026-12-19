import SwiftData
import SwiftUI
import Testing
import UIKit
@testable import PlainSign

@MainActor
@Test func emptyLibraryFitsSmallScreen() async throws {
    let container = try ModelContainer(
        for: DocumentRecord.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let host = UIHostingController(rootView: LibraryView().modelContainer(container))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 440))
    window.rootViewController = host
    window.isHidden = false
    defer { window.isHidden = true }

    try await Task.sleep(for: .seconds(1))
    window.layoutIfNeeded()

    func scrollViews(in view: UIView) -> [UIScrollView] {
        let current = (view as? UIScrollView).map { [$0] } ?? []
        return current + view.subviews.flatMap { scrollViews(in: $0) }
    }

    let scroll = try #require(scrollViews(in: window).max { $0.bounds.height < $1.bounds.height })
    #expect(scroll.bounds.height > 0 && scroll.bounds.height <= 440)
    #expect(scroll.contentSize.height > 300)
    #expect(scroll.contentSize.height <= scroll.bounds.height)
}
