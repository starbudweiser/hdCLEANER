import AppKit
import HdCleanerCore
import OSLog
import ServiceManagement
import SwiftUI

enum Brand {
    /// Violet du logo, assombri en thème clair pour rester lisible sur le fond sable (3:1 au moins).
    static let nsColor = NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .aqua
            ? NSColor(srgbRed: 0x7C / 255, green: 0x3A / 255, blue: 0xED / 255, alpha: 1)
            : NSColor(srgbRed: 0xA7 / 255, green: 0x8B / 255, blue: 0xFA / 255, alpha: 1)
    }
    static let color = Color(nsColor)
}

/// Haut de la fenêtre principale : un bandeau de 52 px (`TitleBand`) remplace la barre de titre, avec les boutons de fenêtre,
/// le nom de l'appli et les actions de la page sur un même axe (maquette `maquettes/barre-de-titre.html`, « Mix 2 »). Les boutons sont calés à la
/// main : sous macOS 27, la barre d'outils vide du modèle Socle recouvre le contenu SwiftUI (modèle : mPASTE).
@MainActor
enum WindowChrome {
    static let barHeight: CGFloat = 52
    /// Distance entre le bord gauche de la fenêtre et le nom de l'appli.
    static let nameX: CGFloat = 104
    /// 28 px dans le bandeau de 52 : 12 px d'air au-dessus et au-dessous.
    static let buttonHeight: CGFloat = 28

    static func apply(_ window: NSWindow) {
        window.styleMask.insert(.fullSizeContentView)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden // le titre reste défini (Mission Control, menu Fenêtre)
        window.titlebarSeparatorStyle = .none
        watch(window)
    }

    /// Un changement de thème ou de titre remet la barre à 32 px sans prévenir le délégué, boutons à cheval sur le
    /// haut de la fenêtre : on surveille le cadre de la barre et on les replace.
    private static func watch(_ window: NSWindow) {
        guard let container = window.standardWindowButton(.closeButton)?.superview?.superview else { return }
        container.postsFrameChangedNotifications = true
        NotificationCenter.default.addObserver(forName: NSView.frameDidChangeNotification, object: container, queue: nil) { [weak window, weak container] _ in
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    if let window, let container, abs(container.frame.height - barHeight) > 0.5 { placeButtons(window) }
                }
            }
        }
    }

    /// macOS replace les boutons à chaque redimensionnement ou changement de focus : à rappeler après chacun.
    static func placeButtons(_ window: NSWindow) {
        guard !window.styleMask.contains(.fullScreen), let close = window.standardWindowButton(.closeButton),
              let container = close.superview?.superview else { return }
        container.frame = NSRect(x: 0, y: window.frame.height - barHeight, width: window.frame.width, height: barHeight)
        close.superview?.frame = container.bounds
        for (i, kind) in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton].enumerated() {
            guard let button = window.standardWindowButton(kind) else { continue }
            button.setFrameOrigin(NSPoint(x: 20 + CGFloat(i) * 23, y: (barHeight - button.frame.height) / 2))
        }
    }
}

enum Log {
    static let app = Logger(subsystem: "com.stephan.hdcleaner", category: "app")
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let model = AppModel()
    private var window: NSWindow?
    private var status: MonitorStatus?
    /// Lancé par l'agent de connexion : surveillance seule, sans fenêtre.
    private let background = CommandLine.arguments.contains("--monitor")

