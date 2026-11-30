import AppKit
import HdCleanerCore
import SwiftUI
import UniformTypeIdentifiers

// Petite boîte ouverte depuis le menu de la barre : on y dépose une appli, puis la désinstallation suit le même
// parcours que dans la fenêtre principale (liste à cocher, confirmation). Maquette : maquettes/desinstaller-menu.html.

@MainActor
enum UninstallBox {
    private static var window: NSPanel?
    private static var box: UninstallBoxModel?

    static func show(model: AppModel) {
        if window == nil {
            let box = UninstallBoxModel(model: model)
            let hosting = NSHostingController(rootView: UninstallBoxView(box: box, close: { window?.close() }).environmentObject(model))
            hosting.sizingOptions = .preferredContentSize
            let panel = NSPanel(contentViewController: hosting)
            panel.styleMask = [.titled, .closable]
            panel.title = L("box.title")
            panel.level = .floating // reste visible pendant qu'on va chercher l'appli dans le Finder
            panel.hidesOnDeactivate = false
            panel.isReleasedWhenClosed = false
            window = panel
            self.box = box
        }
        guard let window else { return }
        if !window.isVisible {
            box?.reset()
            if let view = window.contentViewController?.view { window.setContentSize(view.fittingSize) }
            window.socleCenter()
        }
        #if HDCLEANER_SELFTEST
        if ProcessInfo.processInfo.environment["HDCLEANER_QUIET"] != nil { window.orderBack(nil); return }
        #endif
        window.present()
    }

    #if HDCLEANER_SELFTEST
    static var testing: (window: NSPanel, box: UninstallBoxModel)? {
        guard let window, let box else { return nil }
        return (window, box)
    }
    #endif
}

@MainActor
final class UninstallBoxModel: ObservableObject {
    enum Step: Equatable {
        case drop, analyzing, review, confirm, working
        case done(removed: Bool, message: String)
    }

    @Published private(set) var step = Step.drop
    @Published private(set) var app: AppEntry?
    @Published private(set) var items: [JunkItem] = []
    @Published var selection: Set<String> = []
    @Published private(set) var rejected = false
    @Published private(set) var running = false

    private let model: AppModel

    init(model: AppModel) { self.model = model }

    var selected: [JunkItem] { items.filter { selection.contains($0.path) } }
    var accepts: Bool { step != .working && step != .confirm }

    /// Remise à zéro à la réouverture ; une désinstallation en cours reste affichée.
    func reset() {
        guard step != .working else { return }
        step = .drop; app = nil; items = []; selection = []; rejected = false
    }

    /// Première appli désinstallable parmi les fichiers déposés ou choisis.
    func take(_ urls: [URL]) {
        guard accepts, !urls.isEmpty else { return }
        reset()
        step = .analyzing
        let home = model.home
        Task {
            let found = await Task.detached(priority: .userInitiated) { urls.lazy.compactMap { Uninstaller.entry(at: $0, home: home) }.first }.value
            guard step == .analyzing else { return }
            guard let found else { step = .drop; rejected = true; return }
            app = found
            await load(found)
        }
    }

    private func load(_ app: AppEntry) async {
        let home = model.home, isRunning = model.isRunning(app)
        let found = await Task.detached(priority: .userInitiated) { Uninstaller.items(for: app, home: home, running: isRunning) }.value
        guard self.app?.path == app.path, step == .analyzing || step == .review else { return }
        let unchecked = Set(items.map(\.path)).subtracting(selection)
        items = found
        selection = Set(found.map(\.path)).subtracting(unchecked)
        running = isRunning
        step = .review
    }

    /// Une appli s'est ouverte ou fermée.
    func runningChanged() {
        guard let app, step == .review || step == .confirm, model.isRunning(app) != running else { return }
        step = .review
        Task { await load(app) }
    }

    func askConfirmation() {
        guard let app, !selected.isEmpty else { return }
        running = model.isRunning(app)
        if !running && !model.busy { step = .confirm }
    }

    func backToReview() { step = .review }

    func uninstall() {
        guard step == .confirm, let app else { return }
        guard !model.isRunning(app), !model.busy else { step = .review; return }
        let chosen = selected
        step = .working
        Task {
            guard let report = await model.uninstall(app, items: chosen) else { step = .review; return }
            let parts = [report.freed > 0 ? L("report.freed", SizeFormat.text(report.freed)) : nil,
                         report.trashed > 0 ? L("box.trashed", SizeFormat.text(report.trashed)) : nil,
                         report.adminCancelled ? L("report.adminCancelled") : nil,
                         report.failures.isEmpty || report.adminCancelled ? nil : L("report.failed", report.failures.count)]
            step = .done(removed: !FileManager.default.fileExists(atPath: app.path), message: parts.compactMap { $0 }.joined(separator: " "))
        }
    }

