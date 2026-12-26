import OrcaKit

public enum MeshHealth: Equatable, Sendable {
    case ok
    case warn
    case problem
    case unreachable

    public init(_ phase: Systems.Phase) {
        switch phase {
        case .loading, .failed:
            self = .unreachable
        case .loaded(let rows):
            let states = rows.map(\.state)
            if states.contains("down") {
                self = .problem
            } else if states.allSatisfy({ $0 == "up" }) {
                self = .ok
            } else {
                self = .warn
            }
        }
    }

    public static func problemCount(_ phase: Systems.Phase) -> Int {
        guard case .loaded(let rows) = phase else { return 0 }
        return rows.filter { $0.state != "up" }.count
    }
}
