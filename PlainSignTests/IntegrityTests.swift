import Foundation
import Testing
@testable import PlainSign

@Test func knownSHA256() {
    #expect(DocumentStore.digest(Data("abc".utf8)) == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
}
@Test func changedBytesChangeDigest() {
    #expect(DocumentStore.digest(Data("a".utf8)) != DocumentStore.digest(Data("b".utf8)))
}
