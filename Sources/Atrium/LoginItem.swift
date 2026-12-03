import Foundation
import OSLog
import ServiceManagement

/// Starts Atrium when you log in. On by default: a recorder that is not
/// running when a call starts records nothing, and with no Dock icon nobody
/// notices it is off after a restart.
enum LoginItem {
    private static let logger = Logger(subsystem: "app.atrium", category: "LoginItem")
    private static let configuredKey = "LoginItemConfigured"

    static var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    static func set(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            logger.error("Open at Login could not be \(enabled ? "turned on" : "turned off", privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Turns it on the first time Atrium runs; after that it is the user's choice.
    static func enableOnFirstLaunch() {
        guard !UserDefaults.standard.bool(forKey: configuredKey) else { return }
        UserDefaults.standard.set(true, forKey: configuredKey)
        set(true)
    }
}
