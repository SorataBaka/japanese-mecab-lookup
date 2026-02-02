import SwiftUI

struct ContentView: View {
    @ObservedObject private var viewModel = LookupViewModel.shared
    
    var body: some View {
        VStack(spacing: 0) {
            
            // --- Header ---
            HStack {
                Image(systemName: "doc.text.magnifyingglass")
                Text("Text Analysis")
                    .font(.headline)
                Spacer()
                if viewModel.isProcessing {
                    ProgressView()
                        .scaleEffect(0.6)
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor)) // Solid Header Background
            .overlay(Divider(), alignment: .bottom)
            
            // --- Scrollable List ---
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModel.analyzedTokens.enumerated()), id: \.element.id) { index, token in
                        TokenRowView(token: token, isAlternate: index % 2 == 1)
                        Divider()
                    }
                }
            }
        }
        .frame(minWidth: 450, minHeight: 600) // Ensure reasonable size
        .background(Color(NSColor.windowBackgroundColor)) // ✅ CRITICAL: Solid Background for the whole window
        .cornerRadius(12)
    }
}
