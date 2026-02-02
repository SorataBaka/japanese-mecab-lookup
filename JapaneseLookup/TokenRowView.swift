import SwiftUI
struct TokenRowView: View {
    let token: Token
    let isAlternate: Bool // For striped background
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            
            // --- LEFT COLUMN: Word Info ---
            VStack(alignment: .leading, spacing: 4) {
                // 1. The Word (Headword)
                Text(token.surface)
                    .font(.system(size: 24, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true) // Prevent truncating
                
                // 2. The Reading (Furigana)
                if !token.reading.isEmpty {
                    Text(token.reading.toHiragana())
                        .font(.system(size: 14))
                        .foregroundColor(Color.green)
                }
                
                // 3. Part of Speech Badge
                if !token.partOfSpeech.isEmpty {
                    Text(token.partOfSpeech)
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(4)
                        .foregroundColor(.gray)
                }
            }
            .frame(width: 100, alignment: .leading) // Fix width to align column
            
            // --- RIGHT COLUMN: Definitions ---
            VStack(alignment: .leading, spacing: 6) {
                if token.definitions.isEmpty {
                    Text("No definition found")
                        .font(.italic(.caption)())
                        .foregroundColor(.gray)
                } else {
                    // Show only first 3 lines to prevent "Wall of Text"
                    // In TokenRowView.swift

                    ForEach(token.definitions, id: \.self) { line in
                        // HACK: Skip lines that look like "HeadorHeadorReading"
                        if !line.contains(token.surface) && !line.contains(token.reading) {
                            Text(cleanDefinition(line))
                        }
                    }
                    
                    if token.definitions.count > 5 {
                        Text("...")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(isAlternate ? Color.white.opacity(0.03) : Color.clear) // Striped rows
    }
    
    // Helper to strip "Related:" prefix for cleaner look
    func cleanDefinition(_ text: String) -> String {
        return text.replacingOccurrences(of: "Related:", with: "→ ")
    }
}
