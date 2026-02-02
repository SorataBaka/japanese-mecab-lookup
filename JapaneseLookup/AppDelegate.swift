import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    
    var floatingWindow: FloatingPanel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
        createWindow()
    }
    
    func createWindow() {
        // Create the window using our custom "FloatingPanel" class
        let window = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
            backing: .buffered,
            defer: false
        )
        
        // Host the SwiftUI content
        window.contentView = NSHostingView(rootView: ContentView())
        window.center() // Start in center (or calculate mouse position later)
        
        self.floatingWindow = window
    }

    @objc func handleTextService(_ pboard: NSPasteboard, userData: String, error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        guard let types = pboard.types, types.contains(.string),
              let text = pboard.string(forType: .string) else { return }

        // 1. Update the Data
        LookupViewModel.shared.analyzeSentence(text)
        
        // 2. Show and Focus the Window
        DispatchQueue.main.async {
            self.floatingWindow?.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
