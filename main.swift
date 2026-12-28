import AppKit
import ServiceManagement

// macOS already sends the play/pause key to whatever is playing, TIDAL included. Its one bad habit is launching
// Apple Music when nothing is playing. PlayKey only fixes that: it closes Apple Music as it opens and opens your pick instead.
let music = "com.apple.Music"
let apps = [("TIDAL", "com.tidal.desktop"), ("Spotify", "com.spotify.client"), ("Apple Music", music)]

/// The app to open in place of the one that just launched, or nil to leave it alone.
func replacement(launched: String?, choice: String) -> String? {
    launched == music && choice != music ? choice : nil
}

if CommandLine.arguments.contains("--selftest") {
    precondition(replacement(launched: music, choice: "com.tidal.desktop") == "com.tidal.desktop")
    precondition(replacement(launched: music, choice: music) == nil)               // picked Apple Music: hands off
    precondition(replacement(launched: "com.spotify.client", choice: "com.tidal.desktop") == nil)
    print("selftest ok"); exit(0)
}

final class Delegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    var choice: String {
        get { UserDefaults.standard.string(forKey: "app") ?? apps[0].1 }
        set { UserDefaults.standard.set(newValue, forKey: "app") }
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        item.button?.image = NSImage(systemSymbolName: "playpause.fill", accessibilityDescription: "PlayKey")
        item.menu = NSMenu(); item.menu?.delegate = self
        // willLaunch closes Apple Music before it draws anything; didLaunch catches it if that came too early to work.
        for name in [NSWorkspace.willLaunchApplicationNotification, NSWorkspace.didLaunchApplicationNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(launched(_:)), name: name, object: nil)
        }
    }

    // shortcut: also closes Apple Music when you open it yourself; pick "Apple Music" in the menu to use it.
    @objc func launched(_ n: Notification) {
        guard let app = n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let id = replacement(launched: app.bundleIdentifier, choice: choice),
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { return } // pick not installed: leave Music alone
        app.forceTerminate()
        NSWorkspace.shared.openApplication(at: url, configuration: .init())
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.addItem(withTitle: "Play key opens", action: nil, keyEquivalent: "")
        for (name, id) in apps {
            let i = menu.addItem(withTitle: name, action: #selector(pick(_:)), keyEquivalent: "")
            i.target = self; i.representedObject = id; i.indentationLevel = 1
            i.state = id == choice ? .on : .off
        }
        menu.addItem(.separator())
        let login = menu.addItem(withTitle: "Launch at Login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self; login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    @objc func pick(_ i: NSMenuItem) { choice = i.representedObject as! String }

    @objc func toggleLogin() {
        do { if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() } else { try SMAppService.mainApp.register() } }
        catch { NSAlert(error: error).runModal() }
    }
}

let delegate = Delegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.run()