    func applicationDidFinishLaunching(_ notification: Notification) {
        Socle.brand("hdCLEANER", color: Brand.color)
        Socle.apply(model.socleTheme)
        NSApp.mainMenu = makeMenu()
        status = MonitorStatus(model: model, open: { [weak self] in self?.showWindow() })
        model.startMonitoring()
        model.applyWatcher()
        if !Edition.isDev { model.updater.start() }
        model.timeline.start()
        model.security.start(realtime: model.settings.realtimeProtection)
        DistributedNotificationCenter.default().addObserver(forName: SingleInstance.showWindow, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.showWindow() }
        }
        model.onIconModeChange = { [weak self] in self?.applyDockPolicy() }
        if background {
            NSApp.setActivationPolicy(model.staysInDock ? .regular : .accessory)
        } else {
            startSplash()
            NSApp.setActivationPolicy(.regular)
            showWindow()
        }
    }

    /// Splash Socle (4 s, fenêtre à t = 2 s) à chaque lancement avec fenêtre ; pas pour l'agent de connexion ni pour les essais silencieux.
    private func startSplash() {
        #if HDCLEANER_SELFTEST
        if ProcessInfo.processInfo.environment["HDCLEANER_QUIET"] != nil { return }
        #endif
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        Splash.shared.start(Splash.Config(title: "hdCLEANER", accentLetters: 2, subtitle: L("splash.subtitle"), footer: version.isEmpty ? "" : "v" + version,
                                          iconView: AnyView(AnimatedDiskMark()), accent: Brand.color))
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        !model.keepsRunningWithoutWindow
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag { showWindow() }
        return true
    }

    func windowDidResize(_ notification: Notification) {
        guard let w = notification.object as? NSWindow else { return }
        WindowChrome.placeButtons(w)
        if !w.inLiveResize { WindowSize.save(w) }
    }

    func windowDidBecomeKey(_ notification: Notification) { placeButtons(notification) }
    func windowDidResignKey(_ notification: Notification) { placeButtons(notification) }
    func windowDidExitFullScreen(_ notification: Notification) { placeButtons(notification) }

    private func placeButtons(_ notification: Notification) {
        if let w = notification.object as? NSWindow { WindowChrome.placeButtons(w) }
    }

    func windowDidEndLiveResize(_ notification: Notification) {
        if let w = notification.object as? NSWindow { WindowSize.save(w) }
    }

    func windowWillClose(_ notification: Notification) {
        if let w = notification.object as? NSWindow { WindowSize.save(w) }
        if model.keepsRunningWithoutWindow && !model.staysInDock { NSApp.setActivationPolicy(.accessory) } // plus d'icône dans le Dock sans fenêtre
    }

    /// Applique le choix d'icône : Dock gardé en permanence, ou seulement tant que la fenêtre est ouverte.
    private func applyDockPolicy() {
        #if HDCLEANER_SELFTEST
        if ProcessInfo.processInfo.environment["HDCLEANER_QUIET"] != nil { return }
        #endif
        NSApp.setActivationPolicy(model.staysInDock || window?.isVisible == true ? .regular : .accessory)
    }

    private func showWindow() {
        #if HDCLEANER_SELFTEST
        let quiet = ProcessInfo.processInfo.environment["HDCLEANER_QUIET"] != nil // essai : fenêtre derrière les autres, sans prendre le focus
        #else
        let quiet = false
        #endif
        NSApp.setActivationPolicy(quiet ? .accessory : .regular)
        if window == nil {
            let hosting = NSHostingController(rootView: MainView().environmentObject(model).splashGated())
            let w = NSWindow(contentViewController: hosting)
            w.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            w.title = "hdCLEANER"
            WindowChrome.apply(w)
            w.contentMinSize = WindowSize.minimum
            w.setContentSize(WindowSize.loaded())
            w.isReleasedWhenClosed = false
            w.delegate = self
            w.socleCenter()
            window = w
        }
        if quiet { window?.orderBack(nil) } else { window?.present() }
        DispatchQueue.main.async { [weak self] in // après la première mise en page d'AppKit
            if let w = self?.window { WindowChrome.placeButtons(w) }
        }
    }

    private func makeMenu() -> NSMenu {
        let bar = NSMenu()
        func submenu(_ title: String) -> NSMenu {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            let menu = NSMenu(title: title)
            item.submenu = menu
            bar.addItem(item)
            return menu
        }
        func add(_ menu: NSMenu, _ title: String, _ action: Selector, _ key: String = "", target: AnyObject? = nil) {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
            item.target = target
            menu.addItem(item)
        }
        let app = submenu("hdCLEANER")
        add(app, L("about.menu"), #selector(openAbout), target: self)
        if !Edition.isDev { add(app, L("menu.checkUpdates"), #selector(checkUpdates), target: self) }
        app.addItem(.separator())
        add(app, L("menu.settings"), #selector(openSettings), ",", target: self)
        app.addItem(.separator())
        add(app, L("menu.hide"), #selector(NSApplication.hide(_:)), "h")
        add(app, L("menu.quit"), #selector(NSApplication.terminate(_:)), "q")
        let window = submenu(L("menu.window"))
        add(window, L("menu.minimize"), #selector(NSWindow.performMiniaturize(_:)), "m")
        add(window, L("menu.close"), #selector(NSWindow.performClose(_:)), "w")
        NSApp.windowsMenu = window
        return bar
    }

    @objc private func openAbout() { About.show() }
    @objc private func checkUpdates() { model.updater.checkNow(); SettingsWindow.show(model: model, tab: .updates) }
    @objc private func openSettings() { SettingsWindow.show(model: model) }
}

/// Taille de la fenêtre principale : retenue d'un lancement à l'autre ; la position, elle, est recalculée (centrée) à chaque lancement.
enum WindowSize {
    static let minimum = NSSize(width: 980, height: 600)
    static let fallback = NSSize(width: 1080, height: 680)
    private static let key = "windowSize"

    static func loaded() -> NSSize {
        guard let text = UserDefaults.standard.string(forKey: key) else { return fallback }
        let parts = text.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 2 else { return fallback }
        let screen = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame.size ?? NSSize(width: 4000, height: 3000)
        // Jamais plus petite que le minimum, jamais plus grande que l'écran (écran changé depuis).
        return NSSize(width: min(max(parts[0], minimum.width), max(screen.width, minimum.width)), height: min(max(parts[1], minimum.height), max(screen.height, minimum.height)))
    }

    /// Pas en plein écran ni zoomée : ces tailles-là ne sont pas un choix de l'utilisateur.
    @MainActor static func save(_ window: NSWindow) {
        guard !window.styleMask.contains(.fullScreen), !window.isZoomed else { return }
        let size = window.contentRect(forFrameRect: window.frame).size
        UserDefaults.standard.set("\(Int(size.width)),\(Int(size.height))", forKey: key)
    }
}

/// Zones vides du bandeau du haut : elles déplacent la fenêtre (double-clic : agrandir), comme une barre de titre.
struct WindowDragArea: NSViewRepresentable {
    final class Handle: NSView {
        override func mouseDown(with event: NSEvent) {
            if event.clickCount == 2 { window?.performZoom(nil) } else { window?.performDrag(with: event) }
        }
    }

    func makeNSView(context: Context) -> NSView { Handle() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

/// Bandeau du haut : nom de l'appli à droite des boutons de fenêtre, actions de la page au bout.
struct TitleBand<Actions: View>: View {
    @ViewBuilder let actions: Actions

    var body: some View {
        HStack(spacing: Socle.M.space3) {
            Text(branded: Edition.isDev ? "hdCLEANER DEV" : "hdCLEANER").font(.system(size: 15, weight: .bold)).foregroundStyle(Socle.C.textStrong)
                .allowsHitTesting(false)
            Spacer(minLength: Socle.M.space3).allowsHitTesting(false)
            HStack(spacing: Socle.M.space2) { actions }.fixedSize()
        }
        .padding(.leading, WindowChrome.nameX)
        .padding(.trailing, Socle.M.space3)
        .frame(maxWidth: .infinity, minHeight: WindowChrome.barHeight, maxHeight: WindowChrome.barHeight)
        .background(WindowDragArea())
        .background(Socle.C.surfaceRaised)
        .overlay(alignment: .bottom) { Rectangle().fill(Socle.C.border).frame(height: 1).allowsHitTesting(false) }
    }
}

/// Icône de barre de menus, visible seulement quand la surveillance est active.
@MainActor
final class MonitorStatus: NSObject {
    private let model: AppModel
    private let open: () -> Void
    private var item: NSStatusItem?
    private var header: NSMenuItem?
    private var menu: NSMenu?
    private var tip = ""

    init(model: AppModel, open: @escaping () -> Void) {
        self.model = model
        self.open = open
        super.init()
        model.onMonitorChange = { [weak self] in self?.render() }
        render()
    }

    private func render() {
        guard model.showsStatusItem else {
            if let item { NSStatusBar.system.removeStatusItem(item) }
            item = nil
            menu = nil
            return
        }
        if item == nil {
            let new = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
            let menu = NSMenu()
            let head = NSMenuItem(title: "", action: nil, keyEquivalent: "") // nom du disque surveillé et son espace libre
            head.isEnabled = false
            menu.addItem(head)
            header = head
            menu.addItem(.separator())
            let entry = NSMenuItem(title: L("menu.open"), action: #selector(openWindow), keyEquivalent: "")
            entry.target = self
            menu.addItem(entry)
            let removal = NSMenuItem(title: L("menu.uninstall"), action: #selector(openUninstall), keyEquivalent: "")
            removal.target = self
            menu.addItem(removal)
            menu.addItem(.separator())
            let prefs = NSMenuItem(title: L("menu.settings"), action: #selector(openSettings), keyEquivalent: "")
            prefs.target = self
            menu.addItem(prefs)
            let about = NSMenuItem(title: L("about.menu"), action: #selector(openAbout), keyEquivalent: "")
            about.target = self
            menu.addItem(about)
            let upd = NSMenuItem(title: L("menu.checkUpdates"), action: #selector(checkUpdates), keyEquivalent: "")
            upd.target = self
            if !Edition.isDev { menu.addItem(upd) }
            menu.addItem(NSMenuItem(title: L("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: ""))
            // Menu ouvert à la main, ancré sur le bouton : le menu attaché à l'item s'ouvrait parfois loin de l'icône (plusieurs écrans).
            self.menu = menu
            new.button?.target = self
            new.button?.action = #selector(showMenu(_:))
            new.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
            item = new
        }
        guard let button = item?.button else { return }
        // Ne jamais imposer button.appearance : macOS choisit lui-même (VibrantDark / VibrantLight selon la barre, quel que
        // soit le thème de l'appli). Une apparence forcée donnait une icône et un texte noirs sur barre sombre.
        let symbol = NSImage(systemSymbolName: "internaldrive", accessibilityDescription: nil)
        symbol?.isTemplate = !model.belowThreshold
        button.image = symbol
        button.contentTintColor = model.belowThreshold ? .systemRed : nil
        button.imagePosition = .imageLeading
        button.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        guard model.settings.monitorEnabled || model.watching else { // démarrage à l'ouverture de session seul : icône simple
            button.image = NSImage(systemSymbolName: "internaldrive", accessibilityDescription: nil)
            button.image?.isTemplate = true
            button.title = ""
            setTip(button, "hdCLEANER")
            header?.title = "hdCLEANER"
            return
        }
        guard model.settings.monitorEnabled else { // surveillance des fichiers invisibles seule : une icône sans disque
            button.image = NSImage(systemSymbolName: "eye", accessibilityDescription: nil)
            button.image?.isTemplate = true
            button.title = ""
            let text = L("watch.tooltip", model.settings.watchedFolders.count) + (model.invisibles.watchRemoved > 0 ? " · " + L("watch.removed", model.invisibles.watchRemoved) : "")
            setTip(button, text)
            header?.title = text
            return
        }
        guard let disk = model.monitoredDisk else { // volume démonté : on le dit au lieu d'afficher le disque de démarrage
            let name = URL(fileURLWithPath: model.settings.monitoredVolume).lastPathComponent
            button.title = "\(name) –"
            setTip(button, L("status.missing", name))
            header?.title = L("status.missing", name)
            return
        }
        let text = L("status.tooltip", disk.name, SizeFormat.text(disk.available))
        button.title = "\(disk.name)  \(SizeFormat.text(disk.available))"
        setTip(button, text)
        header?.title = text
    }

    /// Pas d'info-bulle système sur l'icône : macOS la laissait affichée et elle suivait le pointeur dans les autres applis.
    /// Le même texte est dans l'en-tête du menu et dans le titre de l'icône.
    private func setTip(_ button: NSStatusBarButton, _ text: String) {
        tip = text
        button.toolTip = nil
    }

    @objc private func showMenu(_ sender: NSStatusBarButton) {
        guard let menu else { return }
        item?.socleShow(menu)   // Socle : menu placé selon l'écran de l'icône (plusieurs écrans)
    }

    @objc private func openWindow() { open() }
    @objc private func openUninstall() { UninstallBox.show(model: model) }
    @objc private func openAbout() { About.show() }
    @objc private func checkUpdates() { model.updater.checkNow() }
    @objc private func openSettings() { SettingsWindow.show(model: model) }
}

/// Surveillance dès l'ouverture de session : agent lancé avec `--monitor`, donc sans fenêtre.
@MainActor
enum LoginAgent {
    private static let service = SMAppService.agent(plistName: "com.stephan.hdcleaner.monitor.plist")

    static var enabled: Bool { service.status == .enabled }

    static func set(_ on: Bool) -> Bool {
        guard !Edition.isDev else { return false }
        do {
            if on { try service.register() } else { try service.unregister() }
            return true
        } catch {
            Log.app.error("Agent de connexion : \(error.localizedDescription, privacy: .public)")
            return false
        }
    }
}
