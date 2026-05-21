import Foundation
import NaturalLanguage

class Translator {
    private let translationDictionary: [String: String] = [
        "hello": "你好",
        "world": "世界",
        "Hello": "你好",
        "World": "世界",
        "hi": "嗨",
        "Hi": "嗨",
        "thanks": "谢谢",
        "thank you": "谢谢你",
        "Thanks": "谢谢",
        "Thank you": "谢谢你",
        "good": "好的",
        "Good": "好的",
        "bad": "坏的",
        "Bad": "坏的",
        "yes": "是",
        "no": "否",
        "Yes": "是",
        "No": "否",
        "ok": "好的",
        "OK": "好的",
        "okay": "好的",
        "Okay": "好的",
        "love": "爱",
        "Love": "爱",
        "book": "书",
        "Book": "书",
        "computer": "电脑",
        "Computer": "电脑",
        "apple": "苹果",
        "Apple": "苹果",
        "banana": "香蕉",
        "Banana": "香蕉",
        "friend": "朋友",
        "Friend": "朋友",
        "family": "家庭",
        "Family": "家庭",
        "work": "工作",
        "Work": "工作",
        "home": "家",
        "Home": "家",
        "water": "水",
        "Water": "水",
        "food": "食物",
        "Food": "食物",
        "today": "今天",
        "Today": "今天",
        "tomorrow": "明天",
        "Tomorrow": "明天",
        "yesterday": "昨天",
        "Yesterday": "昨天",
        "time": "时间",
        "Time": "时间",
        "money": "钱",
        "Money": "钱",
        "help": "帮助",
        "Help": "帮助",
        "please": "请",
        "Please": "请",
        "sorry": "对不起",
        "Sorry": "对不起",
        "welcome": "欢迎",
        "Welcome": "欢迎",
        "goodbye": "再见",
        "Goodbye": "再见",
        "bye": "再见",
        "Bye": "再见",
        "morning": "早上",
        "Morning": "早上",
        "night": "晚上",
        "Night": "晚上",
        "day": "天",
        "Day": "天",
        "week": "周",
        "Week": "周",
        "month": "月",
        "Month": "月",
        "year": "年",
        "Year": "年",
        "one": "一",
        "two": "二",
        "three": "三",
        "four": "四",
        "five": "五",
        "six": "六",
        "seven": "七",
        "eight": "八",
        "nine": "九",
        "ten": "十",
        "One": "一",
        "Two": "二",
        "Three": "三",
        "Four": "四",
        "Five": "五",
        "Six": "六",
        "Seven": "七",
        "Eight": "八",
        "Nine": "九",
        "Ten": "十",
        "你好": "Hello",
        "世界": "World",
        "谢谢": "Thanks",
        "谢谢你": "Thank you",
        "好的": "Good",
        "坏的": "Bad",
        "是": "Yes",
        "否": "No",
        "爱": "Love",
        "书": "Book",
        "电脑": "Computer",
        "苹果": "Apple",
        "香蕉": "Banana",
        "朋友": "Friend",
        "家庭": "Family",
        "工作": "Work",
        "家": "Home",
        "水": "Water",
        "食物": "Food",
        "今天": "Today",
        "明天": "Tomorrow",
        "昨天": "Yesterday",
        "时间": "Time",
        "钱": "Money",
        "帮助": "Help",
        "请": "Please",
        "对不起": "Sorry",
        "欢迎": "Welcome",
        "再见": "Goodbye",
        "早上": "Morning",
        "晚上": "Night",
        "天": "Day",
        "周": "Week",
        "月": "Month",
        "年": "Year",
        "一": "One",
        "二": "Two",
        "三": "Three",
        "四": "Four",
        "五": "Five",
        "六": "Six",
        "七": "Seven",
        "八": "Eight",
        "九": "Nine",
        "十": "Ten"
    ]
    
    func translate(text: String, completion: @escaping (String) -> Void) {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let isChinese = detectChinese(text: trimmedText)
        
        if let directTranslation = translateWordByWord(text: trimmedText, isChinese: isChinese) {
            completion(directTranslation)
            return
        }
        
        if isChinese {
            completion(translateChineseSentence(text: trimmedText))
        } else {
            completion(translateEnglishSentence(text: trimmedText))
        }
    }
    
    private func detectChinese(text: String) -> Bool {
        return text.range(of: "\\p{Han}", options: .regularExpression) != nil
    }
    
    private func translateWordByWord(text: String, isChinese: Bool) -> String? {
        let words = isChinese ? text.map(String.init) : text.components(separatedBy: .whitespacesAndNewlines)
        
        var translatedWords: [String] = []
        var hasTranslation = false
        
        for word in words {
            let trimmedWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedWord.isEmpty { continue }
            
            if let translation = translationDictionary[trimmedWord.lowercased()] ?? translationDictionary[trimmedWord] {
                translatedWords.append(translation)
                hasTranslation = true
            } else if let translation = translationDictionary[String(trimmedWord.prefix(1)).uppercased() + String(trimmedWord.dropFirst()).lowercased()] {
                translatedWords.append(translation)
                hasTranslation = true
            } else {
                translatedWords.append(trimmedWord)
            }
        }
        
        if hasTranslation {
            return translatedWords.joined(separator: isChinese ? "" : " ")
        }
        
        return nil
    }
    
    private func translateEnglishSentence(text: String) -> String {
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        var translated: [String] = []
        
        for word in words {
            let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            
            if let t = translationDictionary[trimmed.lowercased()] {
                translated.append(t)
            } else if let t = translationDictionary[String(trimmed.prefix(1)).uppercased() + String(trimmed.dropFirst()).lowercased()] {
                translated.append(t)
            } else {
                translated.append(trimmed)
            }
        }
        
        if translated.isEmpty {
            return "（无法翻译）"
        }
        
        return translated.joined()
    }
    
    private func translateChineseSentence(text: String) -> String {
        var translated: [String] = []
        
        for char in text {
            let charStr = String(char)
            if let t = translationDictionary[charStr] {
                translated.append(t.lowercased())
            } else {
                translated.append(charStr)
            }
        }
        
        if translated.isEmpty {
            return "(Unable to translate)"
        }
        
        let result = translated.joined(separator: " ")
        if let first = result.first {
            return String(first).uppercased() + String(result.dropFirst())
        }
        return result
    }
}
