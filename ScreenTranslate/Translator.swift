import Foundation

class Translator {
    func translate(text: String, completion: @escaping (String) -> Void) {
        let nsText = text as NSString
        let range = NSRange(location: 0, length: nsText.length)
        
        let availableLanguages = NSLinguisticTagger.availableTagSchemes(forLanguage: "en")
        
        if text.range(of: "\\p{Han}", options: .regularExpression) != nil {
            let prompt = "Translate this Chinese text to English: \(text)"
            simulateTranslation(text: text, prompt: prompt, completion: completion)
        } else {
            let prompt = "Translate this text to Chinese: \(text)"
            simulateTranslation(text: text, prompt: prompt, completion: completion)
        }
    }
    
    private func simulateTranslation(text: String, prompt: String, completion: @escaping (String) -> Void) {
        let isChinese = text.range(of: "\\p{Han}", options: .regularExpression) != nil
        
        let translations: [String: String] = [
            "hello": "你好",
            "world": "世界",
            "Hello": "你好",
            "World": "世界",
            "你好": "Hello",
            "世界": "World"
        ]
        
        if let direct = translations[text.trimmingCharacters(in: .whitespacesAndNewlines)] {
            completion(direct)
            return
        }
        
        if isChinese {
            completion("[\(text)] 的英文翻译")
        } else {
            completion("[\(text)] 的中文翻译")
        }
    }
}
