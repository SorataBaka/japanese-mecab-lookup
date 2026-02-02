//
//  DictionaryEntryView.swift
//  JapaneseLookup
//
//  Created by Christian Harjuno on 2026/02/03.
//

import Foundation
import SwiftUI

struct DictionaryEntryView: View {
    let token: MeCabToken
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            
            // 1. Dictionary Source Header (Optional, like "JMdict")
            VStack(alignment: .leading, spacing: 0) {
                Text("IPADIC Analysis")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Divider()
                    .padding(.top, 4)
            }
            .padding(.bottom, 8)
            
            // 2. Headword (The Kanji) - SERIF FONT is key here
            Text(token.surface)
                .font(.system(size: 32, weight: .bold, design: .serif)) // Serif matches Apple's Dictionary
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
            
            // 3. Reading (The Kana) - Green color
            if let reading = token.reading {
                Text(reading) // Use "Convert to Hiragana" logic if needed, MeCab gives Katakana usually
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(Color.green) // The classic dictionary green
                    .padding(.bottom, 4)
            }
            
            // 4. Part of Speech / Grammar Info
            HStack(spacing: 8) {
                if let pos = token.partOfSpeech {
                    Text(pos)
                        .font(.body)
                        .italic()
                        .foregroundColor(.secondary)
                }
                
                if let base = token.baseForm, base != "*" {
                     Text("(Base: \(base))")
                        .font(.caption)
                        .padding(4)
                        .background(Color.gray.opacity(0.9))
                        .cornerRadius(4)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.bottom, 8)
            
            // 5. Definitions (Placeholder)
            // Note: MeCab IPADIC usually doesn't provide English definitions.
            // If you have them from another source, list them here.
            VStack(alignment: .leading, spacing: 4) {
                Text("1. Morphological Analysis Result")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        //.background(VisualEffectBlur(material: .hudWindow, blendingMode: .behindWindow)) // If you want that glass look
        .cornerRadius(12)
    }
}
