import SwiftUI

@main
struct JapaneseLookupApp: App {
    
    // --- ADD THIS LINE ---
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    // ---------------------

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
