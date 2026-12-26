import MenuBarCore
import OrcaKit
import Testing

@MainActor
struct MeshHealthTests {
    private func loaded(_ states: String...) -> Systems.Phase {
        .loaded(states.enumerated().map { SystemRow(id: "\($0.offset)", name: "m\($0.offset)", state: $0.element) })
    }

    @Test func allUpIsOk() {
        #expect(MeshHealth(loaded("up", "up")) == .ok)
        #expect(MeshHealth.problemCount(loaded("up", "up")) == 0)
    }

    @Test func unknownOrStaleIsWarn() {
        #expect(MeshHealth(loaded("up", "unknown")) == .warn)
        #expect(MeshHealth(loaded("up", "pairing")) == .warn)
    }

    @Test func anyDownIsProblem() {
        #expect(MeshHealth(loaded("up", "unknown", "down")) == .problem)
        #expect(MeshHealth.problemCount(loaded("up", "unknown", "down")) == 2)
    }

    @Test func failedOrLoadingIsUnreachable() {
        #expect(MeshHealth(.failed("x")) == .unreachable)
        #expect(MeshHealth(.loading) == .unreachable)
    }
}
