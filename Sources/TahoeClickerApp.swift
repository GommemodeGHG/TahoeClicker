import SwiftUI
import AppKit

@main
struct TahoeClickerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject private var engine = ClickEngine.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .edgesIgnoringSafeArea(.top)
        }
        .windowStyle(HiddenTitleBarWindowStyle())
        
        MenuBarExtra("TahoeClicker", systemImage: engine.isRunning ? "cursorarrow.rays" : "cursorarrow.click.badge.clock") {
            Button(engine.isRunning ? "Stop Clicker" : "Start Clicker") {
                engine.toggle()
            }
            Divider()
            Button("Show Window") {
                NSApp.setActivationPolicy(.regular)
                DispatchQueue.main.async {
                    NSApp.activate(ignoringOtherApps: true)
                    for window in NSApp.windows {
                        if window.isReleasedWhenClosed == false || window.className == "SwiftUI.AppKitWindow" {
                            window.makeKeyAndOrderFront(nil)
                        }
                    }
                }
            }
            Divider()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        if let window = NSApplication.shared.windows.first {
            window.isMovableByWindowBackground = true
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.backgroundColor = .clear
            window.isOpaque = false
            window.hasShadow = true
        }
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        NSApp.setActivationPolicy(.accessory)
        return false // Don't quit when window closes, stay in menu bar!
    }
}
