import Foundation
import HTTPTypes
import Observation
import OpenAPIRuntime
import OpenAPIURLSession
import OrcaAPI
import OrcaKit

struct Bearer: ClientMiddleware {
    let token: String

    func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: @Sendable (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        var request = request
        request.headerFields[.authorization] = "Bearer \(token)"
        return try await next(request, body, baseURL)
    }
}

public struct AsleepMember: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
}

public enum OrcaError: Error, LocalizedError {
    case status(Int, String)

    public var errorDescription: String? {
        switch self {
        case .status(let status, let body): "orca answered \(status): \(body)"
        }
    }
}

@MainActor
@Observable
public final class Orca {
    public static let defaultEndpoint = "https://orca.scottkey.me"
    private static let endpointKey = "endpoint"

    public private(set) var health: MeshHealth = .unreachable
    public private(set) var problems = 0
    public private(set) var pendingActions = 0
    public private(set) var asleep: [AsleepMember] = []
    public private(set) var lastError: String?

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var endpoint: String {
        get { defaults.string(forKey: Self.endpointKey) ?? Self.defaultEndpoint }
        set { defaults.set(newValue, forKey: Self.endpointKey) }
    }

    public var peacockURL: URL? { URL(string: endpoint) }

    private var client: (any APIProtocol)? {
        guard let url = peacockURL, let token = Keychain.token() else { return nil }
        return Client(serverURL: url, transport: URLSessionTransport(), middlewares: [Bearer(token: token)])
    }

    public func poll() async {
        while !Task.isCancelled {
            await refresh()
            try? await Task.sleep(for: .seconds(30))
        }
    }

    public func refresh() async {
        guard let client else {
            health = .unreachable
            lastError = "Set the orca address and token in Settings."
            return
        }
        let systems = Systems(client: client)
        await systems.load()
        health = MeshHealth(systems.phase)
        problems = MeshHealth.problemCount(systems.phase)
        if case .failed(let message) = systems.phase { lastError = message } else { lastError = nil }
        if case .ok(let ok) = try? await client.systemPowerStatus(body: .json(.init())), let status = try? ok.body.json {
            asleep = status.asleepSystems.map { AsleepMember(id: $0.id, name: $0.hostname) }
        }
        if let data = try? await post("action.list", body: Data("{}".utf8)),
           let list = try? JSONDecoder().decode(ActionList.self, from: data) {
            pendingActions = list.items.count
        }
    }

    public func planWake(_ id: String) async throws -> String {
        let data = try await post("system.power.wake", dryRun: true, body: JSONEncoder().encode(["id": id]))
        let object = try JSONSerialization.jsonObject(with: data)
        let pretty = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
        return String(decoding: pretty, as: UTF8.self)
    }

    public func wake(_ id: String) async throws {
        guard let client else { return }
        switch try await client.systemPowerWake(body: .json(.init(id: id))) {
        case .ok:
            await refresh()
        case .notFound(let refused):
            throw OrcaError.status(404, (try? refused.body.json.error) ?? "")
        case .internalServerError(let failed):
            throw OrcaError.status(500, (try? failed.body.json.error) ?? "")
        case .undocumented(let status, _):
            throw OrcaError.status(status, "")
        }
    }

    private func post(_ verb: String, dryRun: Bool = false, body: Data) async throws -> Data {
        guard let base = peacockURL, let token = Keychain.token() else { throw OrcaError.status(401, "no token") }
        var url = base.appending(path: "api/v1/\(verb)")
        if dryRun { url.append(queryItems: [URLQueryItem(name: "dryRun", value: "true")]) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else { throw OrcaError.status(status, String(decoding: data, as: UTF8.self)) }
        return data
    }
}

private struct ActionList: Decodable {
    struct Item: Decodable {}
    let items: [Item]
}