    #if HDCLEANER_SELFTEST
    func seed(_ step: Step, app: AppEntry?, items: [JunkItem], rejected: Bool = false, running: Bool = false) {
        self.app = app; self.items = items; selection = Set(items.map(\.path)); self.rejected = rejected; self.running = running; self.step = step
    }
    #endif
}

struct UninstallBoxView: View {
    @EnvironmentObject private var model: AppModel
    @ObservedObject var box: UninstallBoxModel
    let close: () -> Void
    @State private var hovering = false

    private var workspace: NotificationCenter { NSWorkspace.shared.notificationCenter }

    var body: some View {
        VStack(spacing: Socle.M.space3) {
            switch box.step {
            case .drop: dropStep
            case .analyzing: analyzing
            case .review: review
            case .confirm: confirmation
            case .working: working
            case .done(let removed, let message): done(removed: removed, message: message)
            }
        }
        .padding(Socle.M.space3)
        .frame(width: 420)
        .background(Socle.C.bg)
        .dropDestination(for: URL.self) { urls, _ in
            guard box.accepts else { return false }
            box.take(urls)
            return !urls.isEmpty
        } isTargeted: { hovering = $0 && box.accepts }
        .onReceive(workspace.publisher(for: NSWorkspace.didTerminateApplicationNotification)) { _ in box.runningChanged() }
        .onReceive(workspace.publisher(for: NSWorkspace.didLaunchApplicationNotification)) { _ in box.runningChanged() }
    }

    // MARK: États

    @ViewBuilder private var dropStep: some View {
        let title = L(hovering ? "box.release" : "box.drop")
        zone(glyph: "arrow.down", color: Socle.C.textMuted,
             title: title, detail: L("box.dropDetail"), targeted: hovering)
        HStack(spacing: Socle.M.space2) {
            if box.rejected { Text(L("apps.dropRejected")).socle(Socle.T.label).foregroundStyle(Socle.C.warning).fixedSize(horizontal: false, vertical: true) }
            Spacer(minLength: 0)
            Button(L("box.choose")) { choose() }.buttonStyle(SocleButtonStyle(.secondary)).fixedSize()
        }
    }

