import Foundation

/// Édition de développement (identifiant « ….dev », `DEV=1 ./build.sh`) : elle tourne à côté de l'appli installée sans
/// toucher à ses données, ne se met pas à jour et ne s'ouvre pas avec la session.
public enum Edition {
    public static let isDev = isDevelopment(Bundle.main.bundleIdentifier)
    /// Dossier de l'appli dans ~/Library/Application Support.
    public static let dataFolder = folder(dev: isDev)

    static func isDevelopment(_ bundleID: String?) -> Bool { bundleID?.hasSuffix(".dev") == true }
    static func folder(dev: Bool) -> String { dev ? "hdCLEANER DEV" : "hdCLEANER" }
}
