import Foundation

/// Selected at build time by `WALRUS_VARIANT=dev`, so the installed app and a dev build never share a token or settings.
public enum Variant {
    #if WALRUS_DEV
    public static let isDev = true
    public static let bundleID = "me.scottkey.walrus.menubar.dev"
    #else
    public static let isDev = false
    public static let bundleID = "me.scottkey.walrus.menubar"
    #endif

    public static var keychainService: String { bundleID }
    public static var defaults: UserDefaults { UserDefaults(suiteName: bundleID) ?? .standard }
}
