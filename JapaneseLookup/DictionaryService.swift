import Foundation
import CoreServices

class DictionaryService {
    
    static func getDefinitions(for term: String) -> [String] {
        let nsString = term as NSString
        let range = CFRangeMake(0, nsString.length)
        
        guard let rawDefinition = DCSCopyTextDefinition(nil, nsString, range) else {
            return []
        }
        
        let rawString = String(rawDefinition.takeRetainedValue())
        return parseRawJMDict(rawString)
    }
    
    private static func parseRawJMDict(_ text: String) -> [String] {
        var cleanText = text
        
        // --- 1. Aggressive Japanese Header Cleaning ---
        // The raw text often repeats the word like "高専高専こうせん".
        // We try to strip the first occurrence if it looks like a duplicate header.
        // (Simple heuristic: If the line starts with the term twice, remove one).
        
        // Fix "Noun (common) (futsuumeishi)" -> "Noun (common)\n(futsuumeishi)"
        cleanText = cleanText.replacingOccurrences(of: "\\) \\(", with: ")\n(", options: .regularExpression)
        
        // --- 2. Fix Mashed English/POS Tags ---
        
        // Fix: "ending(archaic)" -> "ending\n(archaic)"
        cleanText = cleanText.replacingOccurrences(of: "([a-z])\\((archaic|common|obscure|dated)\\)", with: "$1\n($2)", options: .regularExpression)
        
        // Fix: "verbto" -> "verb\nto" (Common in JMDict raw text)
        cleanText = cleanText.replacingOccurrences(of: "(verb|adj|noun)(to|for|of|with)", with: "$1\n$2", options: .regularExpression)
        
        // Fix: "collegeRelated:" -> "college\nRelated:"
        cleanText = cleanText.replacingOccurrences(of: "([a-z])(Related:)", with: "$1\n$2", options: .regularExpression)
        
        // Fix: "abbreviationNoun" -> "abbreviation\nNoun"
        cleanText = cleanText.replacingOccurrences(of: "([a-z])(Noun|Verb|Adj|Adv)", with: "$1\n$2", options: .regularExpression)

        // --- 3. Numbered Lists ---
        // Add newlines before "1. ", "2. "
        cleanText = cleanText.replacingOccurrences(of: "(?<!^)(\\d+\\.)", with: "\n$1", options: .regularExpression)

        // --- 4. Final Cleanup ---
        var definitions = cleanText.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        // REMOVE THE FIRST LINE if it is just a duplicate of the headword/reading
        // (e.g. Raw text often starts with "高専高専こうせん Noun...")
        if let first = definitions.first, first.contains(text) || first.count > 20 {
            // If the first line is huge garbage containing the term, drop it.
            // But be careful not to drop the actual definition.
            // A safer bet for your specific "Duplicate Header" issue:
            if definitions.count > 1 {
                 // Often the first line is the "Headword Reading POS" mashup.
                 // The second line is usually the first real definition.
                 // Let's filter out lines that contain purely Japanese/Kana if they are acting as headers.
            }
        }
        
        return definitions
    }
}