    @ViewBuilder private var analyzing: some View {
        if let app = box.app { header(app) }
        VStack(alignment: .leading, spacing: Socle.M.space2) {
            Text(L("box.analyzing")).socle(Socle.T.body).foregroundStyle(Socle.C.text)
            ProgressView().progressViewStyle(.linear).tint(Socle.C.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var review: some View {
        if let app = box.app {
            header(app)
            note(L("apps.help"))
            Panel {
                ScrollView {
                    VStack(spacing: 0) { ForEach(box.items) { row($0, app: app) } }
                }
                .frame(height: min(CGFloat(box.items.count) * 36, 196))
            }
            if box.running { Text(L("apps.running")).socle(Socle.T.label).foregroundStyle(Socle.C.warning).frame(maxWidth: .infinity, alignment: .leading) }
            HStack(spacing: Socle.M.space2) {
                Text(L("box.gain", SizeFormat.text(box.selected.reduce(0) { $0 + $1.size }))).socle(Socle.T.label).foregroundStyle(Socle.C.text)
                Spacer(minLength: 0)
                Button(L("confirm.cancel")) { box.reset() }.buttonStyle(SocleButtonStyle(.secondary)).fixedSize()
                Button(L("apps.uninstall")) { box.askConfirmation() }.buttonStyle(SocleButtonStyle(.action)).fixedSize()
                    .disabled(box.selected.isEmpty || box.running || model.busy)
            }
        }
    }

    @ViewBuilder private var confirmation: some View {
        let items = box.selected
        let deleted = model.total(ofSelected: items, .delete), trashed = model.total(ofSelected: items, .trash), admin = model.total(ofSelected: items, .admin)
        Panel {
            VStack(alignment: .leading, spacing: Socle.M.space2_5) {
                Text(L("confirm.uninstall", box.app?.name ?? "")).socle(Socle.T.heading).foregroundStyle(Socle.C.textStrong).fixedSize(horizontal: false, vertical: true)
                if deleted > 0 { line(L("confirm.delete", SizeFormat.text(deleted))) }
                if trashed > 0 { line(L("box.confirmTrash", SizeFormat.text(trashed))) }
                if admin > 0 { line(L("box.confirmAdmin", SizeFormat.text(admin))) }
                if items.contains(where: \.inUse) { line(L("confirm.inUse"), color: Socle.C.warning) }
                HStack(spacing: Socle.M.space2) {
                    Spacer(minLength: 0)
                    Button(L("confirm.cancel")) { box.backToReview() }.buttonStyle(SocleButtonStyle(.secondary)).fixedSize().keyboardShortcut(.cancelAction)
                    Button(L("apps.uninstall")) { box.uninstall() }.buttonStyle(SocleButtonStyle(.action)).fixedSize()
                }
            }
            .padding(Socle.M.space4)
        }
    }

    @ViewBuilder private var working: some View {
        if let app = box.app { header(app) }
        VStack(alignment: .leading, spacing: Socle.M.space2) {
            Text(L("box.working")).socle(Socle.T.body).foregroundStyle(Socle.C.text)
            ProgressView().progressViewStyle(.linear).tint(Socle.C.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func done(removed: Bool, message: String) -> some View {
        zone(glyph: removed ? "checkmark" : "exclamationmark", color: removed ? Socle.C.success : Socle.C.warning,
             title: L(removed ? "box.done" : "box.notRemoved", box.app?.name ?? ""), detail: message, targeted: hovering)
        HStack(spacing: Socle.M.space2) {
            Spacer(minLength: 0)
            Button(L("menu.close")) { close() }.buttonStyle(SocleButtonStyle(.secondary)).fixedSize()
            Button(L("box.another")) { box.reset() }.buttonStyle(SocleButtonStyle(.action)).fixedSize()
        }
    }

    // MARK: Éléments

    private func zone(glyph: String, color: Color, title: String, detail: String, targeted: Bool) -> some View {
        VStack(spacing: Socle.M.space2_5) {
            Image(systemName: glyph).font(.system(size: 20)).foregroundStyle(color).frame(width: 48, height: 48)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Socle.C.borderControl, style: StrokeStyle(lineWidth: 2, dash: [5])))
            Text(title).socle(Socle.T.title).foregroundStyle(Socle.C.textStrong).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            Text(detail).socle(Socle.T.meta).foregroundStyle(Socle.C.textMuted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Socle.M.space6)
        .frame(maxWidth: .infinity).frame(height: 190)
        .background(targeted ? Socle.C.control : Socle.C.surface, in: RoundedRectangle(cornerRadius: Socle.M.radius))
        .overlay(RoundedRectangle(cornerRadius: Socle.M.radius).strokeBorder(targeted ? Socle.C.accent : Socle.C.borderControl, style: StrokeStyle(lineWidth: 2, dash: [6])))
    }

    private func header(_ app: AppEntry) -> some View {
        HStack(spacing: Socle.M.space3) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: app.path)).resizable().frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 1) {
                Text(app.name).socle(Socle.T.title).foregroundStyle(Socle.C.textStrong).lineLimit(1).truncationMode(.middle)
                Text(short(app.path) + " · " + SizeFormat.text(app.size)).socle(Socle.T.meta).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.middle)
            }
            Spacer(minLength: 0)
        }
    }

    private func row(_ item: JunkItem, app: AppEntry) -> some View {
        let chosen = box.selection.contains(item.path)
        return HStack(spacing: Socle.M.space2) {
            CheckBox(state: chosen ? .on : .off) {
                if chosen { box.selection.remove(item.path) } else { box.selection.insert(item.path) }
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(title(item, app: app)).socle(Socle.T.body).foregroundStyle(Socle.C.text).lineLimit(1).truncationMode(.middle)
                Text(short(item.path)).socle(Socle.T.caption).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.middle)
            }
            Spacer(minLength: Socle.M.space2)
            Text(SizeFormat.text(item.size)).socle(Socle.T.meta).monospacedDigit().foregroundStyle(Socle.C.textMuted)
        }
        .padding(.leading, Socle.M.space1_5).padding(.trailing, Socle.M.space3)
        .frame(height: 36)
        .overlay(alignment: .bottom) { Rectangle().fill(Socle.C.borderSubtle).frame(height: 1) }
        .help(item.path)
    }

    /// L'appli sous son nom ; le reste sous le nom de son emplacement.
    private func title(_ item: JunkItem, app: AppEntry) -> String {
        if item.path == app.path { return item.url.lastPathComponent }
        let folder = item.url.deletingLastPathComponent().lastPathComponent
        switch folder {
        case "Preferences": return L("box.kind.preferences")
        case "LaunchAgents": return L("box.kind.agent")
        case "LaunchDaemons": return L("box.kind.daemon")
        default: return folder
        }
    }

    private func short(_ path: String) -> String { path.replacingOccurrences(of: model.home.path, with: "~") }

    private func note(_ text: String) -> some View {
        Text(text).socle(Socle.T.meta).foregroundStyle(Socle.C.textMuted).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
    }

    private func line(_ text: String, color: Color = Socle.C.text) -> some View {
        Text(text).socle(Socle.T.body).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.level = .modalPanel
        panel.begin { response in
            if response == .OK { box.take(panel.urls) }
        }
    }
}
