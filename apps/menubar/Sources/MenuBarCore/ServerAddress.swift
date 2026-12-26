import Foundation

public enum ServerAddressError: Error, Equatable, LocalizedError {
    case notHTTPS(String)

    public var errorDescription: String? {
        switch self {
        case .notHTTPS(let entered):
            "“\(entered)” is not an https address. Enter one like https://orca.scottkey.me."
        }
    }
}

public enum ServerAddress {
    public static func parse(_ entered: String) throws -> URL {
        let trimmed = entered.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme?.lowercased() == "https", url.host()?.isEmpty == false,
              url.user() == nil, url.password() == nil, url.query() == nil, url.fragment() == nil else {
            throw ServerAddressError.notHTTPS(trimmed)
        }
        return url
    }
}
