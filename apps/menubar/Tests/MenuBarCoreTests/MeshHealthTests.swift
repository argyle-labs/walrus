import Foundation
import MenuBarCore
import Testing

struct MeshHealthTests {
    @Test func coreStatesMap() {
        #expect([.up, .asleep, .busy, .stale, .unreachable].map(MemberHealth.init) == [.healthy, .healthy, .healthy, .stale, .unreachable])
    }

    @Test func allHealthyIsOk() {
        #expect(MeshSummary.summarize([.healthy, .healthy]) == MeshSummary(health: .ok, problems: 0))
    }

    @Test func staleIsWarnAndNotAProblem() {
        #expect(MeshSummary.summarize([.healthy, .stale]) == MeshSummary(health: .warn, problems: 0))
    }

    @Test func noMembersIsWarn() {
        #expect(MeshSummary.summarize([]) == MeshSummary(health: .warn, problems: 0))
    }

    @Test func unreachableMemberIsProblem() {
        #expect(MeshSummary.summarize([.stale, .unreachable, .unreachable]) == MeshSummary(health: .problem, problems: 2))
    }
}

struct ServerAddressTests {
    @Test func acceptsHTTPS() throws {
        #expect(try ServerAddress.parse(" https://orca.scottkey.me ").host() == "orca.scottkey.me")
    }

    @Test func refusesEverythingElse() {
        for entered in ["http://orca.scottkey.me", "orca.scottkey.me", "https://", "https://u:p@orca.scottkey.me", "https://orca.scottkey.me/?x=1"] {
            #expect(throws: ServerAddressError.self) { try ServerAddress.parse(entered) }
        }
    }
}

struct ErrorTextTests {
    @Test func hidesTokenAndCaps() {
        let text = ErrorText.scrub("bad sekrit Bearer abc " + String(repeating: "x", count: 400), hiding: "sekrit")
        #expect(!text.contains("sekrit"))
        #expect(!text.contains("abc"))
        #expect(text.count <= 301)
    }
}
