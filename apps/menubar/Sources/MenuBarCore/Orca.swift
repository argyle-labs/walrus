import Foundation
import HTTPTypes
import Observation
import OpenAPIRuntime
import OpenAPIURLSession
import OrcaAPI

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

public enum MenuBarError: Error, LocalizedError {
    case notConfigured
    case noAddress
    case answered(verb: String, status: Int, message: String?)
    case unexpected(verb: String)

    public var errorDescription: String? {
        switch self {
        case .notConfigured:
            "Add an orca API token in Settings. Mint one on that orca with `orca auth token create`."
        case .noAddress:
            "Add this orca's https API address in Settings."
        case .answered(let verb, let status, let message):
            "\(verb) failed (\(status))\(message.map { ": \($0)" } ?? ".")"
        case .unexpected(let verb):
            "\(verb) answered in a shape this app does not understand. Update the app."
        }
    }
}

@MainActor
@Observable
public final class Orca {
    private static let requestTimeout: TimeInterval = 10

    public private(set) var health: MeshHealth = .unreachable
    public private(set) var problems = 0
    public private(set) var pendingActions = 0
    public private(set) var errors: [String] = []
    public private(set) var hasToken = false

    public let profile: Profile
    private let defaults: UserDefaults
    private var connection: (client: any APIProtocol, token: String)?
    private var refreshTask: Task<Void, Never>?
    private var pollTask: Task<Void, Never>?

    public init(profile: Profile, defaults: UserDefaults = Variant.defaults) {
        self.profile = profile
        self.defaults = defaults
        hasToken = (try? Keychain.token(account: profile.keychainAccount)) != nil
    }

    public var apiAddress: String { defaults.string(forKey: profile.apiKey) ?? profile.defaultEndpoint ?? "" }
    public var peacockAddress: String { defaults.string(forKey: profile.peacockKey) ?? apiAddress }
    public var apiBase: URL? { try? ServerAddress.parse(apiAddress) }
    public var peacockURL: URL? { try? ServerAddress.parse(peacockAddress) }

    public func save(api: String, peacock: String, token: String) throws {
        guard let entered = api.isEmpty ? profile.defaultEndpoint : api else { throw MenuBarError.noAddress }
        let apiURL = try ServerAddress.parse(entered)
        let peacockURL = try peacock.isEmpty ? apiURL : ServerAddress.parse(peacock)
        if !token.isEmpty {
            try Keychain.setToken(token, account: profile.keychainAccount)
            hasToken = true
        }
        defaults.set(apiURL.absoluteString, forKey: profile.apiKey)
        defaults.set(peacockURL.absoluteString, forKey: profile.peacockKey)
        connection = nil
        refresh()
    }

    public func start() {
        guard pollTask == nil else { return }
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                self.refresh()
                try? await Task.sleep(for: .seconds(30))
            }
        }
    }

    public func refresh() {
        refreshTask?.cancel()
        refreshTask = Task { await load() }
    }

    private func connect() throws -> (client: any APIProtocol, token: String) {
        if let connection { return connection }
        guard !apiAddress.isEmpty else { throw MenuBarError.noAddress }
        let base = try ServerAddress.parse(apiAddress)
        guard let token = try Keychain.token(account: profile.keychainAccount) else { throw MenuBarError.notConfigured }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = Self.requestTimeout
        configuration.timeoutIntervalForResource = Self.requestTimeout * 3
        let transport = URLSessionTransport(configuration: .init(session: URLSession(configuration: configuration)))
        let made = (client: Client(serverURL: base, transport: transport, middlewares: [Bearer(token: token)]) as any APIProtocol, token: token)
        connection = made
        return made
    }

    public func message(_ error: any Error) -> String {
        ErrorText.scrub(error.localizedDescription, hiding: connection?.token)
    }

    private func load() async {
        let client: any APIProtocol
        do {
            client = try connect().client
        } catch {
            apply(MeshSummary.unreachable, pending: 0, errors: [message(error)])
            return
        }
        async let summary = Result(catching: { try await self.meshSummary(client) })
        async let pending = Result(catching: { try await self.pendingCount(client) })
        let (s, p) = await (summary, pending)
        guard !Task.isCancelled else { return }
        let failures = [s.failure, p.failure].compactMap { $0.map(message) }
        apply((try? s.get()) ?? .unreachable, pending: (try? p.get()) ?? 0, errors: failures)
    }

    private func apply(_ summary: MeshSummary, pending: Int, errors: [String]) {
        health = summary.health
        problems = summary.problems
        pendingActions = pending
        self.errors = errors
    }

    private func meshSummary(_ client: any APIProtocol) async throws -> MeshSummary {
        let verb = "system.list"
        switch try await client.systemList(body: .json(.init(instances: true))) {
        case .ok(let ok):
            guard let roster = try ok.body.json.value2 else { throw MenuBarError.unexpected(verb: verb) }
            return MeshSummary.summarize(MemberHealth.members(roster))
        case .notFound(let failed): throw MenuBarError.answered(verb: verb, status: 404, message: try? failed.body.json.error)
        case .internalServerError(let failed): throw MenuBarError.answered(verb: verb, status: 500, message: try? failed.body.json.error)
        case .undocumented(let status, _): throw MenuBarError.answered(verb: verb, status: status, message: nil)
        }
    }

    private func pendingCount(_ client: any APIProtocol) async throws -> Int {
        let verb = "action.list"
        switch try await client.actionList(body: .json(.init())) {
        case .ok(let ok): return try ok.body.json.items.count
        case .notFound(let failed): throw MenuBarError.answered(verb: verb, status: 404, message: try? failed.body.json.error)
        case .internalServerError(let failed): throw MenuBarError.answered(verb: verb, status: 500, message: try? failed.body.json.error)
        case .undocumented(let status, _): throw MenuBarError.answered(verb: verb, status: status, message: nil)
        }
    }
}

private extension Result where Failure == any Error {
    init(catching body: () async throws -> Success) async {
        do { self = .success(try await body()) } catch { self = .failure(error) }
    }

    var failure: (any Error)? {
        if case .failure(let error) = self { error } else { nil }
    }
}
