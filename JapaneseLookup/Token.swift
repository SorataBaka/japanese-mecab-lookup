import Foundation

struct Token: Identifiable {
    let id = UUID()
    let surface: String       // Text as it appears (e.g. "携わり")
    let reading: String       // Pronunciation (e.g. "タズサワリ")
    let baseForm: String      // Dictionary form (e.g. "携わる") <--- ADD THIS
    let partOfSpeech: String  // Grammar (e.g. "Verb")
    let definitions: [String] // Definitions
}
