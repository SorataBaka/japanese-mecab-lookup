import Foundation

class MeCabService {
    static let shared = MeCabService()
    private var wrapper: MeCabWrapper?
    
    init() {
        if let bundlePath = Bundle.main.path(forResource: "ipadic", ofType: "bundle") {
            print("📂 Folder found at: \(bundlePath)")
            
            // 2. LIST THE FILES inside it
            // Initialize the wrapper with the path you found!
            self.wrapper = MeCabWrapper(dictionaryPath: bundlePath)
            do {
                let fileManager = FileManager.default
                let files = try fileManager.contentsOfDirectory(atPath: bundlePath)
                print("📄 Files found: \(files)")
                
                // 3. Check for the REQUIRED files
                let requiredFiles = ["sys.dic", "matrix.bin", "char.bin", "unk.dic", "dicrc"]
                for file in requiredFiles {
                    if files.contains(file) {
                        print("✅ Found \(file)")
                    } else {
                        print("❌ MISSING \(file) - MeCab will fail without this!")
                    }
                }
            } catch {
                print("Error reading directory: \(error)")
            }
        } else {
            print("❌ Could not find ipadic.bundle path")
        }    }
    
    // Returns the custom MeCabToken objects defined in the Objective-C header
    // Inside MeCabService.swift

    func tokenize(_ text: String) -> [Token] {
        guard let objcTokens = wrapper?.tokenize(text) else { return [] }
        
        return objcTokens.map { token in
            // MeCab returns "*" for the base form if it's unknown.
            // In that case, fall back to the surface text.
            let dictForm = (token.baseForm == "*") ? token.surface : token.baseForm
            
            return Token(
                surface: token.surface,
                reading: token.reading ?? "",
                baseForm: dictForm ?? token.surface, // ✅ Store the dictionary form
                partOfSpeech: token.partOfSpeech ?? "Unknown",
                definitions: [] // Placeholder
            )
        }
    }
}
