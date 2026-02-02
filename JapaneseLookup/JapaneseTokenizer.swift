import Foundation
import NaturalLanguage

class JapaneseTokenizer {
    static let shared = JapaneseTokenizer()
    
    // 1. Common Auxiliaries/Suffixes to merge into the previous Verb
    private let verbSuffixes: Set<String> = [
        "ます", "た", "て", "ない", "たい", "れる", "られる", "せる", "させる", "よう", "だ", "う"
    ]
    
    // 2. Particles to completely ignore (Noise filter)
    private let ignoreParticles: Set<String> = [
        "は", "が", "を", "に", "で", "と", "へ", "も", "の", "や"
    ]

    func tokenize(_ text: String) -> [Token] {
        var rawTokens: [(text: String, lemma: String?, pos: String?)] = []
        
        // --- PHASE 1: RAW TOKENIZATION ---
        let tagger = NLTagger(tagSchemes: [.lemma, .lexicalClass])
        tagger.string = text
        tagger.setLanguage(.japanese, range: text.startIndex..<text.endIndex)
        
        let options: NLTagger.Options = [.omitPunctuation, .omitWhitespace]
        
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass, options: options) { tag, tokenRange in
            let word = String(text[tokenRange])
            
            // Get Lemma (Base Form)
            let (lemmaTag, _) = tagger.tag(at: tokenRange.lowerBound, unit: .word, scheme: .lemma)
            let lemma = lemmaTag?.rawValue
            
            // Get POS
            let pos = tag?.rawValue
            
            rawTokens.append((text: word, lemma: lemma, pos: pos))
            return true
        }
        
        // --- PHASE 2: MERGING & FILTERING ---
        var combinedTokens: [Token] = []
        var i = 0
        
        while i < rawTokens.count {
            let current = rawTokens[i]
            
            // ✅ IGNORE PARTICLES LOGIC
            let isIgnoreText = ignoreParticles.contains(current.text)
            let isIgnoreLemma = current.lemma.map { ignoreParticles.contains($0) } ?? false
            
            if isIgnoreText || isIgnoreLemma {
                i += 1
                continue
            }
            
            var finalText = current.text
            // Default to text if lemma is missing
            var finalLemma = current.lemma ?? current.text
            let finalPos = current.pos
            
            // --- LOOK AHEAD LOGIC (Verb Merging) ---
            var j = i + 1
            var didMerge = false
            
            while j < rawTokens.count {
                let next = rawTokens[j]
                
                // Check if the NEXT token is a suffix
                if let nextLemma = next.lemma, verbSuffixes.contains(nextLemma) {
                    finalText += next.text       // Append suffix
                    didMerge = true
                    j += 1
                } else {
                    break
                }
            }
            
            // If we merged anything, treat as Verb
            let displayPos = didMerge ? "Verb" : ((finalPos == "OtherWord") ? nil : finalPos)
            let pos = displayPos ?? "Unknown"

            // ✅ INITIALIZE TOKEN CORRECTLY WITH BASEFORM
            combinedTokens.append(Token(
                surface: finalText,        // Display: "食べました"
                reading: "",               // NLTagger cannot provide reading (Leave empty)
                baseForm: finalLemma,      // ✅ Dictionary Form: "食べる"
                partOfSpeech: pos,
                definitions: []
            ))
            
            i = j // Skip merged tokens
        }
        
        return combinedTokens
    }
}
