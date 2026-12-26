import OrcaAPI

public enum MeshHealth: Equatable, Sendable {
    case ok
    case warn
    case problem
    case unreachable
}

public enum MemberHealth: Equatable, Sendable {
    case healthy
    case stale
    case unreachable

    public init(_ state: Components.Schemas.SystemState) {
        switch state {
        case .up, .asleep, .busy: self = .healthy
        case .stale: self = .stale
        case .unreachable: self = .unreachable
        }
    }

    public static func members(_ roster: Components.Schemas.MeshInstancesOutput) -> [MemberHealth] {
        roster.members.map { ($0.state?.value1).map(MemberHealth.init) ?? .stale } + roster.stale.map { _ in .stale }
    }
}

public struct MeshSummary: Equatable, Sendable {
    public let health: MeshHealth
    public let problems: Int

    public init(health: MeshHealth, problems: Int) {
        self.health = health
        self.problems = problems
    }

    // Stopgap until orca answers one mesh-level state and problem count; delete when it does.
    public static func summarize(_ members: [MemberHealth]) -> MeshSummary {
        let problems = members.filter { $0 == .unreachable }.count
        let health: MeshHealth = if problems > 0 {
            .problem
        } else if members.isEmpty {
            .warn
        } else if members.contains(.stale) {
            .warn
        } else {
            .ok
        }
        return MeshSummary(health: health, problems: problems)
    }

    public static let unreachable = MeshSummary(health: .unreachable, problems: 0)
}
