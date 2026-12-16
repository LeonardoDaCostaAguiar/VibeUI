import SwiftUI

enum SwiftSyntaxHighlighter {
    static let backgroundHex = "#000000"
    static let baseHex = "#F5F5F7"
    static let keywordHex = "#FF7AB2"
    static let stringHex = "#FF9E64"
    static let numberHex = "#D9C97C"
    static let commentHex = "#9AA7B8"
    static let typeHex = "#5DD8FF"
    static let attributeHex = "#C9A7FF"
    static let propertyHex = "#82D8C8"

    static var allForegroundHexes: [String] {
        [baseHex, keywordHex, stringHex, numberHex, commentHex, typeHex, attributeHex, propertyHex]
    }

    private static let keywords: Set<String> = [
        "actor", "as", "associatedtype", "async", "await", "break", "case", "catch",
        "class", "continue", "default", "defer", "deinit", "do", "else", "enum",
        "extension", "fallthrough", "false", "fileprivate", "for", "func", "guard",
        "if", "import", "in", "init", "inout", "internal", "is", "let", "mutating",
        "nil", "nonmutating", "open", "operator", "private", "protocol", "public",
        "repeat", "required", "rethrows", "return", "self", "Self", "some", "static",
        "struct", "subscript", "super", "switch", "throw", "throws", "true", "try",
        "typealias", "unowned", "var", "weak", "where", "while"
    ]

    static func highlighted(_ code: String) -> AttributedString {
        var result = AttributedString()
        let characters = Array(code)
        var index = 0

        func append(_ text: String, hex: String) {
            var piece = AttributedString(text)
            piece.foregroundColor = ColorHexConverter.color(from: hex)
            result += piece
        }

        while index < characters.count {
            let character = characters[index]
            let next: Character? = index + 1 < characters.count ? characters[index + 1] : nil

            if character == "/", next == "/" {
                var end = index
                while end < characters.count, characters[end] != "\n" { end += 1 }
                append(String(characters[index..<end]), hex: commentHex)
                index = end
                continue
            }

            if character == "/", next == "*" {
                var end = index + 2
                var depth = 1
                while end < characters.count, depth > 0 {
                    if characters[end] == "/", end + 1 < characters.count, characters[end + 1] == "*" {
                        depth += 1
                        end += 2
                    } else if characters[end] == "*", end + 1 < characters.count, characters[end + 1] == "/" {
                        depth -= 1
                        end += 2
                    } else {
                        end += 1
                    }
                }
                append(String(characters[index..<end]), hex: commentHex)
                index = end
                continue
            }

            if character == "\"" {
                var end = index + 1
                while end < characters.count {
                    if characters[end] == "\\" {
                        end += 2
                        continue
                    }
                    if characters[end] == "\"" || characters[end] == "\n" {
                        end += characters[end] == "\"" ? 1 : 0
                        break
                    }
                    end += 1
                }
                let boundedEnd = min(end, characters.count)
                append(String(characters[index..<boundedEnd]), hex: stringHex)
                index = boundedEnd
                continue
            }

            if character == "@", let next, next.isLetter || next == "_" {
                var end = index + 1
                while end < characters.count, characters[end].isLetter || characters[end].isNumber || characters[end] == "_" {
                    end += 1
                }
                append(String(characters[index..<end]), hex: attributeHex)
                index = end
                continue
            }

            if character == "#", let next, next.isLetter {
                var end = index + 1
                while end < characters.count, characters[end].isLetter || characters[end].isNumber || characters[end] == "_" {
                    end += 1
                }
                append(String(characters[index..<end]), hex: attributeHex)
                index = end
                continue
            }

            if character.isNumber {
                var end = index
                while end < characters.count,
                      characters[end].isNumber || characters[end].isLetter || characters[end] == "_" ||
                      (characters[end] == "." && end + 1 < characters.count && characters[end + 1].isNumber) {
                    end += 1
                }
                append(String(characters[index..<end]), hex: numberHex)
                index = end
                continue
            }

            if character.isLetter || character == "_" {
                var end = index
                while end < characters.count, characters[end].isLetter || characters[end].isNumber || characters[end] == "_" {
                    end += 1
                }
                let word = String(characters[index..<end])
                let precededByDot = index > 0 && characters[index - 1] == "."
                if keywords.contains(word) {
                    append(word, hex: keywordHex)
                } else if word.first?.isUppercase == true {
                    append(word, hex: typeHex)
                } else if precededByDot {
                    append(word, hex: propertyHex)
                } else {
                    append(word, hex: baseHex)
                }
                index = end
                continue
            }

            append(String(character), hex: baseHex)
            index += 1
        }

        return result
    }
}
