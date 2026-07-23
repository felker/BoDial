// main.swift — Application entry point.
//
// Accessory activation policy (via LSUIElement in Info.plist) means we
// live in the menu bar with no Dock icon.

import Cocoa
import os

// Distributed notification name used to signal the running instance to show its menu.
// Declared at file scope so it's visible to AppDelegate without import.
let bringUpNotificationName = "com.ibullard.BoDial.bringUpMenu"

// Single-instance guard. A second instance's IOHIDManagerOpen(SeizeDevice)
// would fail anyway since the first already owns the dial — exit cleanly
// instead of logging a confusing error. Before exiting, signal the running
// instance to pop its menu, so the user can access settings even when the
// menu bar icon is hidden.
if let bundleID = Bundle.main.bundleIdentifier {
    let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
        .filter { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
    if let first = others.first {
        log.notice("Already running (pid \(first.processIdentifier, privacy: .public)). Signaling bring-up and exiting.")
        DistributedNotificationCenter.default().postNotificationName(
            NSNotification.Name(bringUpNotificationName),
            object: nil, userInfo: nil, deliverImmediately: true)
        exit(0)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let delegate = AppDelegate()
app.delegate = delegate
app.run()
