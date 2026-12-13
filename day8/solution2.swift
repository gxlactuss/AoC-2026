import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

let tokens = text.split(whereSeparator: { $0.isWhitespace })
let seed = Array(tokens.first { $0.allSatisfy(\.isLetter) }!.utf8)
let numbers = tokens.compactMap { Int($0) }
let passwordStart = numbers[0] + 100_000_000_000_000
let passwordLength = numbers[1]
let seedLength = seed.count

func lengthAfter(step: Int) -> Int {
    seedLength + step * (step + 1) / 2
}

func firstStep(reaching position: Int) -> Int {
    var low = 1
    var high = 1 << 31
    while low < high {
        let middle = (low + high) / 2
        if lengthAfter(step: middle) >= position {
            high = middle
        } else {
            low = middle + 1
        }
    }
    return low
}

func letter(at position: Int) -> UInt8 {
    var position = position
    while position > seedLength {
        let step = firstStep(reaching: position)
        let offsetInCopy = position - lengthAfter(step: step - 1)
        position = 2 * step - offsetInCopy
    }
    return seed[position - 1]
}

let passwordBytes = (0..<passwordLength).map { letter(at: passwordStart + $0) }
print(String(decoding: passwordBytes, as: UTF8.self))
