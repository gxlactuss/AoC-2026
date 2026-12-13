import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try String(contentsOfFile: path, encoding: .utf8)

let barcodes = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.map { Array($0) }

func minInstructions(_ code: [Character]) -> Int {
    let n = code.count
    for p in 1...n {
        var slot = [Character?](repeating: nil, count: p)
        var ok = true
        for i in 0..<n where code[i] != "?" {
            let k = i % p
            if let c = slot[k], c != code[i] { ok = false; break }
            slot[k] = code[i]
        }
        if ok { return p }
    }
    return n
}

print(barcodes.reduce(0) { $0 + minInstructions($1) })
print(minInstructions(Array(barcodes.joined())))
