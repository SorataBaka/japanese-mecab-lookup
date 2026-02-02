import Cocoa
import SwiftUI

import Cocoa

class FloatingPanel: NSPanel {
    init(contentRect: NSRect, backing: NSWindow.BackingStoreType, defer flag: Bool) {
        super.init(contentRect: contentRect,
                   styleMask: [.nonactivatingPanel, .titled, .resizable, .closable, .fullSizeContentView],
                   backing: backing,
                   defer: flag)
        
        // 1. Float above everything
        self.level = .floating
        
        // 2. Hide title bar
        self.titleVisibility = .hidden
        self.titlebarAppearsTransparent = true
        self.isMovableByWindowBackground = true
        
        // 3. Make the window itself clear (we will add blur in SwiftUI)
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = true
    }
}
