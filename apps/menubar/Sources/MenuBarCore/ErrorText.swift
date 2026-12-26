import Foundation

public enum ErrorText {
    static let limit = 300

    public static func scrub(_ text: String, hiding secret: String?) -> String {
        var text = text.filter { !$0.isASCII || $0.isPrintable }
        if let secret, !secret.isEmpty {
            text = text.replacingOccurrences(of: secret, with: "•••")
        }
        text = text.replacingOccurrences(of: #"(?i)bearer\s+\S+"#, with: "Bearer •••", options: .regularExpression)
        return text.count > limit ? String(text.prefix(limit)) + "…" : text
    }
}

private extension Character {
    var isPrintable: Bool { self == "\n" || !(asciiValue.map { $0 < 0x20 || $0 == 0x7F } ?? false) }
}
