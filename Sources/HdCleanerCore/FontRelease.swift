import CoreText
import Foundation

/// Désactivation CoreText avant qu'un fichier de police disparaisse : sans elle, Mail et les apps WebKit
/// peuvent afficher des « ? ». Le diagnostic et la réparation des polices sont dans mFONTS.
public enum FontRelease {
    /// Polices actives visées par un retrait : le fichier lui-même, ou celles que contient le dossier.
    /// La liste vient de CoreText : aucun parcours du disque, même pour un gros cache. Jamais une police de macOS.
    public static func active(under url: URL, paths: [String] = availablePaths()) -> [URL] {
        let root = url.path
        return paths.filter { ($0 == root || $0.hasPrefix(root + "/")) && !$0.hasPrefix("/System/") }.map { URL(fileURLWithPath: $0) }
    }

    public static func availablePaths() -> [String] { (CTFontManagerCopyAvailableFontURLs() as? [URL] ?? []).map(\.path) }

    /// Sans effet pour une police non enregistrée (dossiers Fonts, déjà désactivée).
    public static func prepareRemoval(_ url: URL) {
        for file in active(under: url) {
            for scope in [CTFontManagerScope.persistent, .session] where CTFontManagerUnregisterFontsForURL(file as CFURL, scope, nil) { break }
        }
    }

    /// Mise à la Corbeille qui désactive d'abord les polices concernées.
    public static func trash(_ url: URL) throws {
        prepareRemoval(url)
        try FileManager.default.trashItem(at: url, resultingItemURL: nil)
    }
}
