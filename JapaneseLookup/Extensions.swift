import Foundation

extension String {
    func toHiragana() -> String {
        // 1. Iterate through every character
        return self.unicodeScalars.reduce("") { result, scalar in
            // 2. Check if the character is in the Katakana Unicode Block (U+30A1 to U+30F6)
            if scalar.value >= 0x30A1 && scalar.value <= 0x30F6 {
                // 3. Shift it by -0x60 to get the Hiragana equivalent
                if let newScalar = UnicodeScalar(scalar.value - 0x60) {
                    return result + String(newScalar)
                }
            }
            // 4. If it's not Katakana (e.g. Kanji, punctuation), keep it as is
            return result + String(scalar)
        }
    }
}
