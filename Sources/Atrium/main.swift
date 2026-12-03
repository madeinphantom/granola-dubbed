import AppKit
import AtriumCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let controller = AppController()
    private var statusMenu: StatusMenu?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let reportURL = SelfTest.requestedReportURL {
            Task { await SelfTest.run(controller: controller, reportURL: reportURL) }
            return
        }
        LoginItem.enableOnFirstLaunch()
        let statusMenu = StatusMenu(controller: controller)
        self.statusMenu = statusMenu
        // Opened by hand with the icon hidden, Atrium would look dead.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            if !statusMenu.isIconVisible { statusMenu.show() }
        }
        // Calls left untranscribed because Atrium quit mid-way are picked up
        // again. Ones that failed with an error wait for the user to retry.
        for session in SessionStore.sessions().reversed() {
            if case .untranscribed(error: nil) = session.state { controller.enqueue(session.folder) }
        }
    }

    /// Opening Atrium again (Spotlight, Finder, Launchpad) shows its menu.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        statusMenu?.show()
        return false
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    // Menu bar only: no Dock icon, no main window.
    app.setActivationPolicy(.accessory)
    app.run()
}
