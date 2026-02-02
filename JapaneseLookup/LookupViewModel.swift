import Foundation
import Combine

class LookupViewModel: ObservableObject {
    static let shared = LookupViewModel()
    
    @Published var analyzedTokens: [Token] = []
    @Published var isProcessing = false
    
    private let mecabService = MeCabService.shared
    
    // Standard Ignore List
    private let ignoreList: Set<String> = [
        "は", "が", "を", "に", "で", "と", "へ", "も", "の", "や", "から",
        "た", "て", "ます", "ない", "れる", "られる", "う", "よう", "せる", "させる", "だ", "です"
    ]
    
    // Explicit Symbol Check
    private let symbolCharacters = CharacterSet(charactersIn: "。、！？「」『』（）[]{}<>,.!?")

    func analyzeSentence(_ text: String) {
        DispatchQueue.main.async {
            self.isProcessing = true
            self.analyzedTokens = []
        }
        
        let tokens = mecabService.tokenize(text)
        var results: [Token] = []
        
        for token in tokens {
            
            // --- FILTER 1: IGNORE LIST ---
            if ignoreList.contains(token.surface) || ignoreList.contains(token.baseForm) {
                continue
            }
            
            // --- FILTER 2: SYMBOLS (Robust Check) ---
            // Check 1: Is the text just a symbol character?
            if token.surface.rangeOfCharacter(from: symbolCharacters) != nil && token.surface.count == 1 {
                continue
            }
            // Check 2: Does MeCab say it's a symbol? (Check both English and Japanese tags)
            if token.partOfSpeech.contains("記号") || token.partOfSpeech.contains("Symbol") {
                 continue
            }
            
            // --- FILTER 3: WHITESPACE ---
            if token.surface.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                continue
            }

            // ✅ CRITICAL FIX: Look up the BASE FORM (Dictionary Form)
            // If the surface is "携わり" (No definition), this looks up "携わる" (Has definition)
            let lookupTerm = (token.baseForm != "*" && !token.baseForm.isEmpty) ? token.baseForm : token.surface
            let defs = DictionaryService.getDefinitions(for: lookupTerm)
            
            let analysis = Token(
                surface: token.surface,
                reading: token.reading,
                baseForm: token.baseForm,
                partOfSpeech: token.partOfSpeech,
                definitions: defs
            )
            
            results.append(analysis)
        }
        
        DispatchQueue.main.async {
            self.analyzedTokens = results
            self.isProcessing = false
        }
    }
}
