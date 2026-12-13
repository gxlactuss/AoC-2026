import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

let tokens = text.split(whereSeparator: { $0.isWhitespace })
let seed = tokens.first { $0.allSatisfy(\.isLetter) }!
let numbers = tokens.compactMap { Int($0) }
let passwordStart = numbers[0]
let passwordLength = numbers[1]

var letters = Array(seed.utf8)
var step = 1
let lettersNeeded = passwordStart - 1 + passwordLength

while letters.count < lettersNeeded {
    let firstIndex = step - 1
    let copied = letters[firstIndex..<(firstIndex + step)]
    letters.append(contentsOf: copied.reversed())
    step += 1
}

let passwordBytes = letters[(passwordStart - 1)..<(passwordStart - 1 + passwordLength)]
print(String(decoding: passwordBytes, as: UTF8.self))
